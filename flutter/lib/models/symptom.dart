/// 症状记录模型
class SymptomRecord {
  final int id;
  final int userId;
  final String symptom;
  final String? description;
  final String severity; // mild, moderate, severe
  final String? bodyPart;
  final DateTime occurredAt;
  final DateTime createdAt;

  SymptomRecord({
    required this.id,
    required this.userId,
    required this.symptom,
    this.description,
    required this.severity,
    this.bodyPart,
    required this.occurredAt,
    required this.createdAt,
  });

  factory SymptomRecord.fromJson(Map<String, dynamic> json) {
    return SymptomRecord(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      symptom: json['symptom'] ?? '',
      description: json['description'],
      severity: json['severity'] ?? 'mild',
      bodyPart: json['body_part'],
      occurredAt: json['occurred_at'] != null
          ? DateTime.parse(json['occurred_at'])
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'symptom': symptom,
      'description': description,
      'severity': severity,
      'body_part': bodyPart,
      'occurred_at': occurredAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  SymptomRecord copyWith({
    int? id,
    int? userId,
    String? symptom,
    String? description,
    String? severity,
    String? bodyPart,
    DateTime? occurredAt,
    DateTime? createdAt,
  }) {
    return SymptomRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      symptom: symptom ?? this.symptom,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      bodyPart: bodyPart ?? this.bodyPart,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 严重程度显示文本
  String get severityText {
    switch (severity) {
      case 'severe':
        return '严重';
      case 'moderate':
        return '中等';
      default:
        return '轻微';
    }
  }

  /// 严重程度颜色
  int get severityColorValue {
    switch (severity) {
      case 'severe':
        return 0xFFE53935;
      case 'moderate':
        return 0xFFFFA726;
      default:
        return 0xFF66BB6A;
    }
  }
}

/// 常用症状列表
class CommonSymptoms {
  static const List<String> symptoms = [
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
    '视力模糊',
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
  };
}
