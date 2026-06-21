import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/user_service.dart';

/// 模式状态管理
class ModeProvider with ChangeNotifier {
  final UserService _userService = UserService();

  UserMode _currentMode = UserMode.standard;
  bool _isElderMode = false;

  UserMode get currentMode => _currentMode;
  bool get isElderMode => _isElderMode;

  /// 设置模式
  void setMode(UserMode mode) {
    _currentMode = mode;
    _isElderMode = mode == UserMode.elder;
    notifyListeners();
  }

  /// 切换模式
  Future<bool> toggleMode() async {
    final newMode = _currentMode == UserMode.standard
        ? UserMode.elder
        : UserMode.standard;

    final success = await _userService.switchMode(newMode);
    if (success) {
      _currentMode = newMode;
      _isElderMode = newMode == UserMode.elder;
      notifyListeners();
    }
    return success;
  }

  /// 初始化模式
  void initMode(UserMode mode) {
    _currentMode = mode;
    _isElderMode = mode == UserMode.elder;
    notifyListeners();
  }
}
