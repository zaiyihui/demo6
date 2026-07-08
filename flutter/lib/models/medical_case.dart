import 'package:flutter/material.dart';

enum DiseaseType {
  cardiovascular,
  respiratory,
  digestive,
  neurological,
  musculoskeletal,
  endocrine,
  urinary,
  hematological,
  infectious,
  neoplastic,
  other,
}

extension DiseaseTypeExtension on DiseaseType {
  String get label {
    switch (this) {
      case DiseaseType.cardiovascular:
        return '心血管疾病';
      case DiseaseType.respiratory:
        return '呼吸系统疾病';
      case DiseaseType.digestive:
        return '消化系统疾病';
      case DiseaseType.neurological:
        return '神经系统疾病';
      case DiseaseType.musculoskeletal:
        return '骨骼肌肉疾病';
      case DiseaseType.endocrine:
        return '内分泌疾病';
      case DiseaseType.urinary:
        return '泌尿系统疾病';
      case DiseaseType.hematological:
        return '血液系统疾病';
      case DiseaseType.infectious:
        return '感染性疾病';
      case DiseaseType.neoplastic:
        return '肿瘤疾病';
      case DiseaseType.other:
        return '其他疾病';
    }
  }

  IconData get icon {
    switch (this) {
      case DiseaseType.cardiovascular:
        return Icons.favorite;
      case DiseaseType.respiratory:
        return Icons.wind_power;
      case DiseaseType.digestive:
        return Icons.restaurant;
      case DiseaseType.neurological:
        return Icons.note;
      case DiseaseType.musculoskeletal:
        return Icons.medical_information;
      case DiseaseType.endocrine:
        return Icons.insights;
      case DiseaseType.urinary:
        return Icons.water_drop;
      case DiseaseType.hematological:
        return Icons.bloodtype;
      case DiseaseType.infectious:
        return Icons.bug_report;
      case DiseaseType.neoplastic:
        return Icons.warning;
      case DiseaseType.other:
        return Icons.health_and_safety;
    }
  }

  Color get color {
    switch (this) {
      case DiseaseType.cardiovascular:
        return Colors.red;
      case DiseaseType.respiratory:
        return Colors.blue;
      case DiseaseType.digestive:
        return Colors.orange;
      case DiseaseType.neurological:
        return Colors.purple;
      case DiseaseType.musculoskeletal:
        return Colors.green;
      case DiseaseType.endocrine:
        return Colors.yellow;
      case DiseaseType.urinary:
        return Colors.cyan;
      case DiseaseType.hematological:
        return Colors.pink;
      case DiseaseType.infectious:
        return Colors.indigo;
      case DiseaseType.neoplastic:
        return Colors.deepOrange;
      case DiseaseType.other:
        return Colors.grey;
    }
  }
}

class DiseaseHistory {
  final int id;
  final int userId;
  final String diseaseName;
  final DiseaseType diseaseType;
  final String? diagnosisDate;
  final String? diagnosisHospital;
  final String? doctorName;
  final String? description;
  final String? treatmentPlan;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DiseaseHistory({
    required this.id,
    required this.userId,
    required this.diseaseName,
    required this.diseaseType,
    this.diagnosisDate,
    this.diagnosisHospital,
    this.doctorName,
    this.description,
    this.treatmentPlan,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'diseaseName': diseaseName,
      'diseaseType': diseaseType.index,
      'diagnosisDate': diagnosisDate,
      'diagnosisHospital': diagnosisHospital,
      'doctorName': doctorName,
      'description': description,
      'treatmentPlan': treatmentPlan,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory DiseaseHistory.fromJson(Map<String, dynamic> json) {
    return DiseaseHistory(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      diseaseName: json['diseaseName'] ?? '',
      diseaseType: DiseaseType.values[json['diseaseType'] ?? 0],
      diagnosisDate: json['diagnosisDate'],
      diagnosisHospital: json['diagnosisHospital'],
      doctorName: json['doctorName'],
      description: json['description'],
      treatmentPlan: json['treatmentPlan'],
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  DiseaseHistory copyWith({
    int? id,
    int? userId,
    String? diseaseName,
    DiseaseType? diseaseType,
    String? diagnosisDate,
    String? diagnosisHospital,
    String? doctorName,
    String? description,
    String? treatmentPlan,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DiseaseHistory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      diseaseName: diseaseName ?? this.diseaseName,
      diseaseType: diseaseType ?? this.diseaseType,
      diagnosisDate: diagnosisDate ?? this.diagnosisDate,
      diagnosisHospital: diagnosisHospital ?? this.diagnosisHospital,
      doctorName: doctorName ?? this.doctorName,
      description: description ?? this.description,
      treatmentPlan: treatmentPlan ?? this.treatmentPlan,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum SurgeryType {
  laparoscopic,
  open,
  minimallyInvasive,
  robotic,
  endoscopic,
  other,
}

extension SurgeryTypeExtension on SurgeryType {
  String get label {
    switch (this) {
      case SurgeryType.laparoscopic:
        return '腹腔镜手术';
      case SurgeryType.open:
        return '开腹手术';
      case SurgeryType.minimallyInvasive:
        return '微创手术';
      case SurgeryType.robotic:
        return '机器人手术';
      case SurgeryType.endoscopic:
        return '内镜手术';
      case SurgeryType.other:
        return '其他手术';
    }
  }
}

class SurgeryHistory {
  final int id;
  final int userId;
  final String surgeryName;
  final SurgeryType surgeryType;
  final String? surgeryDate;
  final String? hospital;
  final String? surgeonName;
  final String? surgeonTitle;
  final String? description;
  final String? preOperativeDiagnosis;
  final String? postOperativeDiagnosis;
  final String? complications;
  final String? recoveryStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SurgeryHistory({
    required this.id,
    required this.userId,
    required this.surgeryName,
    required this.surgeryType,
    this.surgeryDate,
    this.hospital,
    this.surgeonName,
    this.surgeonTitle,
    this.description,
    this.preOperativeDiagnosis,
    this.postOperativeDiagnosis,
    this.complications,
    this.recoveryStatus,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'surgeryName': surgeryName,
      'surgeryType': surgeryType.index,
      'surgeryDate': surgeryDate,
      'hospital': hospital,
      'surgeonName': surgeonName,
      'surgeonTitle': surgeonTitle,
      'description': description,
      'preOperativeDiagnosis': preOperativeDiagnosis,
      'postOperativeDiagnosis': postOperativeDiagnosis,
      'complications': complications,
      'recoveryStatus': recoveryStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory SurgeryHistory.fromJson(Map<String, dynamic> json) {
    return SurgeryHistory(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      surgeryName: json['surgeryName'] ?? '',
      surgeryType: SurgeryType.values[json['surgeryType'] ?? 0],
      surgeryDate: json['surgeryDate'],
      hospital: json['hospital'],
      surgeonName: json['surgeonName'],
      surgeonTitle: json['surgeonTitle'],
      description: json['description'],
      preOperativeDiagnosis: json['preOperativeDiagnosis'],
      postOperativeDiagnosis: json['postOperativeDiagnosis'],
      complications: json['complications'],
      recoveryStatus: json['recoveryStatus'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  SurgeryHistory copyWith({
    int? id,
    int? userId,
    String? surgeryName,
    SurgeryType? surgeryType,
    String? surgeryDate,
    String? hospital,
    String? surgeonName,
    String? surgeonTitle,
    String? description,
    String? preOperativeDiagnosis,
    String? postOperativeDiagnosis,
    String? complications,
    String? recoveryStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SurgeryHistory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      surgeryName: surgeryName ?? this.surgeryName,
      surgeryType: surgeryType ?? this.surgeryType,
      surgeryDate: surgeryDate ?? this.surgeryDate,
      hospital: hospital ?? this.hospital,
      surgeonName: surgeonName ?? this.surgeonName,
      surgeonTitle: surgeonTitle ?? this.surgeonTitle,
      description: description ?? this.description,
      preOperativeDiagnosis: preOperativeDiagnosis ?? this.preOperativeDiagnosis,
      postOperativeDiagnosis: postOperativeDiagnosis ?? this.postOperativeDiagnosis,
      complications: complications ?? this.complications,
      recoveryStatus: recoveryStatus ?? this.recoveryStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MedicalCaseSummary {
  final String summaryId;
  final String title;
  final DateTime generatedAt;
  final String content;
  final List<String> keyFindings;
  final List<String> recommendations;
  final double confidence;

  MedicalCaseSummary({
    required this.summaryId,
    required this.title,
    required this.generatedAt,
    required this.content,
    required this.keyFindings,
    required this.recommendations,
    required this.confidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'summaryId': summaryId,
      'title': title,
      'generatedAt': generatedAt.toIso8601String(),
      'content': content,
      'keyFindings': keyFindings,
      'recommendations': recommendations,
      'confidence': confidence,
    };
  }

  factory MedicalCaseSummary.fromJson(Map<String, dynamic> json) {
    return MedicalCaseSummary(
      summaryId: json['summaryId'] ?? '',
      title: json['title'] ?? '',
      generatedAt: json['generatedAt'] != null ? DateTime.parse(json['generatedAt']) : DateTime.now(),
      content: json['content'] ?? '',
      keyFindings: (json['keyFindings'] as List?)?.map((e) => e.toString()).toList() ?? [],
      recommendations: (json['recommendations'] as List?)?.map((e) => e.toString()).toList() ?? [],
      confidence: json['confidence'] ?? 0.0,
    );
  }
}
