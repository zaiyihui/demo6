import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/recovery.dart';

/// 康复进度服务
class RecoveryService {
  final ApiService _api = ApiService();

  /// 获取康复进度列表
  Future<List<RecoveryProgress>> getList(int surgeryId) async {
    try {
      final res = await _api.get('${ApiConstants.recoveryList}?surgery_id=$surgeryId');
      if (res.data['code'] == 0) {
        return List.from(res.data['data']).map((e) => RecoveryProgress.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 获取用户所有康复进度
  Future<List<RecoveryProgress>> getUserProgress() async {
    try {
      final res = await _api.get(ApiConstants.recoveryList);
      if (res.data['code'] == 0) {
        return List.from(res.data['data']).map((e) => RecoveryProgress.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 创建康复进度记录
  Future<int?> create(RecoveryProgress progress) async {
    try {
      final res = await _api.post(ApiConstants.recoveryList, data: progress.toJson());
      if (res.data['code'] == 0) {
        return res.data['data']?['id'] ?? null;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新康复进度记录
  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final res = await _api.put('${ApiConstants.recoveryList}/$id', data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 删除康复进度记录
  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete('${ApiConstants.recoveryList}/$id');
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
