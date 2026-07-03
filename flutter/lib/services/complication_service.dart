import 'dart:convert';
import '../models/complication.dart';

class ComplicationService {
  static final List<Disease> _diseases = [
    Disease(
      id: 'knee_replacement',
      name: '膝关节置换手术',
      icon: '🦵',
      description: '人工膝关节置换术后并发症监测',
    ),
    Disease(
      id: 'hip_replacement',
      name: '髋关节置换手术',
      icon: '🦴',
      description: '人工髋关节置换术后并发症监测',
    ),
    Disease(
      id: 'heart_surgery',
      name: '心脏手术',
      icon: '❤️',
      description: '心脏手术后并发症监测',
    ),
    Disease(
      id: 'joint_surgery',
      name: '关节镜手术',
      icon: '🔬',
      description: '关节镜微创手术后并发症监测',
    ),
  ];

  static final Map<String, List<ComplicationInfo>> _complicationDatabase = {
    'knee_replacement': [
      ComplicationInfo(
        id: 'infection',
        name: '感染',
        riskLevel: RiskLevel.high,
        description: '术后切口或深部组织感染',
        clinicalManifestations: ['发热', '切口红肿', '渗液', '疼痛加剧'],
        preventiveMeasures: ['保持切口清洁', '遵医嘱使用抗生素', '观察体温变化'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'thrombosis',
        name: '深静脉血栓',
        riskLevel: RiskLevel.high,
        description: '下肢深静脉血栓形成',
        clinicalManifestations: ['患肢肿胀', '皮肤温度升高', '疼痛', '皮肤发红'],
        preventiveMeasures: ['早期活动', '穿戴弹力袜', '遵医嘱使用抗凝药物'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'dislocation',
        name: '假体脱位',
        riskLevel: RiskLevel.medium,
        description: '人工膝关节假体脱位',
        clinicalManifestations: ['关节剧痛', '关节活动受限', '肢体畸形'],
        preventiveMeasures: ['避免过度活动', '遵循康复指导', '避免摔倒'],
        recommendedAction: '立即就医',
      ),
    ],
    'hip_replacement': [
      ComplicationInfo(
        id: 'dislocation',
        name: '假体脱位',
        riskLevel: RiskLevel.high,
        description: '人工髋关节假体脱位',
        clinicalManifestations: ['髋关节剧痛', '活动受限', '肢体缩短', '外旋畸形'],
        preventiveMeasures: ['避免深蹲', '避免盘腿坐', '使用助行器'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'thrombosis',
        name: '深静脉血栓',
        riskLevel: RiskLevel.high,
        description: '下肢深静脉血栓形成',
        clinicalManifestations: ['患肢肿胀', '皮肤温度升高', '疼痛'],
        preventiveMeasures: ['早期活动', '穿戴弹力袜', '抗凝治疗'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'infection',
        name: '感染',
        riskLevel: RiskLevel.high,
        description: '术后感染',
        clinicalManifestations: ['发热', '切口红肿', '渗液'],
        preventiveMeasures: ['保持清洁', '遵医嘱用药'],
        recommendedAction: '立即就医',
      ),
    ],
    'heart_surgery': [
      ComplicationInfo(
        id: 'arrhythmia',
        name: '心律失常',
        riskLevel: RiskLevel.high,
        description: '心脏节律异常',
        clinicalManifestations: ['心悸', '胸闷', '头晕', '黑朦'],
        preventiveMeasures: ['监测心电图', '遵医嘱用药'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'heart_failure',
        name: '心力衰竭',
        riskLevel: RiskLevel.high,
        description: '心脏泵血功能下降',
        clinicalManifestations: ['呼吸困难', '水肿', '乏力'],
        preventiveMeasures: ['控制液体摄入', '遵医嘱用药'],
        recommendedAction: '立即就医',
      ),
    ],
    'joint_surgery': [
      ComplicationInfo(
        id: 'infection',
        name: '感染',
        riskLevel: RiskLevel.medium,
        description: '关节内感染',
        clinicalManifestations: ['关节肿胀', '疼痛', '发热'],
        preventiveMeasures: ['无菌操作', '抗生素预防'],
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'stiffness',
        name: '关节僵硬',
        riskLevel: RiskLevel.low,
        description: '关节活动受限',
        clinicalManifestations: ['活动范围减小', '僵硬感'],
        preventiveMeasures: ['早期康复训练'],
        recommendedAction: '加强康复训练',
      ),
    ],
  };

  static List<Disease> getDiseases() {
    return _diseases;
  }

  static Future<List<ComplicationInfo>> getComplications(String diseaseId) async {
    return _complicationDatabase[diseaseId] ?? [];
  }

  static Future<ComplicationAnalysisResult> analyzeComplications({
    required Disease disease,
    required List<String> selectedSymptoms,
  }) async {
    List<ComplicationInfo> complications = [];
    if (disease.id.isNotEmpty) {
      complications = await getComplications(disease.id);
    }

    final matchedComplications = <ComplicationInfo>[];
    for (final complication in complications) {
      for (final manifestation in complication.clinicalManifestations) {
        if (selectedSymptoms.any((s) =>
            s.toLowerCase().contains(manifestation.toLowerCase()) ||
            manifestation.toLowerCase().contains(s.toLowerCase()))) {
          matchedComplications.add(complication);
          break;
        }
      }
    }

    String overallRisk = '低风险';
    if (matchedComplications.any((c) => c.riskLevel == RiskLevel.high)) {
      overallRisk = '高风险';
    } else if (matchedComplications.any((c) => c.riskLevel == RiskLevel.medium)) {
      overallRisk = '中风险';
    }

    final recommendations = <String>[];
    if (overallRisk == '高风险') {
      recommendations.add('建议立即就医检查');
      recommendations.add('携带好手术相关资料');
    } else if (overallRisk == '中风险') {
      recommendations.add('密切观察症状变化');
      recommendations.add('如有加重请及时就医');
    } else {
      recommendations.add('继续保持康复训练');
      recommendations.add('定期复诊');
    }

    return ComplicationAnalysisResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      analysisTime: DateTime.now(),
      uploadedFiles: [],
      userDescription: '',
      confidence: 0.85,
      complications: matchedComplications,
      postoperativeSymptoms: [],
      overallRiskAssessment: overallRisk,
      recommendations: recommendations,
      diseaseName: disease.name,
      overallRisk: overallRisk,
    );
  }

  static String encryptAnalysisResult(ComplicationAnalysisResult result) {
    return base64Encode(utf8.encode(jsonEncode(result.toJson())));
  }

  static ComplicationAnalysisResult? decryptAnalysisResult(String encrypted) {
    try {
      final jsonString = utf8.decode(base64Decode(encrypted));
      final json = jsonDecode(jsonString);
      return ComplicationAnalysisResult.fromJson(json);
    } catch (e) {
      return null;
    }
  }
}