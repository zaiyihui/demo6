import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/models/medical_report.dart';
import 'package:rehabilitation_assistant/providers/report_provider.dart';
import 'package:rehabilitation_assistant/services/encryption_service.dart';

void main() {
  group('Medical Report Model Tests', () {
    test('ReportType extension returns correct label', () {
      expect(ReportType.checkup.label, '检查报告');
      expect(ReportType.ctScan.label, 'CT影像');
      expect(ReportType.laboratory.label, '检验报告');
      expect(ReportType.other.label, '其他报告');
    });

    test('ReportType extension returns correct icon', () {
      expect(ReportType.checkup.icon, '📋');
      expect(ReportType.ctScan.icon, '🩻');
      expect(ReportType.laboratory.icon, '🧪');
      expect(ReportType.other.icon, '📄');
    });

    test('ReportStatus extension returns correct label', () {
      expect(ReportStatus.uploading.label, '上传中');
      expect(ReportStatus.analyzing.label, '分析中');
      expect(ReportStatus.completed.label, '已完成');
      expect(ReportStatus.error.label, '出错');
    });

    test('MedicalReport can be converted to and from JSON', () {
      final report = MedicalReport(
        id: 1,
        userId: 1,
        fileName: 'test_report.pdf',
        fileUrl: 'https://example.com/report.pdf',
        type: ReportType.checkup,
        status: ReportStatus.completed,
        uploadedAt: DateTime(2024, 1, 1),
        analyzedAt: DateTime(2024, 1, 1),
      );

      final json = report.toJson();
      final decoded = MedicalReport.fromJson(json);

      expect(decoded.id, report.id);
      expect(decoded.fileName, report.fileName);
      expect(decoded.type, report.type);
      expect(decoded.status, report.status);
    });

    test('MedicalReport copyWith works correctly', () {
      final original = MedicalReport(
        id: 1,
        userId: 1,
        fileName: 'original.pdf',
        fileUrl: '',
        type: ReportType.checkup,
        status: ReportStatus.completed,
        uploadedAt: DateTime(2024, 1, 1),
      );

      final updated = original.copyWith(
        fileName: 'updated.pdf',
        status: ReportStatus.analyzing,
      );

      expect(updated.id, 1);
      expect(updated.fileName, 'updated.pdf');
      expect(updated.status, ReportStatus.analyzing);
      expect(updated.type, ReportType.checkup);
    });
  });

  group('Report Provider Tests', () {
    late ReportProvider provider;

    setUp(() {
      provider = ReportProvider();
    });

    test('Initial state is correct', () {
      expect(provider.reports, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
    });

    test('loadReports populates reports list', () async {
      await provider.loadReports();

      expect(provider.reports, isNotEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
    });

    test('getReportsByType returns filtered reports', () async {
      await provider.loadReports();

      final checkupReports = provider.getReportsByType(ReportType.checkup);
      expect(checkupReports.isNotEmpty, isTrue);
      expect(checkupReports.every((r) => r.type == ReportType.checkup), isTrue);
    });

    test('deleteReport removes report from list', () async {
      await provider.loadReports();
      final initialCount = provider.reports.length;
      final reportToDelete = provider.reports.first;

      await provider.deleteReport(reportToDelete.id);

      expect(provider.reports.length, initialCount - 1);
      expect(provider.reports.any((r) => r.id == reportToDelete.id), isFalse);
    });
  });

  group('Encryption Service Tests', () {
    test('encryptReport and decryptReport round trip works', () {
      final originalData = {
        'summary': 'Test summary',
        'findings': [{'name': 'Test', 'value': '100'}],
        'recommendations': ['Test recommendation'],
      };

      final encrypted = EncryptionService.encryptReport(originalData);
      final decrypted = EncryptionService.decryptReport(encrypted);

      expect(decrypted, isNotNull);
      expect(decrypted!['summary'], originalData['summary']);
    });

    test('generateSecureToken returns valid token', () {
      final token = EncryptionService.generateSecureToken(16);
      
      expect(token, isNotEmpty);
      expect(token.length, greaterThanOrEqualTo(20));
    });

    test('computeDataHash and verifyDataIntegrity work together', () {
      final data = {'key': 'value', 'number': 123};
      final hash = EncryptionService.computeDataHash(data);

      expect(EncryptionService.verifyDataIntegrity(data, hash), isTrue);
      expect(EncryptionService.verifyDataIntegrity({'key': 'different'}, hash), isFalse);
    });
  });
}