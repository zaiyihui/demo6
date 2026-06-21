import 'package:flutter/foundation.dart';
import '../models/medication.dart';
import '../services/medication_service.dart';

/// 用药状态管理
class MedicationProvider with ChangeNotifier {
  final MedicationService _service = MedicationService();

  List<Medication> _medications = [];
  List<Medication> _todayMedications = [];
  int _completedCount = 0;
  int _totalCount = 0;
  bool _isLoading = false;

  List<Medication> get medications => _medications;
  List<Medication> get todayMedications => _todayMedications;
  int get completedCount => _completedCount;
  int get totalCount => _totalCount;
  bool get isLoading => _isLoading;

  /// 获取药品列表
  Future<void> loadMedications() async {
    _isLoading = true;
    notifyListeners();

    try {
      _medications = await _service.getList();
    } catch (e) {
      // 错误处理
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 获取今日用药
  Future<void> loadTodayMedications() async {
    try {
      final result = await _service.getToday();
      _todayMedications = result.medications;
      _completedCount = result.completedCount;
      _totalCount = result.totalCount;
      notifyListeners();
    } catch (e) {
      // 错误处理
    }
  }

  /// 添加药品
  Future<int?> addMedication(Medication medication) async {
    final id = await _service.create(medication);
    if (id != null) {
      await loadMedications();
      await loadTodayMedications();
    }
    return id;
  }

  /// 更新药品
  Future<bool> updateMedication(int id, Map<String, dynamic> data) async {
    final success = await _service.update(id, data);
    if (success) {
      await loadMedications();
      await loadTodayMedications();
    }
    return success;
  }

  /// 删除药品
  Future<bool> deleteMedication(int id) async {
    final success = await _service.delete(id);
    if (success) {
      await loadMedications();
      await loadTodayMedications();
    }
    return success;
  }

  /// 标记已服用
  Future<bool> takeMedication(int id) async {
    final success = await _service.take(id);
    if (success) {
      await loadTodayMedications();
    }
    return success;
  }
}
