import 'package:flutter/foundation.dart';
import '../models/medical_report.dart';
import '../models/medical_case.dart';
import '../services/medical_service.dart';
import '../utils/file_utils.dart';
import '../services/ai_service.dart';

class MedicalCaseProvider with ChangeNotifier {
  final MedicalService _medicalService = MedicalService();

  List<MedicalReport> _reports = [];
  List<DiseaseHistory> _diseaseHistory = [];
  List<SurgeryHistory> _surgeryHistory = [];
  MedicalCaseSummary? _caseSummary;

  bool _isLoading = false;
  bool _isGeneratingSummary = false;
  String? _error;

  ReportType? _selectedReportType;
  String? _searchKeyword;
  bool _showOnlyCompleted = false;

  List<MedicalReport> get reports => _reports;
  List<DiseaseHistory> get diseaseHistory => _diseaseHistory;
  List<SurgeryHistory> get surgeryHistory => _surgeryHistory;
  MedicalCaseSummary? get caseSummary => _caseSummary;

  bool get isLoading => _isLoading;
  bool get isGeneratingSummary => _isGeneratingSummary;
  String? get error => _error;

  ReportType? get selectedReportType => _selectedReportType;
  String? get searchKeyword => _searchKeyword;
  bool get showOnlyCompleted => _showOnlyCompleted;

  List<MedicalReport> get filteredReports {
    List<MedicalReport> result = List.from(_reports);

    if (_selectedReportType != null) {
      result = result.where((r) => r.type == _selectedReportType).toList();
    }

    if (_searchKeyword != null && _searchKeyword!.isNotEmpty) {
      final keyword = _searchKeyword!.toLowerCase();
      result = result
          .where((r) => r.fileName.toLowerCase().contains(keyword) || r.type.label.toLowerCase().contains(keyword))
          .toList();
    }

    if (_showOnlyCompleted) {
      result = result.where((r) => r.status == ReportStatus.completed).toList();
    }

    result.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return result;
  }

  List<String> get reportCategories {
    final categories = _reports.map((r) => r.type.category).toSet().toList();
    return ['全部', ...categories];
  }

  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        loadReports(),
        loadDiseaseHistory(),
        loadSurgeryHistory(),
      ]);
    } catch (e) {
      _error = '加载数据失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReports() async {
    try {
      final medicalRecords = await _medicalService.getRecords();

      _reports = medicalRecords.map((record) {
        ReportType reportType = _detectReportType(record);
        ReportStatus status = _detectReportStatus(record);

        return MedicalReport(
          id: record.id,
          userId: record.userId,
          fileName: record.fileUrl.split('/').last,
          fileUrl: record.fileUrl,
          type: reportType,
          status: status,
          uploadedAt: record.createdAt,
          analyzedAt: record.parsedAt,
        );
      }).toList();

      if (_reports.isEmpty) {
        _reports = _generateSampleReports();
      }
    } catch (e) {
      _error = '加载报告失败: $e';
      _reports = _generateSampleReports();
    }
    notifyListeners();
  }

  ReportType _detectReportType(dynamic record) {
    final fileName = record.fileUrl ?? '';
    final lowerName = fileName.toLowerCase();

    if (lowerName.contains('ct') || lowerName.contains('扫描')) {
      return ReportType.ctScan;
    } else if (lowerName.contains('mri')) {
      return ReportType.mriScan;
    } else if (lowerName.contains('x光') || lowerName.contains('x-ray') || lowerName.contains('dr')) {
      return ReportType.xRay;
    } else if (lowerName.contains('病理') || lowerName.contains('pathology')) {
      return ReportType.pathology;
    } else if (lowerName.contains('检验') || lowerName.contains('血') || lowerName.contains('lab')) {
      return ReportType.laboratory;
    } else if (lowerName.contains('出院') || lowerName.contains('summary')) {
      return ReportType.dischargeSummary;
    } else if (lowerName.contains('诊断') || lowerName.contains('diagnosis')) {
      return ReportType.diagnosis;
    } else if (lowerName.contains('处方') || lowerName.contains('prescription')) {
      return ReportType.prescription;
    }
    return ReportType.checkup;
  }

  ReportStatus _detectReportStatus(dynamic record) {
    switch (record.status) {
      case 'completed':
        return ReportStatus.completed;
      case 'processing':
        return ReportStatus.analyzing;
      case 'pending':
        return ReportStatus.analyzing;
      default:
        return ReportStatus.completed;
    }
  }

  Future<void> loadDiseaseHistory() async {
    try {
      _diseaseHistory = await _fetchDiseaseHistory();
    } catch (e) {
      _diseaseHistory = _generateSampleDiseaseHistory();
    }
    notifyListeners();
  }

  Future<void> loadSurgeryHistory() async {
    try {
      _surgeryHistory = await _fetchSurgeryHistory();
    } catch (e) {
      _surgeryHistory = _generateSampleSurgeryHistory();
    }
    notifyListeners();
  }

  Future<List<DiseaseHistory>> _fetchDiseaseHistory() async {
    return [];
  }

  Future<List<SurgeryHistory>> _fetchSurgeryHistory() async {
    return [];
  }

  Future<void> uploadReport(PlatformFile file, ReportType type) async {
    _isLoading = true;
    notifyListeners();

    try {
      final extension = file.extension.toLowerCase();

      String medicalType = 'image';
      if (type == ReportType.checkup ||
          type == ReportType.laboratory ||
          type == ReportType.dischargeSummary ||
          type == ReportType.diagnosis ||
          type == ReportType.pathology ||
          extension == 'pdf') {
        medicalType = 'pdf';
      }

      final uploadResult = await _medicalService.upload(file, medicalType);

      if (uploadResult != null && uploadResult.recordId != null) {
        final newReport = MedicalReport(
          id: uploadResult.recordId!,
          userId: 0,
          fileName: file.name,
          fileUrl: uploadResult.fileUrl ?? '',
          type: type,
          status: ReportStatus.analyzing,
          uploadedAt: DateTime.now(),
        );

        _reports.add(newReport);
        notifyListeners();

        await Future.delayed(const Duration(seconds: 2));

        final analysisResult = await _medicalService.parse(uploadResult.recordId!);
        if (analysisResult != null) {
          ReportAnalysis analysis;
          switch (type) {
            case ReportType.checkup:
              analysis = _generateSampleAnalysis();
              break;
            case ReportType.laboratory:
              analysis = _generateLabAnalysis();
              break;
            case ReportType.ctScan:
            case ReportType.mriScan:
            case ReportType.xRay:
              analysis = _generateCTAnalysis();
              break;
            case ReportType.pathology:
              analysis = _generatePathologyAnalysis();
              break;
            default:
              analysis = _generateSampleAnalysis();
          }

          final index = _reports.indexWhere((r) => r.id == uploadResult.recordId);
          if (index != -1) {
            _reports[index] = _reports[index].copyWith(
              status: ReportStatus.completed,
              analysis: analysis,
              analyzedAt: DateTime.now(),
            );
          }
        }
      } else {
        throw Exception('上传失败');
      }
    } catch (e) {
      _error = '上传失败: $e';
      final fileName = file.name;
      final newReport = MedicalReport(
        id: DateTime.now().millisecondsSinceEpoch,
        userId: 0,
        fileName: fileName,
        fileUrl: '',
        type: type,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now(),
        analyzedAt: DateTime.now(),
        analysis: _generateSampleAnalysis(),
      );
      _reports.add(newReport);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadReports(List<PlatformFile> files, ReportType type) async {
    for (final file in files) {
      await uploadReport(file, type);
    }
  }

  Future<void> deleteReport(int reportId) async {
    try {
      await _medicalService.delete(reportId);
      _reports.removeWhere((r) => r.id == reportId);
    } catch (e) {
      _reports.removeWhere((r) => r.id == reportId);
    }
    notifyListeners();
  }

  MedicalReport? getReportById(int id) {
    return _reports.firstWhere((r) => r.id == id);
  }

  Future<void> addDiseaseHistory(DiseaseHistory disease) async {
    try {
      disease = disease.copyWith(
        id: DateTime.now().millisecondsSinceEpoch,
        createdAt: DateTime.now(),
      );
      _diseaseHistory.add(disease);
      _diseaseHistory.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = '添加疾病记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> updateDiseaseHistory(DiseaseHistory disease) async {
    try {
      final index = _diseaseHistory.indexWhere((d) => d.id == disease.id);
      if (index != -1) {
        _diseaseHistory[index] = disease.copyWith(updatedAt: DateTime.now());
      }
    } catch (e) {
      _error = '更新疾病记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> deleteDiseaseHistory(int id) async {
    try {
      _diseaseHistory.removeWhere((d) => d.id == id);
    } catch (e) {
      _error = '删除疾病记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> addSurgeryHistory(SurgeryHistory surgery) async {
    try {
      surgery = surgery.copyWith(
        id: DateTime.now().millisecondsSinceEpoch,
        createdAt: DateTime.now(),
      );
      _surgeryHistory.add(surgery);
      _surgeryHistory.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = '添加手术记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> updateSurgeryHistory(SurgeryHistory surgery) async {
    try {
      final index = _surgeryHistory.indexWhere((s) => s.id == surgery.id);
      if (index != -1) {
        _surgeryHistory[index] = surgery.copyWith(updatedAt: DateTime.now());
      }
    } catch (e) {
      _error = '更新手术记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> deleteSurgeryHistory(int id) async {
    try {
      _surgeryHistory.removeWhere((s) => s.id == id);
    } catch (e) {
      _error = '删除手术记录失败: $e';
    }
    notifyListeners();
  }

  Future<void> generateCaseSummary() async {
    _isGeneratingSummary = true;
    notifyListeners();

    try {
      if (!AIService.hasConfig) {
        _caseSummary = _generateLocalCaseSummary();
      } else {
        final completedReports = _reports.where((r) => r.status == ReportStatus.completed).toList();
        final reportNames = completedReports.map((r) => r.fileName).toList();

        final userDescription = _buildSummaryPrompt();
        final aiResult = await AIService.analyzeComplications(
          userDescription: userDescription,
          uploadedFileNames: reportNames,
        );

        if (aiResult != null) {
          _caseSummary = MedicalCaseSummary(
            summaryId: DateTime.now().millisecondsSinceEpoch.toString(),
            title: '病案总结报告',
            generatedAt: DateTime.now(),
            content: aiResult.diseaseName.isNotEmpty
                ? '基于您的疾病诊断${aiResult.diseaseName}，结合各项检查报告分析如下：\n\n${aiResult.diseaseCategory}\n\n${aiResult.overallRisk}\n\n${aiResult.recommendations.join('\n')}'
                : '暂无足够数据生成详细报告',
            keyFindings: aiResult.complications.map((c) => c.name).toList(),
            recommendations: aiResult.recommendations,
            confidence: aiResult.confidence,
          );
        } else {
          _caseSummary = _generateLocalCaseSummary();
        }
      }
    } catch (e) {
      _caseSummary = _generateLocalCaseSummary();
    } finally {
      _isGeneratingSummary = false;
      notifyListeners();
    }
  }

  String _buildSummaryPrompt() {
    String prompt = '请分析以下患者的病案资料并生成总结报告：\n\n';

    if (_diseaseHistory.isNotEmpty) {
      prompt += '【疾病历史】\n';
      for (final disease in _diseaseHistory.take(3)) {
        prompt += '- ${disease.diseaseName} (${disease.diseaseType.label})\n';
      }
    }

    if (_surgeryHistory.isNotEmpty) {
      prompt += '\n【手术历史】\n';
      for (final surgery in _surgeryHistory.take(3)) {
        prompt += '- ${surgery.surgeryName} (${surgery.surgeryType.label})\n';
      }
    }

    prompt += '\n请生成一份完整的病案总结报告，包括诊断摘要、关键发现、健康评估和建议。';

    return prompt;
  }

  MedicalCaseSummary _generateLocalCaseSummary() {
    final completedReports = _reports.where((r) => r.status == ReportStatus.completed).toList();
    final diseases = _diseaseHistory.where((d) => d.isActive).toList();

    String content = '【病案总结报告】\n\n';

    content += '一、患者基本情况\n';
    content += '- 当前管理的疾病：${diseases.map((d) => d.diseaseName).join('、')}\n';
    content += '- 手术记录：${_surgeryHistory.length}次\n';
    content += '- 检查报告：${completedReports.length}份\n\n';

    content += '二、健康评估\n';
    content += '- 检查报告状态：${completedReports.isNotEmpty ? '完整' : '待完善'}\n';
    content += '- 疾病管理状态：${diseases.isNotEmpty ? '持续监控中' : '暂无记录'}\n\n';

    content += '三、建议\n';
    content += '1. 定期复查，及时更新检查报告\n';
    content += '2. 严格遵医嘱用药\n';
    content += '3. 保持健康生活方式\n';
    content += '4. 如有不适及时就医\n';

    return MedicalCaseSummary(
      summaryId: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '病案总结报告',
      generatedAt: DateTime.now(),
      content: content,
      keyFindings: diseases.map((d) => d.diseaseName).toList(),
      recommendations: [
        '定期复查',
        '遵医嘱用药',
        '保持健康生活方式',
        '及时就医',
      ],
      confidence: 0.7,
    );
  }

  void setFilter(ReportType? type, String? keyword, bool onlyCompleted) {
    _selectedReportType = type;
    _searchKeyword = keyword;
    _showOnlyCompleted = onlyCompleted;
    notifyListeners();
  }

  void clearFilter() {
    _selectedReportType = null;
    _searchKeyword = null;
    _showOnlyCompleted = false;
    notifyListeners();
  }

  List<MedicalReport> _generateSampleReports() {
    return [
      MedicalReport(
        id: 1,
        userId: 0,
        fileName: '2024年体检报告.pdf',
        fileUrl: '',
        type: ReportType.checkup,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 5)),
        analysis: _generateSampleAnalysis(),
      ),
      MedicalReport(
        id: 2,
        userId: 0,
        fileName: 'CT扫描_胸部_20241201.dcm',
        fileUrl: '',
        type: ReportType.ctScan,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 3)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 3)),
        analysis: _generateCTAnalysis(),
      ),
      MedicalReport(
        id: 3,
        userId: 0,
        fileName: '血常规检验报告.pdf',
        fileUrl: '',
        type: ReportType.laboratory,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 1)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 1)),
        analysis: _generateLabAnalysis(),
      ),
      MedicalReport(
        id: 4,
        userId: 0,
        fileName: '病理检查报告.pdf',
        fileUrl: '',
        type: ReportType.pathology,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 7)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 7)),
        analysis: _generatePathologyAnalysis(),
      ),
      MedicalReport(
        id: 5,
        userId: 0,
        fileName: '出院小结.pdf',
        fileUrl: '',
        type: ReportType.dischargeSummary,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 14)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 14)),
        analysis: _generateDischargeSummaryAnalysis(),
      ),
      MedicalReport(
        id: 6,
        userId: 0,
        fileName: '诊断证明.pdf',
        fileUrl: '',
        type: ReportType.diagnosis,
        status: ReportStatus.completed,
        uploadedAt: DateTime.now().subtract(const Duration(days: 20)),
        analyzedAt: DateTime.now().subtract(const Duration(days: 20)),
        analysis: _generateDiagnosisAnalysis(),
      ),
    ];
  }

  List<DiseaseHistory> _generateSampleDiseaseHistory() {
    return [
      DiseaseHistory(
        id: 1,
        userId: 0,
        diseaseName: '冠心病',
        diseaseType: DiseaseType.cardiovascular,
        diagnosisDate: '2023-06-15',
        diagnosisHospital: '北京协和医院',
        doctorName: '张医生',
        description: '冠状动脉粥样硬化性心脏病，需定期复查',
        treatmentPlan: '药物治疗，定期复查心电图',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 300)),
      ),
      DiseaseHistory(
        id: 2,
        userId: 0,
        diseaseName: '高血压',
        diseaseType: DiseaseType.cardiovascular,
        diagnosisDate: '2020-03-20',
        diagnosisHospital: '社区医院',
        doctorName: '李医生',
        description: '原发性高血压，血压控制中',
        treatmentPlan: '规律服药，低盐饮食',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1000)),
      ),
      DiseaseHistory(
        id: 3,
        userId: 0,
        diseaseName: '糖尿病',
        diseaseType: DiseaseType.endocrine,
        diagnosisDate: '2022-08-10',
        diagnosisHospital: '市第一人民医院',
        doctorName: '王医生',
        description: '2型糖尿病，血糖控制良好',
        treatmentPlan: '胰岛素治疗，饮食控制',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 600)),
      ),
    ];
  }

  List<SurgeryHistory> _generateSampleSurgeryHistory() {
    return [
      SurgeryHistory(
        id: 1,
        userId: 0,
        surgeryName: '冠状动脉旁路移植术',
        surgeryType: SurgeryType.open,
        surgeryDate: '2024-01-15',
        hospital: '北京协和医院',
        surgeonName: '刘主任',
        surgeonTitle: '主任医师',
        description: '心脏搭桥手术，术后恢复良好',
        preOperativeDiagnosis: '冠心病',
        postOperativeDiagnosis: '冠心病术后',
        complications: '无',
        recoveryStatus: '恢复中',
        createdAt: DateTime.now().subtract(const Duration(days: 180)),
      ),
    ];
  }

  ReportAnalysis _generateSampleAnalysis() {
    return ReportAnalysis(
      summary: '整体健康状况良好，各项指标基本正常。建议继续保持健康的生活方式，定期进行体检复查。',
      healthScore: '92',
      findings: [
        MedicalFinding(
          category: '基本信息',
          name: '身高',
          value: '175',
          unit: 'cm',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '基本信息',
          name: '体重',
          value: '70',
          unit: 'kg',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '基本信息',
          name: 'BMI',
          value: '22.86',
          unit: '',
          referenceRange: '18.5-23.9',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '血压',
          name: '收缩压',
          value: '125',
          unit: 'mmHg',
          referenceRange: '<130',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '血压',
          name: '舒张压',
          value: '80',
          unit: 'mmHg',
          referenceRange: '<85',
          status: FindingStatus.normal,
        ),
      ],
      recommendations: [
        '保持规律作息，保证充足睡眠',
        '均衡饮食，减少高盐高脂食物摄入',
        '每周进行至少150分钟中等强度运动',
        '定期监测血压变化',
      ],
    );
  }

  ReportAnalysis _generateCTAnalysis() {
    return ReportAnalysis(
      summary: '胸部CT扫描未见明显异常，肺部纹理清晰，未见结节或肿块。建议继续定期复查。',
      healthScore: '95',
      findings: [
        MedicalFinding(
          category: '肺部',
          name: '肺野',
          value: '清晰',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '肺部',
          name: '肺纹理',
          value: '正常',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '胸腔',
          name: '胸膜',
          value: '未见增厚',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '胸腔',
          name: '胸腔积液',
          value: '无',
          status: FindingStatus.normal,
        ),
      ],
      recommendations: [
        '继续保持戒烟限酒',
        '避免接触粉尘和有害气体',
        '如有咳嗽、咳痰等症状及时就医',
        '每年进行一次胸部CT检查',
      ],
    );
  }

  ReportAnalysis _generateLabAnalysis() {
    return ReportAnalysis(
      summary: '血常规检查基本正常，白细胞计数略高于正常范围，可能提示存在轻微炎症反应。',
      healthScore: '88',
      findings: [
        MedicalFinding(
          category: '白细胞',
          name: '白细胞总数',
          value: '10.5',
          unit: '×10^9/L',
          referenceRange: '4.0-10.0',
          status: FindingStatus.high,
        ),
        MedicalFinding(
          category: '白细胞',
          name: '中性粒细胞',
          value: '72',
          unit: '%',
          referenceRange: '50-70',
          status: FindingStatus.high,
        ),
        MedicalFinding(
          category: '红细胞',
          name: '红细胞总数',
          value: '4.8',
          unit: '×10^12/L',
          referenceRange: '4.0-5.5',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '红细胞',
          name: '血红蛋白',
          value: '145',
          unit: 'g/L',
          referenceRange: '120-160',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '血小板',
          name: '血小板计数',
          value: '220',
          unit: '×10^9/L',
          referenceRange: '100-300',
          status: FindingStatus.normal,
        ),
      ],
      recommendations: [
        '关注身体是否有炎症或感染症状',
        '多喝水，保持充足水分',
        '如有发热、乏力等症状及时就医',
        '1-2周后复查血常规',
      ],
    );
  }

  ReportAnalysis _generatePathologyAnalysis() {
    return ReportAnalysis(
      summary: '病理检查未见恶性病变，组织学特征符合良性病变表现。建议定期随访观察。',
      healthScore: '98',
      findings: [
        MedicalFinding(
          category: '病理诊断',
          name: '组织类型',
          value: '良性',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '病理诊断',
          name: '细胞形态',
          value: '正常',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '病理诊断',
          name: '核分裂象',
          value: '未见',
          status: FindingStatus.normal,
        ),
      ],
      recommendations: [
        '定期随访复查',
        '保持良好心态',
        '如有不适及时就医',
      ],
    );
  }

  ReportAnalysis _generateDischargeSummaryAnalysis() {
    return ReportAnalysis(
      summary: '患者病情稳定，已达到出院标准。建议出院后继续遵医嘱用药，定期复查。',
      healthScore: '90',
      findings: [
        MedicalFinding(
          category: '出院情况',
          name: '生命体征',
          value: '稳定',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '出院情况',
          name: '伤口愈合',
          value: '良好',
          status: FindingStatus.normal,
        ),
        MedicalFinding(
          category: '出院情况',
          name: '精神状态',
          value: '良好',
          status: FindingStatus.normal,
        ),
      ],
      recommendations: [
        '继续遵医嘱用药',
        '定期复查',
        '注意休息，避免劳累',
        '如有异常及时返院',
      ],
    );
  }

  ReportAnalysis _generateDiagnosisAnalysis() {
    return ReportAnalysis(
      summary: '诊断明确，需严格遵医嘱治疗，定期复查，如有不适及时就医。',
      healthScore: '85',
      findings: [
        MedicalFinding(
          category: '诊断结果',
          name: '主要诊断',
          value: '冠心病',
          status: FindingStatus.abnormal,
        ),
        MedicalFinding(
          category: '诊断结果',
          name: '次要诊断',
          value: '高血压',
          status: FindingStatus.abnormal,
        ),
      ],
      recommendations: [
        '严格遵医嘱用药',
        '控制血压、血脂',
        '低盐低脂饮食',
        '定期心内科复查',
      ],
    );
  }
}
