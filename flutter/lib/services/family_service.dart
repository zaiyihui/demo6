import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/family.dart';

/// 亲友服务
class FamilyService {
  final ApiService _api = ApiService();

  /// 获取亲友列表
  Future<List<FamilyBinding>> getList() async {
    try {
      final res = await _api.get(ApiConstants.family);
      if (res.data['code'] == 0) {
        final list = res.data['data']['list'] as List;
        return list.map((e) => FamilyBinding.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 添加亲友
  Future<bool> add(String phone, String relation) async {
    try {
      final res = await _api.post(
        ApiConstants.family,
        data: {'phone': phone, 'relation': relation},
      );
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 移除亲友
  Future<bool> remove(int id) async {
    try {
      final res = await _api.delete(ApiConstants.familyRemove(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 获取家人的康复进度
  Future<Map<String, dynamic>?> getFamilyProgress(int familyId) async {
    try {
      final res = await _api.get(ApiConstants.familyProgress(familyId));
      if (res.data['code'] == 0) {
        return res.data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
