/// 患者档案模型
class PatientProfile {
  final int id;
  final int userId;
  final String diagnosis; // 诊断详情
  final DateTime surgeryDate; // 手术日期
  final String? surgeonName; // 主刀医师姓名
  final String? surgeonTitle; // 主刀医师职称
  final String? hospital; // 手术医院
  final String? surgeryType; // 手术类型
  final List<String> medicationHistory; // 既往用药记录
  final String? allergies; // 过敏史
  final String? chronicDiseases; // 慢性病史
  final DateTime createdAt;
  final DateTime updatedAt;

  PatientProfile({
    required this.id,
    required this.userId,
    required this.diagnosis,
    required this.surgeryDate,
    this.surgeonName,
    this.surgeonTitle,
    this.hospital,
    this.surgeryType,
    List<String>? medicationHistory,
    this.allergies,
    this.chronicDiseases,
    required this.createdAt,
    required this.updatedAt,
  }) : medicationHistory = medicationHistory ?? [];

  factory PatientProfile.fromJson(Map<String, dynamic> json) {
    return PatientProfile(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      diagnosis: json['diagnosis'] ?? '',
      surgeryDate: json['surgery_date'] != null
          ? DateTime.parse(json['surgery_date'])
          : DateTime.now(),
      surgeonName: json['surgeon_name'],
      surgeonTitle: json['surgeon_title'],
      hospital: json['hospital'],
      surgeryType: json['surgery_type'],
      medicationHistory: json['medication_history'] != null
          ? List<String>.from(json['medication_history'])
          : [],
      allergies: json['allergies'],
      chronicDiseases: json['chronic_diseases'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'diagnosis': diagnosis,
      'surgery_date': surgeryDate.toIso8601String(),
      'surgeon_name': surgeonName,
      'surgeon_title': surgeonTitle,
      'hospital': hospital,
      'surgery_type': surgeryType,
      'medication_history': medicationHistory,
      'allergies': allergies,
      'chronic_diseases': chronicDiseases,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PatientProfile copyWith({
    int? id,
    int? userId,
    String? diagnosis,
    DateTime? surgeryDate,
    String? surgeonName,
    String? surgeonTitle,
    String? hospital,
    String? surgeryType,
    List<String>? medicationHistory,
    String? allergies,
    String? chronicDiseases,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PatientProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      diagnosis: diagnosis ?? this.diagnosis,
      surgeryDate: surgeryDate ?? this.surgeryDate,
      surgeonName: surgeonName ?? this.surgeonName,
      surgeonTitle: surgeonTitle ?? this.surgeonTitle,
      hospital: hospital ?? this.hospital,
      surgeryType: surgeryType ?? this.surgeryType,
      medicationHistory: medicationHistory ?? this.medicationHistory,
      allergies: allergies ?? this.allergies,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 计算术后天数
  int get daysAfterSurgery {
    return DateTime.now().difference(surgeryDate).inDays;
  }

  /// 获取康复阶段
  String get recoveryStage {
    final days = daysAfterSurgery;
    if (days < 7) {
      return '术后早期';
    } else if (days < 30) {
      return '术后恢复期';
    } else if (days < 90) {
      return '术后稳定期';
    } else {
      return '术后康复期';
    }
  }
}

/// 康复阶段信息
class RecoveryStageInfo {
  final String stage;
  final String description;
  final List<String> tips;
  final List<String> warnings;

  const RecoveryStageInfo({
    required this.stage,
    required this.description,
    required this.tips,
    required this.warnings,
  });

  static RecoveryStageInfo getInfo(int daysAfterSurgery) {
    if (daysAfterSurgery < 7) {
      return const RecoveryStageInfo(
        stage: '术后早期（1-7天）',
        description: '术后恢复的关键时期，需要密切观察伤口情况和身体反应。',
        tips: [
          '保持伤口清洁干燥',
          '按时服用止痛药和消炎药',
          '适量下床活动，促进血液循环',
          '多饮水，帮助排出麻醉药物',
          '保持充足休息',
        ],
        warnings: [
          '避免剧烈运动',
          '不要提重物',
          '忌食辛辣刺激食物',
          '禁止饮酒',
          '伤口不要沾水',
        ],
      );
    } else if (daysAfterSurgery < 30) {
      return const RecoveryStageInfo(
        stage: '术后恢复期（8-30天）',
        description: '身体逐渐恢复，但仍需注意休养和营养补充。',
        tips: [
          '逐步增加活动量',
          '坚持康复训练',
          '保持均衡饮食',
          '按时复查',
          '记录身体变化',
        ],
        warnings: [
          '不可过度劳累',
          '避免久坐久站',
          '继续忌口',
          '禁止烟酒',
        ],
      );
    } else if (daysAfterSurgery < 90) {
      return const RecoveryStageInfo(
        stage: '术后稳定期（31-90天）',
        description: '身体状态逐渐稳定，可以恢复正常生活节奏。',
        tips: [
          '适度增加运动量',
          '保持良好作息',
          '定期体检',
          '继续康复训练',
          '注意营养补充',
        ],
        warnings: [
          '避免重体力劳动',
          '注意伤口保护',
          '遵医嘱用药',
        ],
      );
    } else {
      return const RecoveryStageInfo(
        stage: '术后康复期（90天后）',
        description: '基本恢复正常生活，但仍需注意保养。',
        tips: [
          '保持健康生活方式',
          '定期复查',
          '坚持适度运动',
          '均衡营养',
        ],
        warnings: [
          '如有不适及时就医',
          '遵医嘱定期复查',
        ],
      );
    }
  }
}
