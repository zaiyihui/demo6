/// 药品使用类型
enum MedicationUsageType {
  oral,    // 口服
  earDrops, // 滴耳
  topical,  // 外用
}

/// 治疗阶段
enum TreatmentPhase {
  preoperative,  // 术前准备
  postoperative, // 术后恢复
  rehabilitation, // 康复训练
  maintenance,   // 维持治疗
}

extension TreatmentPhaseExtension on TreatmentPhase {
  String get name {
    switch (this) {
      case TreatmentPhase.preoperative:
        return '术前准备';
      case TreatmentPhase.postoperative:
        return '术后恢复';
      case TreatmentPhase.rehabilitation:
        return '康复训练';
      case TreatmentPhase.maintenance:
        return '维持治疗';
    }
  }
}

/// 药品模型
class Medication {
  final int id;
  final int userId;
  final String name;
  final String dosage;
  final MedicationUsageType usageType;
  final String frequency;
  final List<String> reminderTimes;
  final String? videoUrl;
  final bool hasVideo;
  final TreatmentPhase treatmentPhase;
  final DateTime startDate;
  final DateTime endDate;

  Medication({
    required this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.usageType,
    required this.frequency,
    required this.reminderTimes,
    this.videoUrl,
    required this.hasVideo,
    required this.treatmentPhase,
    required this.startDate,
    required this.endDate,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      usageType: _parseUsageType(json['usage_type']),
      frequency: json['frequency'] ?? '',
      reminderTimes: (json['reminder_times'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      videoUrl: json['video_url'],
      hasVideo: json['has_video'] ?? false,
      treatmentPhase: _parseTreatmentPhase(json['treatment_phase']),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : DateTime.now().add(const Duration(days: 30)),
    );
  }

  static MedicationUsageType _parseUsageType(int? type) {
    switch (type) {
      case 1:
        return MedicationUsageType.oral;
      case 2:
        return MedicationUsageType.earDrops;
      case 3:
        return MedicationUsageType.topical;
      default:
        return MedicationUsageType.oral;
    }
  }

  static TreatmentPhase _parseTreatmentPhase(int? phase) {
    switch (phase) {
      case 1:
        return TreatmentPhase.preoperative;
      case 2:
        return TreatmentPhase.postoperative;
      case 3:
        return TreatmentPhase.rehabilitation;
      case 4:
        return TreatmentPhase.maintenance;
      default:
        return TreatmentPhase.postoperative;
    }
  }

  String get usageTypeName {
    switch (usageType) {
      case MedicationUsageType.oral:
        return '口服';
      case MedicationUsageType.earDrops:
        return '滴耳';
      case MedicationUsageType.topical:
        return '外用';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'usage_type': usageType.index + 1,
      'frequency': frequency,
      'reminder_times': reminderTimes,
      'video_url': videoUrl,
      'treatment_phase': treatmentPhase.index + 1,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
    };
  }
}

/// 用药记录
class MedicationLog {
  final int id;
  final int medicationId;
  final int userId;
  final DateTime takenAt;
  final int status; // 0=未服用, 1=已服用, 2=跳过

  MedicationLog({
    required this.id,
    required this.medicationId,
    required this.userId,
    required this.takenAt,
    required this.status,
  });

  factory MedicationLog.fromJson(Map<String, dynamic> json) {
    return MedicationLog(
      id: json['id'] ?? 0,
      medicationId: json['medication_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      takenAt: DateTime.parse(json['taken_at']),
      status: json['status'] ?? 0,
    );
  }
}
