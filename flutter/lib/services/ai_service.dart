import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/complication.dart';
import './encryption_service.dart';

class AIConfig {
  final String apiEndpoint;
  final String apiKey;
  final String modelName;
  final String systemPrompt;

  const AIConfig({
    required this.apiEndpoint,
    required this.apiKey,
    required this.modelName,
    required this.systemPrompt,
  });

  Map<String, dynamic> toJson() {
    return {
      'apiEndpoint': apiEndpoint,
      'apiKey': apiKey,
      'modelName': modelName,
      'systemPrompt': systemPrompt,
    };
  }

  factory AIConfig.fromJson(Map<String, dynamic> json) {
    return AIConfig(
      apiEndpoint: json['apiEndpoint'] ?? '',
      apiKey: json['apiKey'] ?? '',
      modelName: json['modelName'] ?? 'gpt-3.5-turbo',
      systemPrompt: json['systemPrompt'] ?? '',
    );
  }

  bool get isValid => apiEndpoint.isNotEmpty && apiKey.isNotEmpty;
}

abstract class AIStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
}

class SecureAIStorage implements AIStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

class MemoryAIStorage implements AIStorage {
  final Map<String, String> _data = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _data[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _data[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _data.remove(key);
  }
}

class AIService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  static AIStorage _storage = SecureAIStorage();
  static AIConfig? _config;

  static const String _encryptionKey = 'ai_config_encryption_key_2024';

  static void setStorage(AIStorage storage) {
    _storage = storage;
  }

  static Future<void> setConfig(AIConfig config) async {
    _config = config;
    final jsonStr = jsonEncode(config.toJson());
    final encryptedStr = EncryptionService.encryptString(jsonStr, secretKey: _encryptionKey);
    await _storage.write(key: 'ai_config', value: encryptedStr);
  }

  static Future<void> loadConfig() async {
    final encryptedStr = await _storage.read(key: 'ai_config');
    if (encryptedStr != null) {
      try {
        final jsonStr = EncryptionService.decryptString(encryptedStr, secretKey: _encryptionKey);
        if (jsonStr != null) {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          _config = AIConfig.fromJson(json);
        }
      } catch (e) {
        _config = null;
      }
    }
  }

  static Future<void> clearConfig() async {
    _config = null;
    await _storage.delete(key: 'ai_config');
  }

  static bool get hasConfig => _config?.isValid ?? false;

  static const String _defaultSystemPrompt = '''
你是一个专业的医学助手，负责分析用户的症状描述和医疗记录，识别潜在的并发症风险。

请遵循以下原则：
1. 仅基于用户提供的信息进行分析，不要编造信息
2. 对于不确定的情况，明确说明"无法确定"
3. 提供的建议仅供参考，不能替代专业医疗诊断
4. 使用简洁明了的语言，适合患者理解
5. 优先考虑中国临床指南和医学标准

分析流程：
1. 识别用户提到的疾病或手术类型
2. 列出相关的常见并发症
3. 根据用户描述的症状，评估并发症风险
4. 提供预防和管理建议
5. 给出就医提示

输出格式要求：
请使用JSON格式输出，包含以下字段：
- disease_name: 识别的疾病名称（字符串）
- disease_category: 疾病类别（字符串）
- complications: 并发症列表（数组，每个元素包含：name, description, risk_level, clinical_manifestations, preventive_measures）
- overall_risk: 总体风险评估（低/中/高风险）
- recommendations: 建议列表（数组）
- warning_signs: 需要警惕的症状（数组）
''';

  static String get effectiveSystemPrompt =>
      _config?.systemPrompt.isNotEmpty == true ? _config!.systemPrompt : _defaultSystemPrompt;

  static Future<AIComplicationAnalysis?> analyzeComplications({
    required String userDescription,
    required List<String> uploadedFileNames,
    bool hadSurgery = false,
    String? surgeryType,
  }) async {
    if (!hasConfig) {
      return null;
    }

    try {
      final prompt = _buildPrompt(
        userDescription: userDescription,
        uploadedFileNames: uploadedFileNames,
        hadSurgery: hadSurgery,
        surgeryType: surgeryType,
      );

      final requestBody = jsonEncode({
        'model': _config!.modelName,
        'messages': [
          {'role': 'system', 'content': effectiveSystemPrompt},
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 2000,
        'temperature': 0.7,
      });

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${_config!.apiKey}',
      };

      final response = await _dio.post(
        _config!.apiEndpoint,
        data: requestBody,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final result = response.data;
        final content = result?['choices']?[0]?['message']?['content'];
        if (content != null) {
          return _parseAIResponse(content);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<AIComplicationAnalysis?> analyzeWithLocalFallback({
    required String userDescription,
    required List<String> uploadedFileNames,
    bool hadSurgery = false,
    String? surgeryType,
  }) async {
    if (hasConfig) {
      final aiResult = await analyzeComplications(
        userDescription: userDescription,
        uploadedFileNames: uploadedFileNames,
        hadSurgery: hadSurgery,
        surgeryType: surgeryType,
      );

      if (aiResult != null) {
        return aiResult;
      }
    }

    return _buildLocalFallback(
      userDescription: userDescription,
      uploadedFileNames: uploadedFileNames,
      hadSurgery: hadSurgery,
      surgeryType: surgeryType,
    );
  }

  static Future<Map<String, dynamic>?> chatCompletion(String message) async {
    if (!hasConfig) {
      return null;
    }

    try {
      final requestBody = jsonEncode({
        'model': _config!.modelName,
        'messages': [
          {'role': 'user', 'content': message},
        ],
        'max_tokens': 2000,
        'temperature': 0.7,
      });

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${_config!.apiKey}',
      };

      final response = await _dio.post(
        _config!.apiEndpoint,
        data: requestBody,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  static String _buildPrompt({
    required String userDescription,
    required List<String> uploadedFileNames,
    bool hadSurgery = false,
    String? surgeryType,
  }) {
    String prompt = '用户描述：$userDescription\n';

    if (uploadedFileNames.isNotEmpty) {
      prompt += '上传文件：${uploadedFileNames.join(', ')}\n';
    }

    if (hadSurgery) {
      prompt += '手术情况：是\n';
      if (surgeryType != null) {
        prompt += '手术类型：$surgeryType\n';
      }
    } else {
      prompt += '手术情况：否\n';
    }

    prompt += '\n请根据以上信息分析潜在的并发症风险，并提供预防建议。';

    return prompt;
  }

  static AIComplicationAnalysis? _parseAIResponse(String content) {
    try {
      final jsonStr = _extractJson(content);
      if (jsonStr.isEmpty) {
        return null;
      }

      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      final complications = (json['complications'] as List<dynamic>?)
              ?.map((item) => AIComplication(
                    name: item['name']?.toString() ?? '',
                    description: item['description']?.toString() ?? '',
                    riskLevel: _parseRiskLevel(item['risk_level']?.toString()),
                    clinicalManifestations:
                        (item['clinical_manifestations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
                    preventiveMeasures:
                        (item['preventive_measures'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
                  ))
              .toList() ??
          [];

      return AIComplicationAnalysis(
        diseaseName: json['disease_name']?.toString() ?? '',
        diseaseCategory: json['disease_category']?.toString() ?? '',
        complications: complications,
        overallRisk: json['overall_risk']?.toString() ?? '低风险',
        recommendations: (json['recommendations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        warningSigns: (json['warning_signs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        isAIResult: true,
        confidence: 0.85,
      );
    } catch (e) {
      return null;
    }
  }

  static String _extractJson(String content) {
    final startIndex = content.indexOf('{');
    final endIndex = content.lastIndexOf('}');

    if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
      return content.substring(startIndex, endIndex + 1);
    }

    return '';
  }

  static RiskLevel _parseRiskLevel(String? level) {
    if (level == null) return RiskLevel.low;

    final lower = level.toLowerCase();
    if (lower.contains('高') || lower.contains('high')) return RiskLevel.high;
    if (lower.contains('中') || lower.contains('medium')) return RiskLevel.medium;
    if (lower.contains('危') || lower.contains('critical')) return RiskLevel.critical;
    return RiskLevel.low;
  }

  static AIComplicationAnalysis? _buildLocalFallback({
    required String userDescription,
    required List<String> uploadedFileNames,
    bool hadSurgery = false,
    String? surgeryType,
  }) {
    final allText = userDescription.toLowerCase() + uploadedFileNames.join(' ').toLowerCase();

    String diseaseName = '';
    String diseaseCategory = '';
    final complications = <AIComplication>[];
    final recommendations = <String>[];
    final warningSigns = <String>[];
    String overallRisk = '低风险';

    if (allText.contains('糖尿病') || allText.contains('血糖')) {
      diseaseName = '糖尿病';
      diseaseCategory = '内分泌代谢疾病';
      complications.addAll([
        AIComplication(
          name: '糖尿病肾病',
          description: '长期高血糖损害肾脏功能',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['蛋白尿', '水肿', '高血压'],
          preventiveMeasures: ['控制血糖', '控制血压', '低盐饮食'],
        ),
        AIComplication(
          name: '糖尿病视网膜病变',
          description: '视网膜微血管受损导致视力下降',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['视力模糊', '眼前黑影'],
          preventiveMeasures: ['定期眼底检查', '控制血糖血压'],
        ),
        AIComplication(
          name: '周围神经病变',
          description: '肢体麻木、感觉异常',
          riskLevel: RiskLevel.medium,
          clinicalManifestations: ['手脚麻木', '疼痛'],
          preventiveMeasures: ['控制血糖', '足部护理'],
        ),
      ]);
      overallRisk = '中风险';
    } else if (allText.contains('高血压') || allText.contains('血压')) {
      diseaseName = '高血压';
      diseaseCategory = '心血管疾病';
      complications.addAll([
        AIComplication(
          name: '高血压性心脏病',
          description: '长期高血压导致心脏损害',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['心悸', '胸闷'],
          preventiveMeasures: ['控制血压', '低盐饮食'],
        ),
        AIComplication(
          name: '脑卒中',
          description: '脑血管意外',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['肢体无力', '言语不清'],
          preventiveMeasures: ['控制血压', '抗血小板治疗'],
        ),
      ]);
      overallRisk = '中风险';
    } else if (allText.contains('骨折') || allText.contains('外伤')) {
      diseaseName = '骨折';
      diseaseCategory = '骨科疾病';
      complications.addAll([
        AIComplication(
          name: '深静脉血栓',
          description: '下肢静脉血栓形成',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['下肢肿胀', '疼痛'],
          preventiveMeasures: ['早期活动', '抗凝预防'],
        ),
        AIComplication(
          name: '关节僵硬',
          description: '关节活动受限',
          riskLevel: RiskLevel.medium,
          clinicalManifestations: ['活动范围减小'],
          preventiveMeasures: ['早期康复锻炼'],
        ),
      ]);
      overallRisk = '中风险';
    } else if (allText.contains('心脏病') || allText.contains('心脏')) {
      diseaseName = '心脏病';
      diseaseCategory = '心血管疾病';
      complications.addAll([
        AIComplication(
          name: '心力衰竭',
          description: '心脏泵血功能下降',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['呼吸困难', '水肿'],
          preventiveMeasures: ['控制血压', '遵医嘱用药'],
        ),
        AIComplication(
          name: '心律失常',
          description: '心跳节律异常',
          riskLevel: RiskLevel.medium,
          clinicalManifestations: ['心悸', '头晕'],
          preventiveMeasures: ['避免劳累', '定期检查'],
        ),
      ]);
      overallRisk = '中风险';
    } else if (allText.contains('肺部') || allText.contains('呼吸') || allText.contains('咳嗽')) {
      diseaseName = '呼吸系统疾病';
      diseaseCategory = '呼吸系统';
      complications.addAll([
        AIComplication(
          name: '肺部感染',
          description: '肺部细菌或病毒感染',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['咳嗽', '发热', '咳痰'],
          preventiveMeasures: ['保持室内通风', '接种疫苗'],
        ),
        AIComplication(
          name: '呼吸衰竭',
          description: '呼吸功能严重受损',
          riskLevel: RiskLevel.critical,
          clinicalManifestations: ['呼吸困难', '发绀'],
          preventiveMeasures: ['及时治疗', '氧疗'],
        ),
      ]);
      overallRisk = '中风险';
    } else if (allText.contains('手术')) {
      diseaseName = '术后恢复期';
      diseaseCategory = '外科';
      complications.addAll([
        AIComplication(
          name: '术后感染',
          description: '手术切口或体内感染',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['发热', '切口红肿', '流脓'],
          preventiveMeasures: ['保持切口清洁', '遵医嘱使用抗生素'],
        ),
        AIComplication(
          name: '出血',
          description: '术后出血过多',
          riskLevel: RiskLevel.high,
          clinicalManifestations: ['血压下降', '伤口渗血增多'],
          preventiveMeasures: ['密切观察', '及时止血'],
        ),
        AIComplication(
          name: '伤口愈合不良',
          description: '切口愈合延迟',
          riskLevel: RiskLevel.medium,
          clinicalManifestations: ['伤口裂开', '渗液增多'],
          preventiveMeasures: ['营养支持', '避免剧烈活动'],
        ),
      ]);
      overallRisk = '中风险';
    } else {
      diseaseName = '未明确疾病';
      diseaseCategory = '综合评估';
      complications.addAll([
        AIComplication(
          name: '未知并发症',
          description: '由于信息有限，无法准确评估并发症风险',
          riskLevel: RiskLevel.medium,
          clinicalManifestations: ['各种可能症状'],
          preventiveMeasures: ['及时就医', '详细检查'],
        ),
      ]);
      overallRisk = '低风险';
    }

    recommendations.addAll([
      '建议定期到专科门诊复查',
      '严格遵医嘱用药',
      '保持健康的生活方式',
      '如有不适及时就医',
    ]);
    warningSigns.addAll([
      '出现新的不明症状',
      '原有症状加重',
      '发热、乏力等全身症状',
    ]);

    return AIComplicationAnalysis(
      diseaseName: diseaseName,
      diseaseCategory: diseaseCategory,
      complications: complications,
      overallRisk: overallRisk,
      recommendations: recommendations,
      warningSigns: warningSigns,
      isAIResult: false,
      confidence: 0.6,
    );
  }
}

class AIComplicationAnalysis {
  final String diseaseName;
  final String diseaseCategory;
  final List<AIComplication> complications;
  final String overallRisk;
  final List<String> recommendations;
  final List<String> warningSigns;
  final bool isAIResult;
  final double confidence;

  AIComplicationAnalysis({
    required this.diseaseName,
    required this.diseaseCategory,
    required this.complications,
    required this.overallRisk,
    required this.recommendations,
    required this.warningSigns,
    required this.isAIResult,
    required this.confidence,
  });
}

class AIComplication {
  final String name;
  final String description;
  final RiskLevel riskLevel;
  final List<String> clinicalManifestations;
  final List<String> preventiveMeasures;

  AIComplication({
    required this.name,
    required this.description,
    required this.riskLevel,
    required this.clinicalManifestations,
    required this.preventiveMeasures,
  });
}
