import 'package:flutter/foundation.dart';
import '../models/surgery.dart';
import '../services/surgery_service.dart';

/// 手术记录状态管理
class SurgeryProvider with ChangeNotifier {
  final SurgeryService _service = SurgeryService();

  List<SurgeryRecord> _records = [];
  bool _isLoading = false;

  List<SurgeryRecord> get records => _records;
  bool get isLoading => _isLoading;

  /// 加载手术记录列表
  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    try {
      _records = await _service.getList();
    } catch (e) {
      // 错误处理
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 创建手术记录
  Future<int?> addRecord(SurgeryRecord record) async {
    final id = await _service.create(record);
    if (id != null) {
      await loadRecords();
    }
    return id;
  }

  /// 更新手术记录
  Future<bool> updateRecord(int id, Map<String, dynamic> data) async {
    final success = await _service.update(id, data);
    if (success) {
      await loadRecords();
    }
    return success;
  }

  /// 删除手术记录
  Future<bool> deleteRecord(int id) async {
    final success = await _service.delete(id);
    if (success) {
      await loadRecords();
    }
    return success;
  }
}
