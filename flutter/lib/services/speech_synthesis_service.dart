import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SpeechSynthesisService {
  static final SpeechSynthesisService _instance = SpeechSynthesisService._internal();
  factory SpeechSynthesisService() => _instance;
  SpeechSynthesisService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _isSpeaking = false;
  double _rate = 0.8;

  bool get isSpeaking => _isSpeaking;

  double get rate => _rate;

  set rate(double value) {
    _rate = value.clamp(0.5, 1.5);
  }

  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      await _tts.setLanguage('zh-CN');

      _tts.setStartHandler(() {
        _isSpeaking = true;
        debugPrint('开始语音播报');
      });

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        debugPrint('语音播报完成');
      });

      _tts.setErrorHandler((message) {
        _isSpeaking = false;
        debugPrint('语音播报错误: $message');
      });

      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('初始化语音合成失败: $e');
      return false;
    }
  }

  Future<void> speak(String text, {bool stopPrevious = true}) async {
    if (text.isEmpty) return;

    if (!_initialized) {
      await initialize();
    }

    if (stopPrevious && _isSpeaking) {
      await stop();
    }

    try {
      await _tts.speak(text);
    } catch (e) {
      debugPrint('语音播报失败: $e');
    }
  }

  Future<void> stop() async {
    if (!_isSpeaking) return;

    try {
      await _tts.stop();
      _isSpeaking = false;
    } catch (e) {
      debugPrint('停止语音播报失败: $e');
    }
  }

  Future<void> pause() async {
    if (!_isSpeaking) return;

    try {
      await _tts.pause();
    } catch (e) {
      debugPrint('暂停语音播报失败: $e');
    }
  }

  Future<void> resume() async {
    try {
      await _tts.speak('');
    } catch (e) {
      debugPrint('恢复语音播报失败: $e');
    }
  }

  Future<void> setLanguage(String languageCode) async {
    try {
      await _tts.setLanguage(languageCode);
    } catch (e) {
      debugPrint('设置语言失败: $e');
    }
  }

  Future<List<String>> getAvailableLanguages() async {
    try {
      return [];
    } catch (e) {
      debugPrint('获取可用语言失败: $e');
      return [];
    }
  }

  void setElderMode(bool enable) {
    rate = enable ? 0.7 : 0.9;
  }
}

class TextToSpeechWidget extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final bool autoPlay;
  final bool showButton;

  const TextToSpeechWidget({
    super.key,
    required this.text,
    this.style,
    this.autoPlay = false,
    this.showButton = true,
  });

  @override
  State<TextToSpeechWidget> createState() => _TextToSpeechWidgetState();
}

class _TextToSpeechWidgetState extends State<TextToSpeechWidget> {
  final SpeechSynthesisService _speechService = SpeechSynthesisService();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _playText();
    }
  }

  @override
  void dispose() {
    _speechService.stop();
    super.dispose();
  }

  Future<void> _playText() async {
    setState(() => _isPlaying = true);
    await _speechService.speak(widget.text);
    setState(() => _isPlaying = false);
  }

  Future<void> _stopPlaying() async {
    await _speechService.stop();
    setState(() => _isPlaying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.text,
            style: widget.style,
          ),
        ),
        if (widget.showButton)
          IconButton(
            icon: _isPlaying
                ? const Icon(Icons.stop, color: Color(0xFFF44336))
                : const Icon(Icons.volume_up, color: Color(0xFF4CAF50)),
            onPressed: _isPlaying ? _stopPlaying : _playText,
            tooltip: _isPlaying ? '停止播放' : '语音播放',
          ),
      ],
    );
  }
}