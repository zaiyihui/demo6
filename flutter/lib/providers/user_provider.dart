import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../utils/error_handler.dart';

/// 用户状态管理
class UserProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  UserMode get mode => _user?.mode ?? UserMode.standard;

  /// 初始化 - 检查登录状态
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        _user = await _userService.getProfile();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 发送验证码
  Future<bool> sendSms(String phone) async {
    return await _authService.sendSms(phone);
  }

  /// 登录
  Future<bool> login(String phone, String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.login(phone, code);
      if (result.success) {
        _user = result.user;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = result.message;
    } catch (e) {
      final appError = AppError.fromException(e);
      if (appError.type == ErrorType.network) {
        _error = '网络连接异常，请检查后端服务是否启动';
      } else if (appError.type == ErrorType.timeout) {
        _error = '请求超时，请检查网络连接';
      } else {
        _error = '登录失败: ${appError.message}';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// 账号密码登录
  Future<bool> passwordLogin(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.passwordLogin(username, password);
      if (result.success) {
        _user = result.user;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = result.message;
    } catch (e) {
      final appError = AppError.fromException(e);
      if (appError.type == ErrorType.network) {
        _error = '网络连接异常，请检查后端服务是否启动';
      } else if (appError.type == ErrorType.timeout) {
        _error = '请求超时，请检查网络连接';
      } else {
        _error = '登录失败: ${appError.message}';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// 注册账号
  Future<bool> register(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.register(username, password);
      if (result.success) {
        _user = result.user;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = result.message;
    } catch (e) {
      final appError = AppError.fromException(e);
      if (appError.type == ErrorType.network) {
        _error = '网络连接异常，请检查后端服务是否启动';
      } else if (appError.type == ErrorType.timeout) {
        _error = '请求超时，请检查网络连接';
      } else {
        _error = '注册失败: ${appError.message}';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// 退出登录
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  /// 更新用户资料
  Future<bool> updateProfile({String? nickname, String? avatarUrl}) async {
    final success = await _userService.updateProfile(
      nickname: nickname,
      avatarUrl: avatarUrl,
    );
    if (success && _user != null) {
      _user = _user!.copyWith(
        nickname: nickname ?? _user!.nickname,
        avatarUrl: avatarUrl ?? _user!.avatarUrl,
      );
      notifyListeners();
    }
    return success;
  }

  /// 切换模式
  Future<bool> switchMode(UserMode mode) async {
    final success = await _userService.switchMode(mode);
    if (success && _user != null) {
      _user = _user!.copyWith(mode: mode);
      notifyListeners();
    }
    return success;
  }
}
