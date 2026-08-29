import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// ---------- 眼部档案核心结构 ----------

/// 眼部健康档案（对应 eye_rehab_profile.json）
class EyeRehabProfile {
  final EyeProfileInfo profile;
  final List<EyeMedicationConfig> medications;
  final EyeMedicationGeneralRules medicationGeneralRules;
  final List<RecheckScheduleItem> recheckSchedule;
  final EyeSymptomTemplate symptomTemplate;
  final EyeDailyLife dailyLife;
  final List<RecoveryPhaseItem> recoveryPhases;

  EyeRehabProfile({
    required this.profile,
    required this.medications,
    required this.medicationGeneralRules,
    required this.recheckSchedule,
    required this.symptomTemplate,
    required this.dailyLife,
    required this.recoveryPhases,
  });

  factory EyeRehabProfile.fromJson(Map<String, dynamic> json) {
    return EyeRehabProfile(
      profile: EyeProfileInfo.fromJson(json['profile'] as Map<String, dynamic>),
      medications: (json['medications'] as List<dynamic>)
          .map((e) => EyeMedicationConfig.fromJson(e as Map<String, dynamic>))
          .toList(),
      medicationGeneralRules: EyeMedicationGeneralRules.fromJson(
          json['medication_general_rules'] as Map<String, dynamic>),
      recheckSchedule: (json['recheck_schedule'] as List<dynamic>)
          .map((e) => RecheckScheduleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      symptomTemplate:
          EyeSymptomTemplate.fromJson(json['symptom_template'] as Map<String, dynamic>),
      dailyLife: EyeDailyLife.fromJson(json['daily_life'] as Map<String, dynamic>),
      recoveryPhases: (json['recovery_phases'] as List<dynamic>)
          .map((e) => RecoveryPhaseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// 加载 assets 中的档案（如放在 assets/data 下）
  static Future<EyeRehabProfile> loadFromAsset(String path) async {
    final raw = await rootBundle.loadString(path);
    return EyeRehabProfile.fromJson(json.decode(raw) as Map<String, dynamic>);
  }

  /// 从 JSON 字符串构造（方便后端返回的大字符串直接解析）
  static EyeRehabProfile fromJsonString(String source) {
    return EyeRehabProfile.fromJson(json.decode(source) as Map<String, dynamic>);
  }
}

class EyeProfileInfo {
  final String archiveCreateDate;
  final String surgeryDate;
  final String surgeryHospital;
  final String surgeryMethod;
  final String surgeryPurpose;
  final String anesthesia;
  final int postoperativeDayOnCreate;
  final String currentStatus;
  final String emergencyPhone;
  final List<CoordinatedSurgery> coordinatedSurgeries;

  EyeProfileInfo({
    required this.archiveCreateDate,
    required this.surgeryDate,
    required this.surgeryHospital,
    required this.surgeryMethod,
    required this.surgeryPurpose,
    required this.anesthesia,
    required this.postoperativeDayOnCreate,
    required this.currentStatus,
    required this.emergencyPhone,
    required this.coordinatedSurgeries,
  });

  factory EyeProfileInfo.fromJson(Map<String, dynamic> json) {
    return EyeProfileInfo(
      archiveCreateDate: json['archive_create_date'] as String? ?? '',
      surgeryDate: json['surgery_date'] as String? ?? '',
      surgeryHospital: json['surgery_hospital'] as String? ?? '',
      surgeryMethod: json['surgery_method'] as String? ?? '',
      surgeryPurpose: json['surgery_purpose'] as String? ?? '',
      anesthesia: json['anesthesia'] as String? ?? '',
      postoperativeDayOnCreate: json['postoperative_day_on_create'] as int? ?? 0,
      currentStatus: json['current_status'] as String? ?? '',
      emergencyPhone: json['emergency_phone'] as String? ?? '',
      coordinatedSurgeries: (json['coordinated_surgeries'] as List<dynamic>?)
              ?.map((e) => CoordinatedSurgery.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// 今天是术后第几天
  int get daysAfterSurgeryToday {
    final s = DateTime.tryParse(surgeryDate);
    if (s == null) return 0;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
            .difference(DateTime(s.year, s.month, s.day))
            .inDays +
        1;
  }

  /// 当前处于哪个康复阶段
  RecoveryPhaseItem? getCurrentPhase(List<RecoveryPhaseItem> phases) {
    final d = daysAfterSurgeryToday;
    for (final p in phases) {
      if (d >= p.dayStart && d <= p.dayEnd) return p;
    }
    return null;
  }
}

class CoordinatedSurgery {
  final String name;
  final String surgeryDate;
  final String currentStage;
  final List<String> commonContraindications;
  final String medicationConflict;
  final String lifeRhythm;

  CoordinatedSurgery({
    required this.name,
    required this.surgeryDate,
    required this.currentStage,
    required this.commonContraindications,
    required this.medicationConflict,
    required this.lifeRhythm,
  });

  factory CoordinatedSurgery.fromJson(Map<String, dynamic> json) {
    return CoordinatedSurgery(
      name: json['name'] as String? ?? '',
      surgeryDate: json['surgery_date'] as String? ?? '',
      currentStage: json['current_stage'] as String? ?? '',
      commonContraindications: (json['common_contraindications'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      medicationConflict: json['medication_conflict'] as String? ?? '',
      lifeRhythm: json['life_rhythm'] as String? ?? '',
    );
  }
}

class EyeMedicationConfig {
  final String key;
  final String name;
  final String brand;
  final String dosage;
  final String usageType; // eyeDrops
  final String packageType;
  final String packageNote;
  final bool preservativeFree;
  final bool singleUse;
  final String category;
  final String action;
  final String eyes;
  final String frequencyText;
  final int timesPerDay;
  final List<String> reminderTimes;
  final int intervalMinutesBetweenDrugs;
  final int durationDays;
  final Map<String, dynamic>? taperRule;
  final String startDate;
  final String endDate;
  final String treatmentPhase;
  final bool? canExtraDose;
  final String? extraDoseTrigger;
  final List<String> specialInstructions;
  final int dropOrderPriority;

  EyeMedicationConfig({
    required this.key,
    required this.name,
    required this.brand,
    required this.dosage,
    required this.usageType,
    required this.packageType,
    required this.packageNote,
    required this.preservativeFree,
    required this.singleUse,
    required this.category,
    required this.action,
    required this.eyes,
    required this.frequencyText,
    required this.timesPerDay,
    required this.reminderTimes,
    required this.intervalMinutesBetweenDrugs,
    required this.durationDays,
    required this.taperRule,
    required this.startDate,
    required this.endDate,
    required this.treatmentPhase,
    this.canExtraDose,
    this.extraDoseTrigger,
    required this.specialInstructions,
    required this.dropOrderPriority,
  });

  factory EyeMedicationConfig.fromJson(Map<String, dynamic> json) {
    return EyeMedicationConfig(
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      usageType: json['usage_type'] as String? ?? '',
      packageType: json['package_type'] as String? ?? '',
      packageNote: json['package_note'] as String? ?? '',
      preservativeFree: json['preservative_free'] as bool? ?? false,
      singleUse: json['single_use'] as bool? ?? false,
      category: json['category'] as String? ?? '',
      action: json['action'] as String? ?? '',
      eyes: json['eyes'] as String? ?? 'both',
      frequencyText: json['frequency_text'] as String? ?? '',
      timesPerDay: json['times_per_day'] as int? ?? 0,
      reminderTimes: (json['reminder_times'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      intervalMinutesBetweenDrugs:
          json['interval_minutes_between_drugs'] as int? ?? 5,
      durationDays: json['duration_days'] as int? ?? 0,
      taperRule: json['taper_rule'] as Map<String, dynamic>?,
      startDate: json['start_date'] as String? ?? '',
      endDate: json['end_date'] as String? ?? '',
      treatmentPhase: json['treatment_phase'] as String? ?? 'postoperative',
      canExtraDose: json['can_extra_dose'] as bool?,
      extraDoseTrigger: json['extra_dose_trigger'] as String?,
      specialInstructions: (json['special_instructions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      dropOrderPriority: json['drop_order_priority'] as int? ?? 0,
    );
  }

  /// 转换为可直接传给 MedicationService.create() 的 Medication.toJson() 数据
  Map<String, dynamic> toMedicationJson(int userId) {
    final usageTypeCode = usageType == 'eyeDrops' ? 4 : 1;
    final phaseCode = treatmentPhase == 'postoperative' ? 2 : 2;
    return {
      'user_id': userId,
      'name': name,
      'brand': brand,
      'dosage': dosage,
      'usage_type': usageTypeCode,
      'frequency': frequencyText,
      'reminder_times': reminderTimes,
      'treatment_phase': phaseCode,
      'start_date': startDate,
      'end_date': endDate,
      'eyes': eyes,
      'single_use': singleUse,
      'preservative_free': preservativeFree,
      'package_type': packageType,
      'package_note': packageNote,
      'category': category,
      'action': action,
      'interval_minutes_between_drugs': intervalMinutesBetweenDrugs,
      'drop_order_priority': dropOrderPriority,
      'can_extra_dose': canExtraDose ?? false,
      'extra_dose_trigger': extraDoseTrigger ?? '',
      'special_instructions': specialInstructions,
      'taper_rule': taperRule,
    };
  }

  /// 今日实际使用的次数 / 时间（考虑阶梯减量）
  List<String> todayReminderTimes(DateTime surgeryDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final dayAfter = today.difference(surgeryDate).inDays + 1;
    final rule = taperRule;
    if (rule != null && rule['enabled'] == true) {
      final steps = rule['steps'] as List<dynamic>?;
      if (steps != null) {
        for (final s in steps) {
          final ds = s['day_start'] as int? ?? 0;
          final de = s['day_end'] as int? ?? 999;
          if (dayAfter >= ds && dayAfter <= de) {
            return (s['times'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [];
          }
        }
      }
    }
    return reminderTimes;
  }
}

class EyeMedicationGeneralRules {
  final int intervalMinutesBetweenDrugs;
  final bool washHandsBefore;
  final bool bottleNoTouchEye;
  final bool closeEyes1minAfter;
  final bool singleUseVialDiscardAfterUse;
  final List<String> dropOrder; // 按优先级顺序排列的 medication key

  EyeMedicationGeneralRules({
    required this.intervalMinutesBetweenDrugs,
    required this.washHandsBefore,
    required this.bottleNoTouchEye,
    required this.closeEyes1minAfter,
    required this.singleUseVialDiscardAfterUse,
    required this.dropOrder,
  });

  factory EyeMedicationGeneralRules.fromJson(Map<String, dynamic> json) {
    return EyeMedicationGeneralRules(
      intervalMinutesBetweenDrugs:
          json['interval_minutes_between_drugs'] as int? ?? 5,
      washHandsBefore: json['wash_hands_before'] as bool? ?? true,
      bottleNoTouchEye: json['bottle_no_touch_eye'] as bool? ?? true,
      closeEyes1minAfter: json['close_eyes_1min_after'] as bool? ?? true,
      singleUseVialDiscardAfterUse:
          json['single_use_vial_discard_after_use'] as bool? ?? true,
      dropOrder: (json['drop_order'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class RecheckScheduleItem {
  final String node;
  final String scheduledDate;
  final int remindBeforeDays;
  final String reminderDate;
  final int daysAfterSurgery;
  final String notes;
  final bool completed;
  final String priority;

  RecheckScheduleItem({
    required this.node,
    required this.scheduledDate,
    required this.remindBeforeDays,
    required this.reminderDate,
    required this.daysAfterSurgery,
    required this.notes,
    required this.completed,
    required this.priority,
  });

  factory RecheckScheduleItem.fromJson(Map<String, dynamic> json) {
    return RecheckScheduleItem(
      node: json['node'] as String? ?? '',
      scheduledDate: json['scheduled_date'] as String? ?? '',
      remindBeforeDays: json['remind_before_days'] as int? ?? 2,
      reminderDate: json['reminder_date'] as String? ?? '',
      daysAfterSurgery: json['days_after_surgery'] as int? ?? 0,
      notes: json['notes'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
      priority: json['priority'] as String? ?? 'medium',
    );
  }

  /// 距离今天剩余天数；负数=已过期
  int get daysUntil {
    final s = DateTime.tryParse(scheduledDate);
    if (s == null) return 0;
    final now = DateTime.now();
    return DateTime(s.year, s.month, s.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }
}

class EyeSymptomTemplate {
  final List<NormalSymptom> normalSymptomsDay1;
  final List<EmergencyWarning> emergencyWarnings;

  EyeSymptomTemplate({
    required this.normalSymptomsDay1,
    required this.emergencyWarnings,
  });

  factory EyeSymptomTemplate.fromJson(Map<String, dynamic> json) {
    return EyeSymptomTemplate(
      normalSymptomsDay1: (json['normal_symptoms_day1'] as List<dynamic>?)
              ?.map((e) => NormalSymptom.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      emergencyWarnings: (json['emergency_warnings'] as List<dynamic>?)
              ?.map((e) => EmergencyWarning.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class NormalSymptom {
  final String name;
  final String bodyPart;
  final String bodyPartDetail;
  final String severity;
  final String analysis;
  final String handling;
  final int expectedDurationDays;
  final bool isNormal;

  NormalSymptom({
    required this.name,
    required this.bodyPart,
    required this.bodyPartDetail,
    required this.severity,
    required this.analysis,
    required this.handling,
    required this.expectedDurationDays,
    required this.isNormal,
  });

  factory NormalSymptom.fromJson(Map<String, dynamic> json) {
    return NormalSymptom(
      name: json['name'] as String? ?? '',
      bodyPart: json['body_part'] as String? ?? '',
      bodyPartDetail: json['body_part_detail'] as String? ?? '',
      severity: json['severity'] as String? ?? 'mild',
      analysis: json['analysis'] as String? ?? '',
      handling: json['handling'] as String? ?? '',
      expectedDurationDays: json['expected_duration_days'] as int? ?? 0,
      isNormal: json['is_normal'] as bool? ?? true,
    );
  }
}

class EmergencyWarning {
  final String symptom;
  final String level; // critical / high / medium
  final String message;
  final String action;
  final bool triggerAutoCall;

  EmergencyWarning({
    required this.symptom,
    required this.level,
    required this.message,
    required this.action,
    required this.triggerAutoCall,
  });

  factory EmergencyWarning.fromJson(Map<String, dynamic> json) {
    return EmergencyWarning(
      symptom: json['symptom'] as String? ?? '',
      level: json['level'] as String? ?? 'high',
      message: json['message'] as String? ?? '',
      action: json['action'] as String? ?? '',
      triggerAutoCall: json['trigger_auto_call'] as bool? ?? false,
    );
  }
}

class EyeDailyLife {
  final List<ForbiddenItem> absoluteForbidden;
  final List<RecommendedItem> recommended;
  final List<String> specialNotes;

  EyeDailyLife({
    required this.absoluteForbidden,
    required this.recommended,
    required this.specialNotes,
  });

  factory EyeDailyLife.fromJson(Map<String, dynamic> json) {
    return EyeDailyLife(
      absoluteForbidden: (json['absolute_forbidden'] as List<dynamic>?)
              ?.map((e) => ForbiddenItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recommended: (json['recommended'] as List<dynamic>?)
              ?.map((e) => RecommendedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      specialNotes: (json['special_notes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class ForbiddenItem {
  final String item;
  final String reason;
  final String category;

  ForbiddenItem({
    required this.item,
    required this.reason,
    required this.category,
  });

  factory ForbiddenItem.fromJson(Map<String, dynamic> json) {
    return ForbiddenItem(
      item: json['item'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }
}

class RecommendedItem {
  final String item;
  final String detail;
  final String category;

  RecommendedItem({
    required this.item,
    required this.detail,
    required this.category,
  });

  factory RecommendedItem.fromJson(Map<String, dynamic> json) {
    return RecommendedItem(
      item: json['item'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }
}

class RecoveryPhaseItem {
  final String phaseName;
  final int dayStart;
  final int dayEnd;
  final String dateStart;
  final String dateEnd;
  final String keyFocus;
  final String milestone;

  RecoveryPhaseItem({
    required this.phaseName,
    required this.dayStart,
    required this.dayEnd,
    required this.dateStart,
    required this.dateEnd,
    required this.keyFocus,
    required this.milestone,
  });

  factory RecoveryPhaseItem.fromJson(Map<String, dynamic> json) {
    return RecoveryPhaseItem(
      phaseName: json['phase_name'] as String? ?? '',
      dayStart: json['day_start'] as int? ?? 0,
      dayEnd: json['day_end'] as int? ?? 999,
      dateStart: json['date_start'] as String? ?? '',
      dateEnd: json['date_end'] as String? ?? '',
      keyFocus: json['key_focus'] as String? ?? '',
      milestone: json['milestone'] as String? ?? '',
    );
  }
}
