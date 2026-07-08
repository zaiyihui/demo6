import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../providers/mode_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/risk_warning.dart';
import '../../utils/responsive_utils.dart';
import '../../config/theme.dart';
import '../../services/ai_service.dart';

class VoiceInteractionScreen extends StatefulWidget {
  const VoiceInteractionScreen({super.key});

  @override
  State<VoiceInteractionScreen> createState() => _VoiceInteractionScreenState();
}

class _VoiceInteractionScreenState extends State<VoiceInteractionScreen> with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  final TextEditingController _textController = TextEditingController();

  bool _isListening = false;
  bool _isSpeaking = false;
  String _lastWords = '';
  String _lastResponse = '';

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  void _initSpeech() async {
    await _speech.initialize(
      onStatus: (status) {},
      onError: (error) {},
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _speech.stop();
    _audioPlayer.dispose();
    _flutterTts.stop();
    _animationController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _startListening() async {
    _lastWords = '';
    await _speech.listen(
      onResult: (result) {
        setState(() {
          _lastWords = result.recognizedWords;
        });
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'zh_CN',
    );
    setState(() => _isListening = true);
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    if (_lastWords.isNotEmpty) {
      _generateResponse(_lastWords);
    }
  }

  void _generateResponse(String question) async {
    String response = '';

    if (AIService.hasConfig) {
      setState(() => _isSpeaking = true);
      try {
        final aiResult = await AIService.chatCompletion(question);
        if (aiResult != null && aiResult['choices'] != null && aiResult['choices'].isNotEmpty) {
          response = aiResult['choices'][0]['message']['content']?.toString() ?? '';
        }
      } catch (e) {
        response = '';
      } finally {
        setState(() => _isSpeaking = false);
      }
    }

    if (response.isEmpty) {
      response = _getLocalResponse(question);
    }

    setState(() => _lastResponse = response);
  }

  String _getLocalResponse(String question) {
    if (question.contains('耳朵') && question.contains('疼')) {
      return '您好，根据您的描述，术后出现耳朵疼痛可能与以下因素有关：\n\n1. 麻醉反应：部分患者术后可能出现耳部不适\n2. 体位影响：长时间保持同一姿势可能导致耳部压力\n3. 感染：如果伴有发热或分泌物，建议及时就医\n\n建议：\n• 观察疼痛是否持续或加重\n• 如疼痛剧烈或伴有其他症状，请联系您的主治医生';
    } else if (question.contains('吃') || question.contains('饮食')) {
      return '关于术后饮食建议：\n\n✅ 推荐食物：\n• 小米粥、南瓜粥 - 易消化，养胃\n• 鸡蛋、鱼汤 - 补充蛋白质\n• 新鲜蔬菜水果 - 补充维生素\n\n❌ 应避免：\n• 辛辣刺激食物（辣椒、花椒）\n• 生冷食物（冰淇淋、冷饮）\n• 油腻食物（炸鸡、肥肉）\n• 酒精类饮品\n\n如有特殊情况，请咨询您的主治医生。';
    } else if (question.contains('拆线')) {
      return '关于拆线，您需要准备以下问题向医生咨询：\n\n1. 拆线时间\n   • 请问我的伤口什么时候可以拆线？\n   • 拆线后还需要特别护理吗？\n\n2. 注意事项\n   • 拆线前需要注意什么？\n   • 拆线过程会痛吗？\n\n3. 后续护理\n   • 拆线后如何护理伤口？\n   • 什么时候可以洗澡？\n\n4. 复诊安排\n   • 需要什么时候回院复查？\n   • 复查时需要准备什么？';
    } else {
      return '感谢您的提问！\n\n我已收到您的问题："$question"\n\n由于我是智能助手，建议您：\n\n1. 如有身体不适或疑问，请及时联系您的主治医生\n2. 紧急情况下请拨打医院急救电话\n3. 您也可以在应用中使用"一键求助"功能获取详细描述\n\n祝您早日康复！';
    }
  }

  void _speakResponse() async {
    if (_lastResponse.isEmpty) return;

    setState(() => _isSpeaking = true);

    try {
      await _flutterTts.setLanguage('zh-CN');
      await _flutterTts.setSpeechRate(0.8);
      await _flutterTts.setVolume(1.0);

      _flutterTts.setCompletionHandler(() {
        setState(() => _isSpeaking = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('语音播报完成')),
          );
        }
      });

      await _flutterTts.speak(_lastResponse);
    } catch (e) {
      debugPrint('语音播报失败: $e');
      setState(() => _isSpeaking = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('语音播报失败，请检查设备语音设置')),
        );
      }
    }
  }

  void _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() => _isSpeaking = false);
  }

  void _copyToClipboard() {
    if (_lastResponse.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _lastResponse));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('语音助手'),
        centerTitle: true,
      ),
      body: Container(
        decoration: isElderMode ? null : BoxDecoration(gradient: AppGradients.subtleBackgroundWithAlpha()),
        color: isElderMode ? AppColors.backgroundLight : null,
        child: ResponsiveUtils.adaptiveLayout(
          context: context,
          mobile: Column(
            children: [
              if (_lastResponse.isEmpty) _buildExampleQuestions(context, isElderMode),
              Expanded(child: _buildResponseDisplay(context, isElderMode)),
              _buildInputArea(context, isElderMode),
            ],
          ),
          tablet: Row(
            children: [
              Expanded(
                flex: 3,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
                  child: Column(
                    children: [
                      if (_lastResponse.isEmpty) _buildExampleQuestions(context, isElderMode),
                      _buildResponseDisplay(context, isElderMode),
                      SizedBox(height: ResponsiveUtils.getSpacing(context)),
                      MedicalDisclaimer(isElderMode: isElderMode),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                    ),
                  ),
                  child: _buildInputArea(context, isElderMode),
                ),
              ),
            ],
          ),
          desktop: Row(
            children: [
              Expanded(
                flex: 3,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
                  child: Column(
                    children: [
                      if (_lastResponse.isEmpty) _buildExampleQuestions(context, isElderMode),
                      _buildResponseDisplay(context, isElderMode),
                      SizedBox(height: ResponsiveUtils.getSpacing(context)),
                      MedicalDisclaimer(isElderMode: isElderMode),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                    ),
                  ),
                  child: _buildInputArea(context, isElderMode),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExampleQuestions(BuildContext context, bool isElderMode) {
    return LiquidGlassCard(
      isElderMode: isElderMode,
      margin: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '您可以这样问我：',
            style: TextStyle(
              fontSize: ResponsiveUtils.getBodySize(context),
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          Wrap(
            spacing: ResponsiveUtils.getSpacing(context),
            runSpacing: ResponsiveUtils.getSpacing(context),
            children: [
              _ExampleChip(
                text: '"我今早耳朵有点疼"',
                onTap: () {
                  _textController.text = '我今早耳朵有点疼';
                  _generateResponse('我今早耳朵有点疼');
                },
                isElderMode: isElderMode,
              ),
              _ExampleChip(
                text: '"我能吃炒馍花吗？"',
                onTap: () {
                  _textController.text = '我能吃炒馍花吗？';
                  _generateResponse('我能吃炒馍花吗？');
                },
                isElderMode: isElderMode,
              ),
              _ExampleChip(
                text: '"帮我整理明天拆线要问医生的问题"',
                onTap: () {
                  _textController.text = '帮我整理明天拆线要问医生的问题';
                  _generateResponse('帮我整理明天拆线要问医生的问题');
                },
                isElderMode: isElderMode,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponseDisplay(BuildContext context, bool isElderMode) {
    return Column(
      children: [
        if (_lastWords.isNotEmpty)
          LiquidGlassCard(
            isElderMode: isElderMode,
            margin: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mic,
                        color: Theme.of(context).colorScheme.primary, size: ResponsiveUtils.getIconSize(context)),
                    SizedBox(width: ResponsiveUtils.getSpacing(context)),
                    Text(
                      '您说的：',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getTitleSize(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.getSpacing(context)),
                Text(
                  _lastWords,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getTitleSize(context),
                  ),
                ),
              ],
            ),
          ),
        if (_lastResponse.isNotEmpty) ...[
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          LiquidGlassCard(
            isElderMode: isElderMode,
            margin: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.smart_toy,
                        color: Theme.of(context).colorScheme.secondary, size: ResponsiveUtils.getIconSize(context)),
                    SizedBox(width: ResponsiveUtils.getSpacing(context)),
                    Text(
                      '助手回复：',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getTitleSize(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.copy, size: ResponsiveUtils.getIconSize(context)),
                      onPressed: _copyToClipboard,
                      tooltip: '复制',
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.getSpacing(context)),
                Text(
                  _lastResponse,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getBodySize(context),
                    height: 1.6,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getSpacing(context)),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSpeaking ? _stopSpeaking : _speakResponse,
                        icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up,
                            size: ResponsiveUtils.getIconSize(context)),
                        label: Text(_isSpeaking ? '停止播报' : '语音播报',
                            style: TextStyle(fontSize: ResponsiveUtils.getBodySize(context))),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(0, isElderMode ? 56 : 48),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInputArea(BuildContext context, bool isElderMode) {
    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!_isListening && _lastResponse.isEmpty)
            TextField(
              controller: _textController,
              maxLines: 2,
              style: TextStyle(fontSize: ResponsiveUtils.getBodySize(context)),
              decoration: InputDecoration(
                hintText: '或直接输入您的问题...',
                hintStyle: TextStyle(fontSize: ResponsiveUtils.getBodySize(context)),
                suffixIcon: IconButton(
                  icon: Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
                  onPressed: () {
                    if (_textController.text.isNotEmpty) {
                      _generateResponse(_textController.text);
                    }
                  },
                ),
              ),
            ),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          GestureDetector(
            onTapDown: (_) => _startListening(),
            onTapUp: (_) => _stopListening(),
            onTapCancel: _stopListening,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isListening ? _scaleAnimation.value : 1.0,
                  child: Container(
                    width: isElderMode ? 100 : 80,
                    height: isElderMode ? 100 : 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening ? Colors.red : Theme.of(context).colorScheme.primary,
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening ? Colors.red : Theme.of(context).colorScheme.primary)
                              .withValues(alpha: 0.4),
                          blurRadius: isElderMode ? 24 : 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.stop : Icons.mic,
                      color: Colors.white,
                      size: isElderMode ? 48 : 36,
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: ResponsiveUtils.getSpacing(context) / 2),
          Text(
            _isListening ? '正在聆听...' : '按住说话',
            style: TextStyle(
              fontSize: ResponsiveUtils.getBodySize(context),
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isElderMode;

  const _ExampleChip({
    required this.text,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isElderMode ? 20 : 16,
          vertical: isElderMode ? 12 : 10,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(isElderMode ? 24 : 20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isElderMode ? 16 : 14,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
