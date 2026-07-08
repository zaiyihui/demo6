import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../utils/color_utils.dart';

class VoiceRecordScreen extends StatefulWidget {
  const VoiceRecordScreen({super.key});

  @override
  State<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

class _VoiceRecordScreenState extends State<VoiceRecordScreen> {
  bool _isRecording = false;
  String? _resultText;

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('语音输入'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                setState(() => _isRecording = !_isRecording);
                if (_isRecording) {
                  _startRecording();
                } else {
                  _stopRecording();
                }
              },
              child: Container(
                width: isElderMode ? 150 : 120,
                height: isElderMode ? 150 : 120,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red : Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: ColorUtils.withAlpha(_isRecording ? Colors.red : Colors.green, 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  size: isElderMode ? 60 : 48,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _isRecording ? '正在录音...' : '点击开始录音',
              style: TextStyle(
                fontSize: isElderMode ? 22 : 18,
                color: Colors.grey[600],
              ),
            ),
            if (_resultText != null) ...[
              const SizedBox(height: 32),
              Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      '识别结果',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_resultText!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _resultText != null
                  ? () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('语音记录已保存')),
                      );
                    }
                  : null,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _startRecording() {}

  void _stopRecording() {
    setState(() {
      _resultText = '今日身体状况良好，疼痛减轻，活动正常。';
    });
  }
}