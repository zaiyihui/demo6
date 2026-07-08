import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import '../services/speech_synthesis_service.dart';

/// 模式状态管理
class ModeProvider with ChangeNotifier {
  final UserService _userService = UserService();
  final SpeechSynthesisService _speechService = SpeechSynthesisService();

  UserMode _currentMode = UserMode.standard;
  bool _isElderMode = false;

  UserMode get currentMode => _currentMode;
  bool get isElderMode => _isElderMode;

  /// 设置模式
  void setMode(UserMode mode) {
    _currentMode = mode;
    _isElderMode = mode == UserMode.elder;
    _speechService.setElderMode(_isElderMode);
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
      _speechService.setElderMode(_isElderMode);
      _speakModeSwitch(newMode);
      notifyListeners();
    }
    return success;
  }

  /// 初始化模式
  void initMode(UserMode mode) {
    _currentMode = mode;
    _isElderMode = mode == UserMode.elder;
    _speechService.setElderMode(_isElderMode);
    notifyListeners();
  }

  /// 模式切换语音播报
  Future<void> _speakModeSwitch(UserMode mode) async {
    await _speechService.initialize();
    final message = mode == UserMode.elder
        ? '已切换到长辈模式，字体更大更清晰'
        : '已切换到标准模式';
    await _speechService.speak(message);
  }

  /// 语音播报文本（供外部调用）
  Future<void> speak(String text) async {
    await _speechService.initialize();
    await _speechService.speak(text);
  }

  /// 停止语音播报
  Future<void> stopSpeaking() async {
    await _speechService.stop();
  }

  /// 获取语音播放状态
  bool get isSpeaking => _speechService.isSpeaking;
}
