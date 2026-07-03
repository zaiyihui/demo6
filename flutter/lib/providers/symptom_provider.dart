import 'package:flutter/material.dart';
import '../models/symptom.dart';
import '../services/api_service.dart';

/// 症状记录 Provider
class SymptomProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<SymptomRecord> _symptoms = [];
  bool _isLoading = false;
  String? _error;

  List<SymptomRecord> get symptoms => _symptoms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// 加载症状记录
  Future<void> loadSymptoms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/symptoms');
      if (response.data['code'] == 0) {
        _symptoms = (response.data['data'] as List)
            .map((json) => SymptomRecord.fromJson(json))
            .toList();
      } else {
        _symptoms = [];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 添加症状记录
  Future<void> addSymptom(SymptomRecord symptom) async {
    try {
      final response = await _apiService.post('/symptoms', data: symptom.toJson());
      if (response.data['code'] == 0) {
        final newSymptom = SymptomRecord.fromJson(response.data['data']);
        _symptoms.insert(0, newSymptom);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// 删除症状记录
  Future<void> deleteSymptom(int id) async {
    try {
      await _apiService.delete('/symptoms/$id');
      _symptoms.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// 获取今日症状
  List<SymptomRecord> get todaySymptoms {
    final today = DateTime.now();
    return _symptoms.where((s) {
      return s.occurredAt.year == today.year &&
          s.occurredAt.month == today.month &&
          s.occurredAt.day == today.day;
    }).toList();
  }
}