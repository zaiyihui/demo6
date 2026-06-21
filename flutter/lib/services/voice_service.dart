import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/// 语音服务
class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _initialized = false;
  bool _isListening = false;

  /// 是否正在录音
  bool get isListening => _isListening;

  /// 初始化语音识别
  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      // 检查麦克风权限
      final micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted) {
        debugPrint('麦克风权限未授权');
        return false;
      }

      _initialized = await _speech.initialize(
        onError: (error) => debugPrint('语音识别错误: $error'),
        onStatus: (status) => debugPrint('语音识别状态: $status'),
      );

      return _initialized;
    } catch (e) {
      debugPrint('初始化语音识别失败: $e');
      return false;
    }
  }

  /// 开始语音识别
  Future<void> startListening({
    required Function(String) onResult,
    Function(String)? onPartialResult,
    String localeId = 'zh_CN',
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!_initialized) {
      final success = await initialize();
      if (!success) {
        onResult('语音识别初始化失败');
        return;
      }
    }

    if (_isListening) return;

    _isListening = true;

    try {
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            onResult(result.recognizedWords);
            _isListening = false;
          } else if (onPartialResult != null) {
            onPartialResult(result.recognizedWords);
          }
        },
        listenFor: timeout,
        pauseFor: const Duration(seconds: 3),
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.confirmation,
        ),
        localeId: localeId,
      );
    } catch (e) {
      debugPrint('开始语音识别失败: $e');
      _isListening = false;
      onResult('语音识别启动失败');
    }
  }

  /// 停止语音识别
  Future<void> stopListening() async {
    if (!_isListening) return;

    try {
      await _speech.stop();
      _isListening = false;
    } catch (e) {
      debugPrint('停止语音识别失败: $e');
    }
  }

  /// 取消语音识别
  Future<void> cancelListening() async {
    try {
      await _speech.cancel();
      _isListening = false;
    } catch (e) {
      debugPrint('取消语音识别失败: $e');
    }
  }

  /// 获取可用语言
  Future<List<stt.LocaleName>> getAvailableLocales() async {
    if (!_initialized) {
      await initialize();
    }
    return await _speech.locales();
  }

  /// 检查语音识别是否可用
  Future<bool> isAvailable() async {
    if (!_initialized) {
      return await initialize();
    }
    return _initialized;
  }
}

/// 语音命令类型
enum VoiceCommand {
  addMedication,    // 添加用药
  addTask,          // 添加任务
  recordProgress,   // 记录进度
  viewRecords,      // 查看记录
  setReminder,      // 设置提醒
  unknown,          // 未知命令
}

/// 语音命令解析器
class VoiceCommandParser {
  /// 解析语音命令
  static VoiceCommand parseCommand(String text) {
    final lowerText = text.toLowerCase();

    if (lowerText.contains('添加用药') ||
        lowerText.contains('记录用药') ||
        lowerText.contains('吃药')) {
      return VoiceCommand.addMedication;
    }

    if (lowerText.contains('添加任务') ||
        lowerText.contains('新建任务') ||
        lowerText.contains('提醒我')) {
      return VoiceCommand.addTask;
    }

    if (lowerText.contains('记录进度') ||
        lowerText.contains('更新进度') ||
        lowerText.contains('康复情况')) {
      return VoiceCommand.recordProgress;
    }

    if (lowerText.contains('查看记录') ||
        lowerText.contains('我的记录') ||
        lowerText.contains('历史记录')) {
      return VoiceCommand.viewRecords;
    }

    if (lowerText.contains('设置提醒') ||
        lowerText.contains('提醒时间')) {
      return VoiceCommand.setReminder;
    }

    return VoiceCommand.unknown;
  }

  /// 从语音文本中提取用药信息
  static Map<String, dynamic>? extractMedicationInfo(String text) {
    // 简单的关键词提取，实际应用中可以使用 NLP
    final Map<String, dynamic> result = {};

    // 提取药品名称
    final namePatterns = ['药名', '药品', '吃', '服用'];
    for (final pattern in namePatterns) {
      if (text.contains(pattern)) {
        final index = text.indexOf(pattern);
        if (index + pattern.length < text.length) {
          result['name'] = text.substring(index + pattern.length).trim();
          break;
        }
      }
    }

    // 提取剂量
    final doseMatch = RegExp(r'(\d+)[片粒颗毫升毫克]').firstMatch(text);
    if (doseMatch != null) {
      result['dose'] = doseMatch.group(0);
    }

    // 提取时间
    final timePatterns = ['早上', '中午', '晚上', '饭前', '饭后', '睡前'];
    for (final pattern in timePatterns) {
      if (text.contains(pattern)) {
        result['time'] = pattern;
        break;
      }
    }

    return result.isNotEmpty ? result : null;
  }

  /// 从语音文本中提取任务信息
  static Map<String, dynamic>? extractTaskInfo(String text) {
    final Map<String, dynamic> result = {};

    // 提取任务内容
    final taskPatterns = ['提醒我', '要做', '完成', '办理'];
    for (final pattern in taskPatterns) {
      if (text.contains(pattern)) {
        final index = text.indexOf(pattern);
        if (index + pattern.length < text.length) {
          result['title'] = text.substring(index + pattern.length).trim();
          break;
        }
      }
    }

    // 提取时间
    final timeMatch = RegExp(r'(\d+)[点时分](\d+)?[分]?').firstMatch(text);
    if (timeMatch != null) {
      result['time'] = timeMatch.group(0);
    }

    // 提取日期
    final datePatterns = ['今天', '明天', '后天', '下周', '周末'];
    for (final pattern in datePatterns) {
      if (text.contains(pattern)) {
        result['date'] = pattern;
        break;
      }
    }

    return result.isNotEmpty ? result : null;
  }
}
