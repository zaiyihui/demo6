import 'package:flutter/material.dart';
import '../config/theme.dart';

// === 风险等级 ===
enum RiskLevel {
  low,
  medium,
  high,
  critical,
}

extension RiskLevelExtension on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.low:
        return '低风险';
      case RiskLevel.medium:
        return '中风险';
      case RiskLevel.high:
        return '高风险';
      case RiskLevel.critical:
        return '极高风险';
    }
  }

  Color get color {
    switch (this) {
      case RiskLevel.low:
        return AppColors.successGreen;
      case RiskLevel.medium:
        return AppColors.warningOrange;
      case RiskLevel.high:
        return AppColors.dangerRed;
      case RiskLevel.critical:
        return const Color(0xFFB71C1C);
    }
  }

  String get icon {
    switch (this) {
      case RiskLevel.low:
        return '🟢';
      case RiskLevel.medium:
        return '🟡';
      case RiskLevel.high:
        return '🟠';
      case RiskLevel.critical:
        return '🔴';
    }
  }

  String get description {
    switch (this) {
      case RiskLevel.low:
        return '发生率较低，一般无需特殊预防';
      case RiskLevel.medium:
        return '有一定发生概率，需注意观察';
      case RiskLevel.high:
        return '发生率较高，建议主动预防';
      case RiskLevel.critical:
        return '发生率极高，需密切监测';
    }
  }
}

// === 严重程度 ===
enum SeverityLevel {
  mild,
  moderate,
  severe,
  lifeThreatening,
}

extension SeverityLevelExtension on SeverityLevel {
  String get label {
    switch (this) {
      case SeverityLevel.mild:
        return '轻度';
      case SeverityLevel.moderate:
        return '中度';
      case SeverityLevel.severe:
        return '重度';
      case SeverityLevel.lifeThreatening:
        return '危及生命';
    }
  }

  Color get color {
    switch (this) {
      case SeverityLevel.mild:
        return AppColors.successGreen;
      case SeverityLevel.moderate:
        return AppColors.warningOrange;
      case SeverityLevel.severe:
        return AppColors.dangerRed;
      case SeverityLevel.lifeThreatening:
        return const Color(0xFFB71C1C);
    }
  }
}

// === 上传文件类型 ===
enum UploadFileType {
  text,
  pdf,
  image,
  other,
}

// === 疾病 ===
class Disease {
  final String id;
  final String name;
  final String icon;
  final String description;

  Disease({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
  });
}

// === 疾病信息 ===
class DiseaseInfo {
  final String id;
  final String name;
  final String category;
  final String description;
  final List<String> commonSymptoms;
  final List<String> riskFactors;
  final String icdCode;

  DiseaseInfo({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.commonSymptoms,
    required this.riskFactors,
    required this.icdCode,
  });

  factory DiseaseInfo.fromJson(Map<String, dynamic> json) {
    return DiseaseInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      commonSymptoms: List<String>.from(json['commonSymptoms'] ?? []),
      riskFactors: List<String>.from(json['riskFactors'] ?? []),
      icdCode: json['icdCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'commonSymptoms': commonSymptoms,
      'riskFactors': riskFactors,
      'icdCode': icdCode,
    };
  }
}

// === 并发症信息 ===
class ComplicationInfo {
  final String id;
  final String name;
  final String description;
  final RiskLevel riskLevel;
  final double incidenceRate;
  final String incidenceRateDisplay;
  final List<String> clinicalManifestations;
  final List<String> riskFactors;
  final List<String> preventiveMeasures;
  final List<String> treatmentOptions;
  final String onsetTime;
  final String recoveryTime;
  final SeverityLevel severity;
  final String source;
  final String lastUpdated;
  final String? recommendedAction;

  ComplicationInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.riskLevel,
    this.incidenceRate = 0.0,
    this.incidenceRateDisplay = '',
    required this.clinicalManifestations,
    this.riskFactors = const [],
    required this.preventiveMeasures,
    this.treatmentOptions = const [],
    this.onsetTime = '',
    this.recoveryTime = '',
    this.severity = SeverityLevel.mild,
    this.source = '',
    this.lastUpdated = '',
    this.recommendedAction,
  });

  factory ComplicationInfo.fromJson(Map<String, dynamic> json) {
    return ComplicationInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      riskLevel: RiskLevel.values[json['riskLevel'] ?? 0],
      incidenceRate: (json['incidenceRate'] ?? 0).toDouble(),
      incidenceRateDisplay: json['incidenceRateDisplay'] ?? '',
      clinicalManifestations: List<String>.from(json['clinicalManifestations'] ?? []),
      riskFactors: List<String>.from(json['riskFactors'] ?? []),
      preventiveMeasures: List<String>.from(json['preventiveMeasures'] ?? []),
      treatmentOptions: List<String>.from(json['treatmentOptions'] ?? []),
      onsetTime: json['onsetTime'] ?? '',
      recoveryTime: json['recoveryTime'] ?? '',
      severity: SeverityLevel.values[json['severity'] ?? 0],
      source: json['source'] ?? '',
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'riskLevel': riskLevel.index,
      'incidenceRate': incidenceRate,
      'incidenceRateDisplay': incidenceRateDisplay,
      'clinicalManifestations': clinicalManifestations,
      'riskFactors': riskFactors,
      'preventiveMeasures': preventiveMeasures,
      'treatmentOptions': treatmentOptions,
      'onsetTime': onsetTime,
      'recoveryTime': recoveryTime,
      'severity': severity.index,
      'source': source,
      'lastUpdated': lastUpdated,
    };
  }
}

// === 术后症状 ===
class PostoperativeSymptom {
  final String id;
  final String name;
  final String description;
  final String onsetTime;
  final String duration;
  final SeverityLevel severity;
  final bool isNormal;
  final List<String> copingStrategies;
  final String warningSigns;
  final String source;

  PostoperativeSymptom({
    required this.id,
    required this.name,
    required this.description,
    required this.onsetTime,
    required this.duration,
    required this.severity,
    required this.isNormal,
    required this.copingStrategies,
    required this.warningSigns,
    required this.source,
  });

  factory PostoperativeSymptom.fromJson(Map<String, dynamic> json) {
    return PostoperativeSymptom(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      onsetTime: json['onsetTime'] ?? '',
      duration: json['duration'] ?? '',
      severity: SeverityLevel.values[json['severity'] ?? 0],
      isNormal: json['isNormal'] ?? true,
      copingStrategies: List<String>.from(json['copingStrategies'] ?? []),
      warningSigns: json['warningSigns'] ?? '',
      source: json['source'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'onsetTime': onsetTime,
      'duration': duration,
      'severity': severity.index,
      'isNormal': isNormal,
      'copingStrategies': copingStrategies,
      'warningSigns': warningSigns,
      'source': source,
    };
  }
}

// === 分析结果 ===
class ComplicationAnalysisResult {
  final String id;
  final DateTime analysisTime;
  final List<UploadedFile> uploadedFiles;
  final String userDescription;
  final DiseaseInfo? identifiedDisease;
  final double confidence;
  final List<ComplicationInfo> complications;
  final List<PostoperativeSymptom> postoperativeSymptoms;
  final String overallRiskAssessment;
  final List<String> recommendations;
  final bool hadSurgery;
  final String? surgeryType;
  final String? diseaseName;
  final String? overallRisk;

  ComplicationAnalysisResult({
    required this.id,
    required this.analysisTime,
    required this.uploadedFiles,
    required this.userDescription,
    this.identifiedDisease,
    required this.confidence,
    required this.complications,
    required this.postoperativeSymptoms,
    required this.overallRiskAssessment,
    required this.recommendations,
    this.hadSurgery = false,
    this.surgeryType,
    this.diseaseName,
    this.overallRisk,
  });

  factory ComplicationAnalysisResult.fromJson(Map<String, dynamic> json) {
    return ComplicationAnalysisResult(
      id: json['id'] ?? '',
      analysisTime: DateTime.parse(json['analysisTime'] ?? DateTime.now().toIso8601String()),
      uploadedFiles: ((json['uploadedFiles'] as List?) ?? [])
          .map((f) => UploadedFile.fromJson(f))
          .toList(),
      userDescription: json['userDescription'] ?? '',
      identifiedDisease: json['identifiedDisease'] != null
          ? DiseaseInfo.fromJson(json['identifiedDisease'])
          : null,
      confidence: (json['confidence'] ?? 0).toDouble(),
      complications: ((json['complications'] as List?) ?? [])
          .map((c) => ComplicationInfo.fromJson(c))
          .toList(),
      postoperativeSymptoms: ((json['postoperativeSymptoms'] as List?) ?? [])
          .map((s) => PostoperativeSymptom.fromJson(s))
          .toList(),
      overallRiskAssessment: json['overallRiskAssessment'] ?? '',
      recommendations: List<String>.from(json['recommendations'] ?? []),
      hadSurgery: json['hadSurgery'] ?? false,
      surgeryType: json['surgeryType'],
      diseaseName: json['diseaseName'],
      overallRisk: json['overallRisk'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'analysisTime': analysisTime.toIso8601String(),
      'uploadedFiles': uploadedFiles.map((f) => f.toJson()).toList(),
      'userDescription': userDescription,
      'identifiedDisease': identifiedDisease?.toJson(),
      'confidence': confidence,
      'complications': complications.map((c) => c.toJson()).toList(),
      'postoperativeSymptoms': postoperativeSymptoms.map((s) => s.toJson()).toList(),
      'overallRiskAssessment': overallRiskAssessment,
      'recommendations': recommendations,
      'hadSurgery': hadSurgery,
      'surgeryType': surgeryType,
    };
  }
}

// === 上传文件 ===
class UploadedFile {
  final String id;
  final String name;
  final String path;
  final UploadFileType type;
  final int size;
  final DateTime uploadedAt;

  UploadedFile({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.size,
    required this.uploadedAt,
  });

  factory UploadedFile.fromJson(Map<String, dynamic> json) {
    return UploadedFile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      path: json['path'] ?? '',
      type: UploadFileType.values[json['type'] ?? 3],
      size: json['size'] ?? 0,
      uploadedAt: DateTime.parse(json['uploadedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'type': type.index,
      'size': size,
      'uploadedAt': uploadedAt.toIso8601String(),
    };
  }
}