import 'package:flutter/material.dart';
import '../models/diet_log.dart';
import '../services/api_service.dart';

/// 饮食日志 Provider
class DietProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<DietLog> _dietLogs = [];
  bool _isLoading = false;
  String? _error;

  List<DietLog> get dietLogs => _dietLogs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// 加载饮食日志
  Future<void> loadDietLogs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/diet-logs');
      _dietLogs = (response.data as List)
          .map((json) => DietLog.fromJson(json))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 添加饮食日志
  Future<void> addDietLog(DietLog dietLog) async {
    try {
      final response = await _apiService.post('/diet-logs', data: dietLog.toJson());
      final newDietLog = DietLog.fromJson(response.data);
      _dietLogs.insert(0, newDietLog);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// 删除饮食日志
  Future<void> deleteDietLog(int id) async {
    try {
      await _apiService.delete('/diet-logs/$id');
      _dietLogs.removeWhere((d) => d.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// 获取今日饮食
  List<DietLog> get todayDietLogs {
    final today = DateTime.now();
    return _dietLogs.where((d) {
      return d.mealTime.year == today.year &&
          d.mealTime.month == today.month &&
          d.mealTime.day == today.day;
    }).toList();
  }

  /// 获取指定餐次的饮食
  DietLog? getDietByMealType(String mealType) {
    try {
      return todayDietLogs.firstWhere((d) => d.mealType == mealType);
    } catch (e) {
      return null;
    }
  }
}
