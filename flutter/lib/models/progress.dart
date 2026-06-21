/// 康复进度模型
class RehabilitationProgress {
  final int userId;
  final int totalDays;
  final int completedDays;
  final double percentage;
  final String currentPhase;

  RehabilitationProgress({
    required this.userId,
    required this.totalDays,
    required this.completedDays,
    required this.percentage,
    required this.currentPhase,
  });

  factory RehabilitationProgress.fromJson(Map<String, dynamic> json) {
    return RehabilitationProgress(
      userId: json['user_id'] ?? 0,
      totalDays: json['total_days'] ?? 0,
      completedDays: json['completed_days'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
      currentPhase: json['current_phase'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_days': totalDays,
      'completed_days': completedDays,
      'current_phase': currentPhase,
    };
  }
}
