import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/progress.dart';

/// 进度服务
class ProgressService {
  final ApiService _api = ApiService();

  /// 获取康复进度
  Future<RehabilitationProgress?> get() async {
    try {
      final res = await _api.get(ApiConstants.progress);
      if (res.data['code'] == 0) {
        return RehabilitationProgress.fromJson(res.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新康复进度
  Future<bool> update(RehabilitationProgress progress) async {
    try {
      final res = await _api.put(
        ApiConstants.progress,
        data: progress.toJson(),
      );
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
