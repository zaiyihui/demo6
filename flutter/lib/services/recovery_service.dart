import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/recovery.dart';

/// 康复进度服务
/// 适配后端 /progress 接口
class RecoveryService {
  final ApiService _api = ApiService();

  /// 获取用户康复进度（适配后端 /progress 接口）
  Future<RecoveryProgress?> getUserProgress() async {
    try {
      final res = await _api.get(ApiConstants.progress);
      if (res.data['code'] == 0) {
        final data = res.data['data'];
        return RecoveryProgress.fromProgressResponse(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新康复进度（适配后端 /progress 接口）
  Future<bool> updateProgress({
    int? completedDays,
    int? totalDays,
    String? currentPhase,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (completedDays != null) data['completed_days'] = completedDays;
      if (totalDays != null) data['total_days'] = totalDays;
      if (currentPhase != null) data['current_phase'] = currentPhase;

      final res = await _api.put(ApiConstants.progress, data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
