/// 每日康复资讯模型
class DailyRehabilitationInfo {
  final int id;
  final String title;
  final String content;
  final String category; // recovery, diet, exercise, medication, care
  final String? imageUrl;
  final DateTime publishedAt;

  DailyRehabilitationInfo({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.imageUrl,
    required this.publishedAt,
  });

  factory DailyRehabilitationInfo.fromJson(Map<String, dynamic> json) {
    return DailyRehabilitationInfo(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? 'recovery',
      imageUrl: json['image_url'],
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'image_url': imageUrl,
      'published_at': publishedAt.toIso8601String(),
    };
  }

  /// 分类显示文本
  String get categoryText {
    switch (category) {
      case 'recovery':
        return '康复指导';
      case 'diet':
        return '饮食建议';
      case 'exercise':
        return '运动训练';
      case 'medication':
        return '用药提醒';
      case 'care':
        return '日常护理';
      default:
        return '健康资讯';
    }
  }

  /// 分类图标
  String get categoryEmoji {
    switch (category) {
      case 'recovery':
        return '💪';
      case 'diet':
        return '🍽️';
      case 'exercise':
        return '🏃';
      case 'medication':
        return '💊';
      case 'care':
        return '🩺';
      default:
        return '📋';
    }
  }

  /// 分类颜色
  int get categoryColorValue {
    switch (category) {
      case 'recovery':
        return 0xFF4CAF50;
      case 'diet':
        return 0xFFFF9800;
      case 'exercise':
        return 0xFF2196F3;
      case 'medication':
        return 0xFFE91E63;
      case 'care':
        return 0xFF9C27B0;
      default:
        return 0xFF607D8B;
    }
  }
}

/// 康复提醒模型
class RehabilitationReminder {
  final int id;
  final String title;
  final String message;
  final String type; // medication, exercise, checkup, warning
  final DateTime scheduledAt;
  final bool isCompleted;
  final String? recoveryStage;

  RehabilitationReminder({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.scheduledAt,
    this.isCompleted = false,
    this.recoveryStage,
  });

  factory RehabilitationReminder.fromJson(Map<String, dynamic> json) {
    return RehabilitationReminder(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'warning',
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.parse(json['scheduled_at'])
          : DateTime.now(),
      isCompleted: json['is_completed'] ?? false,
      recoveryStage: json['recovery_stage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'scheduled_at': scheduledAt.toIso8601String(),
      'is_completed': isCompleted,
      'recovery_stage': recoveryStage,
    };
  }

  RehabilitationReminder copyWith({
    int? id,
    String? title,
    String? message,
    String? type,
    DateTime? scheduledAt,
    bool? isCompleted,
    String? recoveryStage,
  }) {
    return RehabilitationReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isCompleted: isCompleted ?? this.isCompleted,
      recoveryStage: recoveryStage ?? this.recoveryStage,
    );
  }

  /// 类型图标
  String get typeEmoji {
    switch (type) {
      case 'medication':
        return '💊';
      case 'exercise':
        return '🏃';
      case 'checkup':
        return '🩺';
      case 'warning':
        return '⚠️';
      default:
        return '📢';
    }
  }

  /// 类型颜色
  int get typeColorValue {
    switch (type) {
      case 'medication':
        return 0xFFE91E63;
      case 'exercise':
        return 0xFF2196F3;
      case 'checkup':
        return 0xFF4CAF50;
      case 'warning':
        return 0xFFFF9800;
      default:
        return 0xFF607D8B;
    }
  }
}

/// 预设康复资讯库
class RehabilitationInfoLibrary {
  static final List<DailyRehabilitationInfo> sampleInfo = [
    DailyRehabilitationInfo(
      id: 1,
      title: '术后第一天：这些事项要注意',
      content: '术后第一天是恢复的关键期。首先要卧床休息，但可以在家人帮助下翻身；其次要注意伤口护理，保持干燥清洁；还要按时服用医生开的药物。',
      category: 'recovery',
      publishedAt: DateTime.now(),
    ),
    DailyRehabilitationInfo(
      id: 2,
      title: '术后饮食指南：吃什么恢复快',
      content: '术后饮食应以清淡、易消化为主。建议多喝粥类、汤类，多吃新鲜蔬菜水果，补充优质蛋白质如鸡蛋、鱼肉等。避免辛辣、油腻、生冷食物。',
      category: 'diet',
      publishedAt: DateTime.now(),
    ),
    DailyRehabilitationInfo(
      id: 3,
      title: '康复训练动作演示',
      content: '适度的康复训练有助于恢复。可以从简单的深呼吸、肢体舒展开始，逐步增加活动量。切记不可操之过急，如有不适立即停止。',
      category: 'exercise',
      publishedAt: DateTime.now(),
    ),
    DailyRehabilitationInfo(
      id: 4,
      title: '术后用药注意事项',
      content: '术后用药需严格遵医嘱。止痛药一般饭后服用，消炎药要按时按量服用，不要随意停药或换药。如有不良反应要及时联系医生。',
      category: 'medication',
      publishedAt: DateTime.now(),
    ),
    DailyRehabilitationInfo(
      id: 5,
      title: '伤口护理小贴士',
      content: '保持伤口清洁干燥是预防感染的关键。定期更换敷料，避免伤口沾水。观察伤口是否有红肿、渗液等异常情况，如有异常及时就医。',
      category: 'care',
      publishedAt: DateTime.now(),
    ),
  ];
}
