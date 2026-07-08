import 'package:flutter/material.dart';

enum ReportType {
  checkup,
  laboratory,
  ctScan,
  mriScan,
  xRay,
  pathology,
  dischargeSummary,
  diagnosis,
  prescription,
  other,
}

enum ReportStatus {
  uploading,
  analyzing,
  completed,
  error,
}

extension ReportTypeExtension on ReportType {
  String get label {
    switch (this) {
      case ReportType.checkup:
        return '检查报告';
      case ReportType.laboratory:
        return '检验报告';
      case ReportType.ctScan:
        return 'CT影像';
      case ReportType.mriScan:
        return 'MRI影像';
      case ReportType.xRay:
        return 'X光片';
      case ReportType.pathology:
        return '病理报告';
      case ReportType.dischargeSummary:
        return '出院小结';
      case ReportType.diagnosis:
        return '诊断证明';
      case ReportType.prescription:
        return '处方单';
      case ReportType.other:
        return '其他报告';
    }
  }

  String get icon {
    switch (this) {
      case ReportType.checkup:
        return '📋';
      case ReportType.laboratory:
        return '🧪';
      case ReportType.ctScan:
        return '🩻';
      case ReportType.mriScan:
        return '🩻';
      case ReportType.xRay:
        return '📷';
      case ReportType.pathology:
        return '🔬';
      case ReportType.dischargeSummary:
        return '📝';
      case ReportType.diagnosis:
        return '🏥';
      case ReportType.prescription:
        return '💊';
      case ReportType.other:
        return '📄';
    }
  }

  String get category {
    switch (this) {
      case ReportType.checkup:
      case ReportType.laboratory:
        return '检查检验';
      case ReportType.ctScan:
      case ReportType.mriScan:
      case ReportType.xRay:
        return '影像资料';
      case ReportType.pathology:
        return '病理检查';
      case ReportType.dischargeSummary:
      case ReportType.diagnosis:
        return '诊断文书';
      case ReportType.prescription:
        return '医嘱处方';
      case ReportType.other:
        return '其他';
    }
  }
}

extension ReportStatusExtension on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.uploading:
        return '上传中';
      case ReportStatus.analyzing:
        return '分析中';
      case ReportStatus.completed:
        return '已完成';
      case ReportStatus.error:
        return '出错';
    }
  }

  Color get color {
    switch (this) {
      case ReportStatus.uploading:
        return Colors.blue;
      case ReportStatus.analyzing:
        return Colors.orange;
      case ReportStatus.completed:
        return Colors.green;
      case ReportStatus.error:
        return Colors.red;
    }
  }
}

class MedicalReport {
  final int id;
  final int userId;
  final String fileName;
  final String fileUrl;
  final ReportType type;
  final ReportStatus status;
  final String? thumbnailUrl;
  final ReportAnalysis? analysis;
  final DateTime uploadedAt;
  final DateTime? analyzedAt;

  MedicalReport({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.fileUrl,
    required this.type,
    required this.status,
    this.thumbnailUrl,
    this.analysis,
    required this.uploadedAt,
    this.analyzedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'type': type.index,
      'status': status.index,
      'thumbnailUrl': thumbnailUrl,
      'analysis': analysis?.toJson(),
      'uploadedAt': uploadedAt.toIso8601String(),
      'analyzedAt': analyzedAt?.toIso8601String(),
    };
  }

  factory MedicalReport.fromJson(Map<String, dynamic> json) {
    return MedicalReport(
      id: json['id'],
      userId: json['userId'],
      fileName: json['fileName'],
      fileUrl: json['fileUrl'],
      type: ReportType.values[json['type']],
      status: ReportStatus.values[json['status']],
      thumbnailUrl: json['thumbnailUrl'],
      analysis: json['analysis'] != null ? ReportAnalysis.fromJson(json['analysis']) : null,
      uploadedAt: DateTime.parse(json['uploadedAt']),
      analyzedAt: json['analyzedAt'] != null ? DateTime.parse(json['analyzedAt']) : null,
    );
  }

  MedicalReport copyWith({
    int? id,
    int? userId,
    String? fileName,
    String? fileUrl,
    ReportType? type,
    ReportStatus? status,
    String? thumbnailUrl,
    ReportAnalysis? analysis,
    DateTime? uploadedAt,
    DateTime? analyzedAt,
  }) {
    return MedicalReport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      type: type ?? this.type,
      status: status ?? this.status,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      analysis: analysis ?? this.analysis,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      analyzedAt: analyzedAt ?? this.analyzedAt,
    );
  }
}

class ReportAnalysis {
  final String summary;
  final List<MedicalFinding> findings;
  final List<String> recommendations;
  final String? healthScore;

  ReportAnalysis({
    required this.summary,
    required this.findings,
    required this.recommendations,
    this.healthScore,
  });

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'findings': findings.map((f) => f.toJson()).toList(),
      'recommendations': recommendations,
      'healthScore': healthScore,
    };
  }

  factory ReportAnalysis.fromJson(Map<String, dynamic> json) {
    return ReportAnalysis(
      summary: json['summary'],
      findings: (json['findings'] as List).map((f) => MedicalFinding.fromJson(f)).toList(),
      recommendations: List<String>.from(json['recommendations']),
      healthScore: json['healthScore'],
    );
  }
}

class MedicalFinding {
  final String category;
  final String name;
  final String value;
  final String? unit;
  final String? referenceRange;
  final FindingStatus status;

  MedicalFinding({
    required this.category,
    required this.name,
    required this.value,
    this.unit,
    this.referenceRange,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'name': name,
      'value': value,
      'unit': unit,
      'referenceRange': referenceRange,
      'status': status.index,
    };
  }

  factory MedicalFinding.fromJson(Map<String, dynamic> json) {
    return MedicalFinding(
      category: json['category'],
      name: json['name'],
      value: json['value'],
      unit: json['unit'],
      referenceRange: json['referenceRange'],
      status: FindingStatus.values[json['status']],
    );
  }
}

enum FindingStatus {
  normal,
  low,
  high,
  abnormal,
}

extension FindingStatusExtension on FindingStatus {
  String get label {
    switch (this) {
      case FindingStatus.normal:
        return '正常';
      case FindingStatus.low:
        return '偏低';
      case FindingStatus.high:
        return '偏高';
      case FindingStatus.abnormal:
        return '异常';
    }
  }

  Color get color {
    switch (this) {
      case FindingStatus.normal:
        return Colors.green;
      case FindingStatus.low:
        return Colors.orange;
      case FindingStatus.high:
        return Colors.red;
      case FindingStatus.abnormal:
        return Colors.red;
    }
  }
}
