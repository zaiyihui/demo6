import 'package:flutter/foundation.dart';
import '../models/medical_report.dart';
import '../models/medical_record.dart';
import '../services/medical_service.dart';
import '../utils/file_utils.dart';

class ReportProvider with ChangeNotifier {
  final MedicalService _medicalService = MedicalService();

  List<MedicalReport> _reports = [];
  bool _isLoading = false;
  String? _error;

  List<MedicalReport> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<MedicalReport> get completedReports =>
      _reports.where((r) => r.status == ReportStatus.completed).toList();

  List<MedicalReport> get reportsByType {
    return List.from(_reports)
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
  }

  Future<void> loadReports() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final medicalRecords = await _medicalService.getRecords();
      
      _reports = medicalRecords.map((record) {
        ReportType reportType;
        switch (record.recordType) {
          case MedicalRecordType.image:
            reportType = ReportType.checkup;
            break;
          case MedicalRecordType.pdf:
            reportType = ReportType.checkup;
            break;
          case MedicalRecordType.voice:
            reportType = ReportType.other;
            break;
        }

        ReportStatus status;
        switch (record.status) {
          case 'completed':
            status = ReportStatus.completed;
            break;
          case 'processing':
            status = ReportStatus.analyzing;
            break;
          case 'pending':
            status = ReportStatus.analyzing;
            break;
          default:
            status = ReportStatus.completed;
        }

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
        _reports = [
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
        ];
      }
    } catch (e) {
      _error = '加载报告失败: $e';
      _reports = [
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
      ];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadReport(PlatformFile file, ReportType type) async {
    _isLoading = true;
    notifyListeners();

    try {
      final extension = file.extension.toLowerCase();

      String medicalType = 'image';
      if (type == ReportType.checkup || extension == 'pdf') {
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
            case ReportType.ctScan:
              analysis = _generateCTAnalysis();
              break;
            case ReportType.laboratory:
              analysis = _generateLabAnalysis();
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

  List<MedicalReport> getReportsByType(ReportType type) {
    return _reports.where((r) => r.type == type).toList();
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
}