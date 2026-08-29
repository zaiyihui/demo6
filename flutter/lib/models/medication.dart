/// 药品使用类型
enum MedicationUsageType {
  oral,    // 口服
  earDrops, // 滴耳
  topical,  // 外用
  eyeDrops, // 滴眼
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

/// 滴眼液包装类型
enum EyeDropPackageType {
  singleUseVial,  // 单支一次性包装
  bottlePump,     // 瓶装泵压式（如海露）
  bottleSuspension, // 瓶装混悬液（需摇匀）
  bottleNormal,   // 普通瓶装
}

extension EyeDropPackageTypeExtension on EyeDropPackageType {
  String get label {
    switch (this) {
      case EyeDropPackageType.singleUseVial:
        return '单支一次性';
      case EyeDropPackageType.bottlePump:
        return '瓶装泵压';
      case EyeDropPackageType.bottleSuspension:
        return '瓶装混悬液';
      case EyeDropPackageType.bottleNormal:
        return '普通瓶装';
    }
  }
}

/// 阶梯减量步骤
class TaperStep {
  final int step;
  final int dayStart;
  final int dayEnd;
  final DateTime dateStart;
  final DateTime? dateEnd;
  final int timesPerDay;
  final List<String> times;
  final String label;

  TaperStep({
    required this.step,
    required this.dayStart,
    required this.dayEnd,
    required this.dateStart,
    this.dateEnd,
    required this.timesPerDay,
    required this.times,
    required this.label,
  });

  factory TaperStep.fromJson(Map<String, dynamic> json) {
    return TaperStep(
      step: json['step'] ?? 0,
      dayStart: json['day_start'] ?? 0,
      dayEnd: json['day_end'] ?? 0,
      dateStart: DateTime.tryParse(json['date_start'] ?? '') ?? DateTime.now(),
      dateEnd: json['date_end'] != null && (json['date_end'] as String).isNotEmpty
          ? DateTime.tryParse(json['date_end'])
          : null,
      timesPerDay: json['times_per_day'] ?? 0,
      times: (json['times'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      label: json['label'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'day_start': dayStart,
      'day_end': dayEnd,
      'date_start': dateStart.toIso8601String().split('T')[0],
      'date_end': dateEnd?.toIso8601String().split('T')[0] ?? '',
      'times_per_day': timesPerDay,
      'times': times,
      'label': label,
    };
  }
}

/// 阶梯减量规则
class TaperRule {
  final bool enabled;
  final String type; // step_down
  final List<TaperStep> steps;
  final List<String> criticalReminders;

  TaperRule({
    required this.enabled,
    required this.type,
    required this.steps,
    required this.criticalReminders,
  });

  factory TaperRule.fromJson(Map<String, dynamic> json) {
    return TaperRule(
      enabled: json['enabled'] ?? false,
      type: json['type'] ?? 'step_down',
      steps: (json['steps'] as List<dynamic>?)
              ?.map((e) => TaperStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      criticalReminders: (json['critical_reminders'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'type': type,
      'steps': steps.map((s) => s.toJson()).toList(),
      'critical_reminders': criticalReminders,
    };
  }

  /// 根据术后天数获取当前阶梯步骤
  TaperStep? getStepForDay(int dayAfterSurgery) {
    for (final s in steps) {
      if (dayAfterSurgery >= s.dayStart && dayAfterSurgery <= s.dayEnd) {
        return s;
      }
    }
    return null;
  }
}

/// 药品模型
class Medication {
  final int id;
  final int userId;
  final String name;
  final String? brand;              // 商品名（如：氟美童、海露）
  final String dosage;
  final MedicationUsageType usageType;
  final String frequency;
  final List<String> reminderTimes;
  final String? videoUrl;
  final bool hasVideo;
  final TreatmentPhase treatmentPhase;
  final DateTime startDate;
  final DateTime endDate;

  // 滴眼扩展字段
  final String? eyes;               // 'left' | 'right' | 'both'
  final bool? singleUse;            // 是否单支一次性包装
  final bool? preservativeFree;     // 是否不含防腐剂
  final EyeDropPackageType? packageType;
  final String? packageNote;
  final String? category;           // antibiotic / steroid / artificial_tears / cornea_repair
  final String? action;             // 药理作用说明
  final int? intervalMinutesBetweenDrugs; // 不同药物间隔分钟
  final int? dropOrderPriority;     // 同一时段内的滴眼顺序
  final bool? canExtraDose;         // 是否允许按需加滴
  final String? extraDoseTrigger;   // 加滴触发条件
  final List<String>? specialInstructions;

  // 阶梯减量
  final TaperRule? taperRule;

  Medication({
    required this.id,
    required this.userId,
    required this.name,
    this.brand,
    required this.dosage,
    required this.usageType,
    required this.frequency,
    required this.reminderTimes,
    this.videoUrl,
    required this.hasVideo,
    required this.treatmentPhase,
    required this.startDate,
    required this.endDate,
    this.eyes,
    this.singleUse,
    this.preservativeFree,
    this.packageType,
    this.packageNote,
    this.category,
    this.action,
    this.intervalMinutesBetweenDrugs,
    this.dropOrderPriority,
    this.canExtraDose,
    this.extraDoseTrigger,
    this.specialInstructions,
    this.taperRule,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      name: json['name'] ?? '',
      brand: json['brand'],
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
      eyes: json['eyes'],
      singleUse: json['single_use'],
      preservativeFree: json['preservative_free'],
      packageType: _parsePackageType(json['package_type']),
      packageNote: json['package_note'],
      category: json['category'],
      action: json['action'],
      intervalMinutesBetweenDrugs: json['interval_minutes_between_drugs'],
      dropOrderPriority: json['drop_order_priority'],
      canExtraDose: json['can_extra_dose'],
      extraDoseTrigger: json['extra_dose_trigger'],
      specialInstructions: (json['special_instructions'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      taperRule: json['taper_rule'] != null && json['taper_rule'] is Map
          ? TaperRule.fromJson(json['taper_rule'] as Map<String, dynamic>)
          : null,
    );
  }

  static EyeDropPackageType? _parsePackageType(dynamic value) {
    if (value is String) {
      switch (value) {
        case 'single_use_vial':
          return EyeDropPackageType.singleUseVial;
        case 'bottle_pump':
          return EyeDropPackageType.bottlePump;
        case 'bottle_suspension':
          return EyeDropPackageType.bottleSuspension;
        case 'bottle_normal':
          return EyeDropPackageType.bottleNormal;
      }
    }
    return null;
  }

  static MedicationUsageType _parseUsageType(int? type) {
    switch (type) {
      case 1:
        return MedicationUsageType.oral;
      case 2:
        return MedicationUsageType.earDrops;
      case 3:
        return MedicationUsageType.topical;
      case 4:
        return MedicationUsageType.eyeDrops;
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
      case MedicationUsageType.eyeDrops:
        return '滴眼';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'brand': brand,
      'dosage': dosage,
      'usage_type': usageType.index + 1,
      'frequency': frequency,
      'reminder_times': reminderTimes,
      'video_url': videoUrl,
      'treatment_phase': treatmentPhase.index + 1,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'eyes': eyes,
      'single_use': singleUse,
      'preservative_free': preservativeFree,
      'package_type': packageType?.toString().split('.').last,
      'package_note': packageNote,
      'category': category,
      'action': action,
      'interval_minutes_between_drugs': intervalMinutesBetweenDrugs,
      'drop_order_priority': dropOrderPriority,
      'can_extra_dose': canExtraDose,
      'extra_dose_trigger': extraDoseTrigger,
      'special_instructions': specialInstructions,
      'taper_rule': taperRule?.toJson(),
    };
  }

  // ---------- 滴眼辅助方法 ----------

  /// 品牌显示名（商品名 优先）
  String get displayName => (brand != null && brand!.isNotEmpty) ? '$name($brand)' : name;

  /// 根据日期获取当日提醒次数（考虑阶梯减量）
  int getTodayTimesPerDay(DateTime surgeryDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final dayAfter = today.difference(surgeryDate).inDays + 1;
    if (taperRule != null && taperRule!.enabled) {
      final step = taperRule!.getStepForDay(dayAfter);
      if (step != null) return step.timesPerDay;
    }
    return reminderTimes.length;
  }

  /// 根据日期获取当日提醒时间列表（考虑阶梯减量）
  List<String> getTodayReminderTimes(DateTime surgeryDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final dayAfter = today.difference(surgeryDate).inDays + 1;
    if (taperRule != null && taperRule!.enabled) {
      final step = taperRule!.getStepForDay(dayAfter);
      if (step != null) return step.times;
    }
    return reminderTimes;
  }

  /// 是否仍在用药期内
  bool isActive(DateTime now) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final n = DateTime(now.year, now.month, now.day);
    return !n.isBefore(start) && !n.isAfter(end);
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
