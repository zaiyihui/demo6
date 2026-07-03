/// 任务状态
enum TaskStatus {
  pending,   // 待完成
  completed, // 已完成
}

/// 任务模型
class Task {
  final int id;
  final int userId;
  final String title;
  final String description;
  final DateTime deadline;
  final TaskStatus status;
  final DateTime? completedAt;
  final bool isOverdue;
  final int medicationId;

  Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.deadline,
    required this.status,
    this.completedAt,
    required this.isOverdue,
    this.medicationId = 0,
  });

  /// 截止时间格式化字符串
  String get dueTime {
    final now = DateTime.now();
    final diff = deadline.difference(now);

    if (diff.isNegative) {
      return '已超时';
    } else if (diff.inDays == 0) {
      return '今天 ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return '明天 ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天后';
    } else {
      return '${deadline.month}/${deadline.day}';
    }
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      deadline: DateTime.parse(json['deadline']),
      status: json['status'] == 1 ? TaskStatus.completed : TaskStatus.pending,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      isOverdue: json['is_overdue'] ?? false,
      medicationId: json['medication_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'status': status == TaskStatus.completed ? 1 : 0,
      'medication_id': medicationId,
    };
  }

  Task copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    DateTime? deadline,
    TaskStatus? status,
    DateTime? completedAt,
    bool? isOverdue,
    int? medicationId,
  }) {
    return Task(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      isOverdue: isOverdue ?? this.isOverdue,
      medicationId: medicationId ?? this.medicationId,
    );
  }
}
