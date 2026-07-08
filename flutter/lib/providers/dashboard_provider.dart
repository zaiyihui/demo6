import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/medication.dart';
import '../models/task.dart';
import '../services/dashboard_service.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _service = DashboardService();

  DashboardResponse? _data;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _error;
  DateTime? _lastRefreshTime;

  DashboardResponse? get data => _data;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get error => _error;
  DateTime? get lastRefreshTime => _lastRefreshTime;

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
      _lastRefreshTime = DateTime.now();
    } catch (e) {
      _error = e.toString();
      debugPrint('DashboardProvider.loadDashboard error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      await _service.getDashboard().then((newData) {
        _data = newData;
        _lastRefreshTime = DateTime.now();
        _error = null;
      });
    } catch (e) {
      _error = e.toString();
      debugPrint('DashboardProvider.refresh error: $e');
    }

    _isRefreshing = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}