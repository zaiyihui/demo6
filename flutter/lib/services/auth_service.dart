import 'dart:developer' as developer;
import 'api_service.dart';
import 'ai_service.dart';
import '../config/api_constants.dart';
import '../models/user.dart';

/// 认证服务
class AuthService {
  final ApiService _api = ApiService();

  /// 发送验证码
  Future<bool> sendSms(String phone) async {
    try {
      final res = await _api.post(ApiConstants.sendSms, data: {'phone': phone});
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 手机号登录
  Future<LoginResult> login(String phone, String code) async {
    try {
      final res = await _api.post(
        ApiConstants.login,
        data: {'phone': phone, 'code': code},
      );
      if (res.data['code'] == 0) {
        final token = res.data['data']['token'];
        final refreshToken = res.data['data']['refresh_token'];
        await _api.setTokens(token, refreshToken);
        final user = User.fromJson(res.data['data']['user']);
        return LoginResult.success(user);
      }
      return LoginResult.fail(res.data['message'] ?? '登录失败');
    } catch (e) {
      return LoginResult.fail('网络错误');
    }
  }

  /// 账号密码登录
  Future<LoginResult> passwordLogin(String username, String password) async {
    try {
      final res = await _api.post(
        ApiConstants.passwordLogin,
        data: {'username': username, 'password': password},
      );
      if (res.data['code'] == 0) {
        final token = res.data['data']['token'];
        final refreshToken = res.data['data']['refresh_token'];
        await _api.setTokens(token, refreshToken);
        final user = User.fromJson(res.data['data']['user']);
        return LoginResult.success(user);
      }
      return LoginResult.fail(res.data['message'] ?? '登录失败');
    } catch (e) {
      return LoginResult.fail('网络错误');
    }
  }

  /// 注册账号
  Future<LoginResult> register(String username, String password) async {
    try {
      final res = await _api.post(
        ApiConstants.register,
        data: {'username': username, 'password': password},
      );
      if (res.data['code'] == 0) {
        final token = res.data['data']['token'];
        final refreshToken = res.data['data']['refresh_token'];
        await _api.setTokens(token, refreshToken);
        final user = User.fromJson(res.data['data']['user']);
        return LoginResult.success(user);
      }
      return LoginResult.fail(res.data['message'] ?? '注册失败');
    } catch (e) {
      return LoginResult.fail('网络错误');
    }
  }

  /// 退出登录
  Future<bool> logout() async {
    try {
      await _api.post(ApiConstants.logout);
    } catch (e) {
      developer.log('Logout error: $e');
    } finally {
      await _api.clearToken();
      await AIService.clearConfig();
    }
    return true;
  }

  /// 检查是否已登录
  Future<bool> isLoggedIn() => _api.isLoggedIn();

  /// 获取Token
  Future<String?> getToken() => _api.getToken();
}

/// 登录结果
class LoginResult {
  final bool success;
  final User? user;
  final String? message;

  LoginResult._({required this.success, this.user, this.message});

  factory LoginResult.success(User user) {
    return LoginResult._(success: true, user: user);
  }

  factory LoginResult.fail(String message) {
    return LoginResult._(success: false, message: message);
  }
}
