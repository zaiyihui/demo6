import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/user.dart';

/// 用户服务
class UserService {
  final ApiService _api = ApiService();

  /// 获取用户资料
  Future<User?> getProfile() async {
    try {
      final res = await _api.get(ApiConstants.profile);
      if (res.data['code'] == 0) {
        return User.fromJson(res.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新用户资料
  Future<bool> updateProfile({String? nickname, String? avatarUrl}) async {
    try {
      final data = <String, dynamic>{};
      if (nickname != null) data['nickname'] = nickname;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;

      final res = await _api.put(ApiConstants.updateProfile, data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 切换模式
  Future<bool> switchMode(UserMode mode) async {
    try {
      final res = await _api.put(
        ApiConstants.switchMode,
        data: {'mode': mode == UserMode.elder ? 1 : 0},
      );
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
