import '../models/user.dart';
import '../models/medication.dart';
import '../models/task.dart';
import '../models/medical_record.dart';
import 'api_service.dart';

class DashboardResponse {
  final User? user;
  final TodayMedicationInfo? todayMedications;
  final TaskInfo? tasks;
  final ProgressResponse? progress;
  final MedicalRecordInfo? latestMedicalRecord;

  DashboardResponse({
    this.user,
    this.todayMedications,
    this.tasks,
    this.progress,
    this.latestMedicalRecord,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      todayMedications: json['today_medications'] != null
          ? TodayMedicationInfo.fromJson(json['today_medications'])
          : null,
      tasks: json['tasks'] != null ? TaskInfo.fromJson(json['tasks']) : null,
      progress: json['progress'] != null
          ? ProgressResponse.fromJson(json['progress'])
          : null,
      latestMedicalRecord: json['latest_medical_record'] != null
          ? MedicalRecordInfo.fromJson(json['latest_medical_record'])
          : null,
    );
  }
}

class TodayMedicationInfo {
  final List<Medication> list;
  final int completedCount;
  final int totalCount;

  TodayMedicationInfo({
    required this.list,
    required this.completedCount,
    required this.totalCount,
  });

  factory TodayMedicationInfo.fromJson(Map<String, dynamic> json) {
    return TodayMedicationInfo(
      list: (json['list'] as List<dynamic>?)
              ?.map((e) => Medication.fromJson(e))
              .toList() ??
          [],
      completedCount: json['completed_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
    );
  }
}

class TaskInfo {
  final List<Task> list;
  final int completedCount;
  final int totalCount;

  TaskInfo({
    required this.list,
    required this.completedCount,
    required this.totalCount,
  });

  factory TaskInfo.fromJson(Map<String, dynamic> json) {
    return TaskInfo(
      list: (json['list'] as List<dynamic>?)
              ?.map((e) => Task.fromJson(e))
              .toList() ??
          [],
      completedCount: json['completed_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
    );
  }
}

class ProgressResponse {
  final int userId;
  final int totalDays;
  final int completedDays;
  final double percentage;
  final String currentPhase;

  ProgressResponse({
    required this.userId,
    required this.totalDays,
    required this.completedDays,
    required this.percentage,
    required this.currentPhase,
  });

  factory ProgressResponse.fromJson(Map<String, dynamic> json) {
    return ProgressResponse(
      userId: json['user_id'] ?? 0,
      totalDays: json['total_days'] ?? 0,
      completedDays: json['completed_days'] ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
      currentPhase: json['current_phase'] ?? '',
    );
  }
}

class MedicalRecordInfo {
  final int id;
  final int recordType;
  final String fileUrl;
  final String originalText;
  final ParsedResultData? parsedResult;
  final int rehabCycle;
  final String status;
  final String createdAt;

  MedicalRecordInfo({
    required this.id,
    required this.recordType,
    required this.fileUrl,
    required this.originalText,
    this.parsedResult,
    required this.rehabCycle,
    required this.status,
    required this.createdAt,
  });

  factory MedicalRecordInfo.fromJson(Map<String, dynamic> json) {
    return MedicalRecordInfo(
      id: json['id'] ?? 0,
      recordType: json['record_type'] ?? 0,
      fileUrl: json['file_url'] ?? '',
      originalText: json['original_text'] ?? '',
      parsedResult: json['parsed_result'] != null
          ? ParsedResultData.fromJson(json['parsed_result'])
          : null,
      rehabCycle: json['rehab_cycle'] ?? 0,
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class DashboardService {
  final ApiService _apiService = ApiService();

  Future<DashboardResponse> getDashboard() async {
    final response = await _apiService.get('/api/v1/dashboard');
    final data = response.data;
    if (data['code'] == 0) {
      return DashboardResponse.fromJson(data['data']);
    } else {
      throw Exception(data['message'] ?? '获取仪表盘数据失败');
    }
  }
}