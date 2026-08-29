import 'package:flutter/material.dart';

enum SymptomSeverity {
  mild,
  moderate,
  severe,
  critical,
}

extension SymptomSeverityExtension on SymptomSeverity {
  String get label {
    switch (this) {
      case SymptomSeverity.mild:
        return '轻微';
      case SymptomSeverity.moderate:
        return '中等';
      case SymptomSeverity.severe:
        return '严重';
      case SymptomSeverity.critical:
        return '危重';
    }
  }

  Color get color {
    switch (this) {
      case SymptomSeverity.mild:
        return const Color(0xFF66BB6A);
      case SymptomSeverity.moderate:
        return const Color(0xFFFFA726);
      case SymptomSeverity.severe:
        return const Color(0xFFE53935);
      case SymptomSeverity.critical:
        return const Color(0xFFB71C1C);
    }
  }
}

enum SymptomFrequency {
  once,
  occasional,
  frequent,
  constant,
}

extension SymptomFrequencyExtension on SymptomFrequency {
  String get label {
    switch (this) {
      case SymptomFrequency.once:
        return '偶尔一次';
      case SymptomFrequency.occasional:
        return '偶尔出现';
      case SymptomFrequency.frequent:
        return '频繁出现';
      case SymptomFrequency.constant:
        return '持续存在';
    }
  }
}

enum SymptomTrigger {
  activity,
  rest,
  eating,
  weather,
  unknown,
}

extension SymptomTriggerExtension on SymptomTrigger {
  String get label {
    switch (this) {
      case SymptomTrigger.activity:
        return '活动后';
      case SymptomTrigger.rest:
        return '休息时';
      case SymptomTrigger.eating:
        return '进食后';
      case SymptomTrigger.weather:
        return '天气变化时';
      case SymptomTrigger.unknown:
        return '不确定';
    }
  }
}

class SymptomRecord {
  final int id;
  final int userId;
  final String symptom;
  final String? description;
  final SymptomSeverity severity;
  final SymptomFrequency frequency;
  final SymptomTrigger trigger;
  final String? bodyPart;
  final String? bodyPartDetail;
  final Duration? duration;
  final DateTime occurredAt;
  final DateTime? endedAt;
  final String? associatedDiseaseId;
  final String? associatedSurgeryId;
  final String? medicationTaken;
  final bool isRelieved;
  final String? reliefMethod;
  final bool hasReportedToDoctor;
  final DateTime createdAt;

  SymptomRecord({
    required this.id,
    required this.userId,
    required this.symptom,
    this.description,
    this.severity = SymptomSeverity.mild,
    this.frequency = SymptomFrequency.once,
    this.trigger = SymptomTrigger.unknown,
    this.bodyPart,
    this.bodyPartDetail,
    this.duration,
    required this.occurredAt,
    this.endedAt,
    this.associatedDiseaseId,
    this.associatedSurgeryId,
    this.medicationTaken,
    this.isRelieved = false,
    this.reliefMethod,
    this.hasReportedToDoctor = false,
    required this.createdAt,
  });

  factory SymptomRecord.fromJson(Map<String, dynamic> json) {
    return SymptomRecord(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      symptom: json['symptom'] ?? '',
      description: json['description'],
      severity: _parseSeverity(json['severity']),
      frequency: _parseFrequency(json['frequency']),
      trigger: _parseTrigger(json['trigger']),
      bodyPart: json['body_part'],
      bodyPartDetail: json['body_part_detail'],
      duration: json['duration'] != null
          ? Duration(minutes: json['duration'] as int)
          : null,
      occurredAt: json['occurred_at'] != null
          ? DateTime.parse(json['occurred_at'])
          : DateTime.now(),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'])
          : null,
      associatedDiseaseId: json['associated_disease_id'],
      associatedSurgeryId: json['associated_surgery_id'],
      medicationTaken: json['medication_taken'],
      isRelieved: json['is_relieved'] ?? false,
      reliefMethod: json['relief_method'],
      hasReportedToDoctor: json['has_reported_to_doctor'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  static SymptomSeverity _parseSeverity(dynamic value) {
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'moderate':
          return SymptomSeverity.moderate;
        case 'severe':
          return SymptomSeverity.severe;
        case 'critical':
          return SymptomSeverity.critical;
        default:
          return SymptomSeverity.mild;
      }
    }
    if (value is int) {
      return SymptomSeverity.values[value.clamp(0, 3)];
    }
    return SymptomSeverity.mild;
  }

  static SymptomFrequency _parseFrequency(dynamic value) {
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'occasional':
          return SymptomFrequency.occasional;
        case 'frequent':
          return SymptomFrequency.frequent;
        case 'constant':
          return SymptomFrequency.constant;
        default:
          return SymptomFrequency.once;
      }
    }
    if (value is int) {
      return SymptomFrequency.values[value.clamp(0, 3)];
    }
    return SymptomFrequency.once;
  }

  static SymptomTrigger _parseTrigger(dynamic value) {
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'activity':
          return SymptomTrigger.activity;
        case 'rest':
          return SymptomTrigger.rest;
        case 'eating':
          return SymptomTrigger.eating;
        case 'weather':
          return SymptomTrigger.weather;
        default:
          return SymptomTrigger.unknown;
      }
    }
    if (value is int) {
      return SymptomTrigger.values[value.clamp(0, 4)];
    }
    return SymptomTrigger.unknown;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'symptom': symptom,
      'description': description,
      'severity': severity.index,
      'frequency': frequency.index,
      'trigger': trigger.index,
      'body_part': bodyPart,
      'body_part_detail': bodyPartDetail,
      'duration': duration?.inMinutes,
      'occurred_at': occurredAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'associated_disease_id': associatedDiseaseId,
      'associated_surgery_id': associatedSurgeryId,
      'medication_taken': medicationTaken,
      'is_relieved': isRelieved,
      'relief_method': reliefMethod,
      'has_reported_to_doctor': hasReportedToDoctor,
      'created_at': createdAt.toIso8601String(),
    };
  }

  SymptomRecord copyWith({
    int? id,
    int? userId,
    String? symptom,
    String? description,
    SymptomSeverity? severity,
    SymptomFrequency? frequency,
    SymptomTrigger? trigger,
    String? bodyPart,
    String? bodyPartDetail,
    Duration? duration,
    DateTime? occurredAt,
    DateTime? endedAt,
    String? associatedDiseaseId,
    String? associatedSurgeryId,
    String? medicationTaken,
    bool? isRelieved,
    String? reliefMethod,
    bool? hasReportedToDoctor,
    DateTime? createdAt,
  }) {
    return SymptomRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      symptom: symptom ?? this.symptom,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      frequency: frequency ?? this.frequency,
      trigger: trigger ?? this.trigger,
      bodyPart: bodyPart ?? this.bodyPart,
      bodyPartDetail: bodyPartDetail ?? this.bodyPartDetail,
      duration: duration ?? this.duration,
      occurredAt: occurredAt ?? this.occurredAt,
      endedAt: endedAt ?? this.endedAt,
      associatedDiseaseId: associatedDiseaseId ?? this.associatedDiseaseId,
      associatedSurgeryId: associatedSurgeryId ?? this.associatedSurgeryId,
      medicationTaken: medicationTaken ?? this.medicationTaken,
      isRelieved: isRelieved ?? this.isRelieved,
      reliefMethod: reliefMethod ?? this.reliefMethod,
      hasReportedToDoctor: hasReportedToDoctor ?? this.hasReportedToDoctor,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get severityText => severity.label;

  Color get severityColor => severity.color;

  String get frequencyText => frequency.label;

  String get triggerText => trigger.label;

  String get durationText {
    if (duration == null) return '未知';
    if (duration!.inMinutes < 60) {
      return '${duration!.inMinutes}分钟';
    } else if (duration!.inHours < 24) {
      return '${duration!.inHours}小时${duration!.inMinutes % 60}分钟';
    } else {
      return '${duration!.inDays}天${duration!.inHours % 24}小时';
    }
  }
}

/// 常用症状列表
class CommonSymptoms {
  static const List<String> symptoms = [
    // ---------- 眼部（SMILE 术后专用） ----------
    '眼球红血丝',
    '结膜下血雾',
    '眼角粘性分泌物',
    '视力雾感波动',
    '视力模糊',
    '视力突然下降',
    '干涩异物感',
    '眼痒',
    '畏光',
    '眼痛',
    '剧烈眼痛',
    '眼球红紫伴头痛',
    '黄绿色脓性分泌物',
    '流泪增多',
    // ---------- 通用 ----------
    '疼痛',
    '发热',
    '头痛',
    '头晕',
    '恶心',
    '呕吐',
    '腹泻',
    '便秘',
    '食欲不振',
    '乏力',
    '失眠',
    '焦虑',
    '伤口红肿',
    '伤口渗液',
    '伤口疼痛',
    '四肢麻木',
    '关节僵硬',
    '肌肉酸痛',
    '呼吸困难',
    '胸闷',
    '心悸',
    '咳嗽',
    '咽痛',
    '耳鸣',
  ];

  static const Map<String, String> bodyParts = {
    'head': '头部',
    'neck': '颈部',
    'chest': '胸部',
    'abdomen': '腹部',
    'back': '背部',
    'arm_left': '左上肢',
    'arm_right': '右上肢',
    'leg_left': '左下肢',
    'leg_right': '右下肢',
    'whole_body': '全身',
    // ---------- 眼部细分 ----------
    'eye_both': '双眼',
    'eye_left': '左眼',
    'eye_right': '右眼',
    'eye_conjunctiva': '眼结膜（白眼球）',
    'eye_cornea': '眼角膜（黑眼球）',
    'eye_corner': '眼角',
  };
}
