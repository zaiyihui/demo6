import 'package:flutter/material.dart';

/// 康复评估等级
enum RecoveryLevel {
  excellent, // 优秀
  good,      // 良好
  normal,    // 一般
  poor,      // 较差
}

/// 康复进度记录模型
class RecoveryProgress {
  final int id;
  final int userId;
  final int surgeryId;
  final DateTime recordDate;
  final RecoveryLevel level;
  final String symptoms;
  final String activity;
  final String painLevel;
  final String notes;
  final DateTime createdAt;

  // 后端 /progress 接口返回的字段
  final int? totalDays;
  final int? completedDays;
  final double? percentage;
  final String? currentPhase;

  RecoveryProgress({
    required this.id,
    required this.userId,
    required this.surgeryId,
    required this.recordDate,
    required this.level,
    required this.symptoms,
    required this.activity,
    required this.painLevel,
    required this.notes,
    required this.createdAt,
    this.totalDays,
    this.completedDays,
    this.percentage,
    this.currentPhase,
  });

  factory RecoveryProgress.fromJson(Map<String, dynamic> json) {
    return RecoveryProgress(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      surgeryId: json['surgery_id'] ?? 0,
      recordDate: DateTime.tryParse(json['record_date'] ?? '') ?? DateTime.now(),
      level: _parseRecoveryLevel(json['level'] ?? 2),
      symptoms: json['symptoms'] ?? '',
      activity: json['activity'] ?? '',
      painLevel: json['pain_level'] ?? '',
      notes: json['notes'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  /// 从后端 ProgressResponse 创建 RecoveryProgress
  factory RecoveryProgress.fromProgressResponse(Map<String, dynamic> json) {
    return RecoveryProgress(
      id: 0,
      userId: json['user_id'] ?? 0,
      surgeryId: 0,
      recordDate: DateTime.now(),
      level: RecoveryLevel.normal,
      symptoms: json['current_phase'] ?? '',
      activity: '',
      painLevel: '',
      notes: '',
      createdAt: DateTime.now(),
      totalDays: json['total_days'] ?? 0,
      completedDays: json['completed_days'] ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
      currentPhase: json['current_phase'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'surgery_id': surgeryId,
      'record_date': recordDate.toIso8601String(),
      'level': level.index,
      'symptoms': symptoms,
      'activity': activity,
      'pain_level': painLevel,
      'notes': notes,
    };
  }

  static RecoveryLevel _parseRecoveryLevel(int index) {
    switch (index) {
      case 0:
        return RecoveryLevel.excellent;
      case 1:
        return RecoveryLevel.good;
      case 2:
        return RecoveryLevel.normal;
      case 3:
        return RecoveryLevel.poor;
      default:
        return RecoveryLevel.normal;
    }
  }

  String get levelName {
    switch (level) {
      case RecoveryLevel.excellent:
        return '优秀';
      case RecoveryLevel.good:
        return '良好';
      case RecoveryLevel.normal:
        return '一般';
      case RecoveryLevel.poor:
        return '较差';
    }
  }

  Color get levelColor {
    switch (level) {
      case RecoveryLevel.excellent:
        return Colors.green;
      case RecoveryLevel.good:
        return Colors.lightGreen;
      case RecoveryLevel.normal:
        return Colors.yellow;
      case RecoveryLevel.poor:
        return Colors.red;
    }
  }
}

/// 康复计划节点
class RecoveryMilestone {
  final String title;
  final String description;
  final int daysAfterSurgery;
  final bool completed;

  RecoveryMilestone({
    required this.title,
    required this.description,
    required this.daysAfterSurgery,
    this.completed = false,
  });
}
