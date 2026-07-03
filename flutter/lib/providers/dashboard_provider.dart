import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/medication.dart';
import '../models/task.dart';
import '../services/dashboard_service.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _service = DashboardService();

  DashboardResponse? _data;
  bool _isLoading = false;
  String? _error;

  DashboardResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  User? get user => _data?.user;
  List<Medication> get todayMedications => _data?.todayMedications?.list ?? [];
  int get medicationCompletedCount => _data?.todayMedications?.completedCount ?? 0;
  int get medicationTotalCount => _data?.todayMedications?.totalCount ?? 0;
  List<Task> get tasks => _data?.tasks?.list ?? [];
  int get taskCompletedCount => _data?.tasks?.completedCount ?? 0;
  int get taskTotalCount => _data?.tasks?.totalCount ?? 0;
  ProgressResponse? get progress => _data?.progress;
  MedicalRecordInfo? get latestMedicalRecord => _data?.latestMedicalRecord;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _service.getDashboard();
    } catch (e) {
      _error = e.toString();
      debugPrint('DashboardProvider.loadDashboard error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadDashboard();
  }
}