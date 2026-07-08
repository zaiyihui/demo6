import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/ai_service.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/elder_adaptive.dart';
import '../../config/theme.dart';

class AISettingsScreen extends StatefulWidget {
  final bool isElderMode;

  const AISettingsScreen({
    super.key,
    this.isElderMode = false,
  });

  @override
  State<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends State<AISettingsScreen> {
  final TextEditingController _apiEndpointController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _modelNameController = TextEditingController();
  final TextEditingController _systemPromptController = TextEditingController();
  bool _isSaving = false;
  bool _isTesting = false;
  bool _hasCredentials = false;
  bool _showApiKey = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  @override
  void dispose() {
    _apiEndpointController.dispose();
    _apiKeyController.dispose();
    _modelNameController.dispose();
    _systemPromptController.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    const storage = FlutterSecureStorage();
    final configJson = await storage.read(key: 'ai_config') ?? '';

    if (configJson.isNotEmpty) {
      try {
        final config = AIConfig.fromJson(Map<String, dynamic>.from(
          (jsonDecode(configJson) as Map).cast<String, dynamic>(),
        ));

        setState(() {
          _apiEndpointController.text = config.apiEndpoint;
          _apiKeyController.text = config.apiKey;
          _modelNameController.text = config.modelName;
          _systemPromptController.text = config.systemPrompt;
          _hasCredentials = config.isValid;
        });

        AIService.setConfig(config);
      } catch (e) {
        _showError('配置加载失败：$e');
      }
    }
  }

  Future<void> _saveConfig() async {
    final apiEndpoint = _apiEndpointController.text.trim();
    final apiKey = _apiKeyController.text.trim();
    final modelName = _modelNameController.text.trim();
    final systemPrompt = _systemPromptController.text.trim();

    if (apiEndpoint.isEmpty || apiKey.isEmpty) {
      _showError('请填写完整的API端点和API密钥');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final config = AIConfig(
        apiEndpoint: apiEndpoint,
        apiKey: apiKey,
        modelName: modelName.isNotEmpty ? modelName : 'gpt-3.5-turbo',
        systemPrompt: systemPrompt,
      );

      const storage = FlutterSecureStorage();
      await storage.write(key: 'ai_config', value: jsonEncode(config.toJson()));

      AIService.setConfig(config);

      setState(() => _hasCredentials = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('API配置保存成功')),
        );
      }
    } catch (e) {
      _showError('保存失败：$e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _testConfig() async {
    final apiEndpoint = _apiEndpointController.text.trim();
    final apiKey = _apiKeyController.text.trim();
    final modelName = _modelNameController.text.trim();
    final systemPrompt = _systemPromptController.text.trim();

    if (apiEndpoint.isEmpty || apiKey.isEmpty) {
      _showError('请先填写API端点和API密钥');
      return;
    }

    setState(() => _isTesting = true);

    try {
      final config = AIConfig(
        apiEndpoint: apiEndpoint,
        apiKey: apiKey,
        modelName: modelName.isNotEmpty ? modelName : 'gpt-3.5-turbo',
        systemPrompt: systemPrompt,
      );

      AIService.setConfig(config);

      final result = await AIService.chatCompletion('Hello');

      if (mounted) {
        if (result != null && result['choices'] != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('API连接测试成功'),
              backgroundColor: AppColors.successGreen,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('API连接测试失败，请检查配置'),
              backgroundColor: AppColors.dangerRed,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('测试失败：${e.toString()}'),
            backgroundColor: AppColors.dangerRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTesting = false);
      }
    }
  }

  Future<void> _clearConfig() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('清除API配置', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
        content: Text('确定要清除已配置的API信息吗？清除后将使用本地分析模式。', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('清除', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      const storage = FlutterSecureStorage();
      await storage.delete(key: 'ai_config');

      _apiEndpointController.clear();
      _apiKeyController.clear();
      _modelNameController.clear();
      _systemPromptController.clear();
      if (!mounted) return;
      setState(() => _hasCredentials = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已清除API配置，将使用本地分析模式')),
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.dangerRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AI设置',
          style: TextStyle(fontSize: widget.isElderMode ? 24 : 18),
        ),
      ),
      body: Container(
        decoration: widget.isElderMode
            ? null
            : BoxDecoration(gradient: AppGradients.subtleBackgroundWithAlpha(blueAlpha: 0.06, greenAlpha: 0.04)),
        color: widget.isElderMode ? AppColors.backgroundLight : null,
        child: ListView(
          padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
          children: [
            _buildStatusCard(),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildInfoCard(),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildInputCard(),
            SizedBox(height: widget.isElderMode ? 32 : 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return LiquidGlassCard(
      padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _hasCredentials
                  ? AppColors.successGreen.withValues(alpha: 0.15)
                  : AppColors.warningOrange.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _hasCredentials ? Icons.check_circle : Icons.info_outline,
              color: _hasCredentials ? AppColors.successGreen : AppColors.warningOrange,
              size: 32,
            ),
          ),
          SizedBox(width: widget.isElderMode ? 20 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hasCredentials ? 'AI功能已启用' : 'AI功能未配置',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 22 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: widget.isElderMode ? 8 : 4),
                Text(
                  _hasCredentials ? '已配置自定义AI API，可使用AI智能分析功能' : '未配置API，当前使用本地数据库分析',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 16 : 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return LiquidGlassCard(
      padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
      backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.primaryGreen, size: widget.isElderMode ? 24 : 20),
              const SizedBox(width: 8),
              Text(
                '如何配置API',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 18 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          _buildInfoStep('1. 选择支持OpenAI兼容接口的AI服务提供商'),
          _buildInfoStep('2. 获取API端点地址（Endpoint）和API密钥（API Key）'),
          _buildInfoStep('3. 填写模型名称（如gpt-3.5-turbo、gpt-4等）'),
          _buildInfoStep('4. 可选：自定义系统提示词以调整AI行为'),
          _buildInfoStep('5. 点击"测试连接"验证配置是否正确'),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          Container(
            padding: EdgeInsets.all(widget.isElderMode ? 12 : 8),
            decoration: BoxDecoration(
              color: AppColors.warningOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8),
            ),
            child: Column(
              children: [
                Text(
                  '支持的服务提供商：',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 15 : 13,
                    color: AppColors.warningOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '• OpenAI（https://api.openai.com/v1/chat/completions）',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '• 阿里云通义千问（https://dashscope.aliyuncs.com/compatible-mode/v1）',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '• 百度文心一言（https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions）',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '• 智谱AI（https://open.bigmodel.cn/api/paas/v4/chat/completions）',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: widget.isElderMode ? 8 : 4),
          Container(
            padding: EdgeInsets.all(widget.isElderMode ? 12 : 8),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8),
            ),
            child: Text(
              '安全提示：API密钥将加密存储在设备本地，不会上传至服务器，请妥善保管。',
              style: TextStyle(
                fontSize: widget.isElderMode ? 15 : 13,
                color: AppColors.accentBlue,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoStep(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isElderMode ? 6 : 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: widget.isElderMode ? 16 : 14,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return LiquidGlassCard(
      padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'API配置',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          _buildTextField(
            controller: _apiEndpointController,
            label: 'API端点',
            hint: '如：https://api.openai.com/v1/chat/completions',
            icon: Icons.link_outlined,
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          _buildTextField(
            controller: _apiKeyController,
            label: 'API密钥',
            hint: '请输入您的API密钥',
            icon: Icons.key_outlined,
            obscureText: !_showApiKey,
            suffixIcon: IconButton(
              icon: Icon(
                _showApiKey ? Icons.visibility : Icons.visibility_off,
                color: AppColors.textHint,
              ),
              onPressed: () => setState(() => _showApiKey = !_showApiKey),
            ),
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          _buildTextField(
            controller: _modelNameController,
            label: '模型名称',
            hint: '如：gpt-3.5-turbo（可选，默认gpt-3.5-turbo）',
            icon: Icons.model_training_outlined,
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          _buildTextArea(
            controller: _systemPromptController,
            label: '系统提示词（可选）',
            hint: '设置AI助手的角色和行为规则',
            icon: Icons.message_outlined,
          ),
          SizedBox(height: widget.isElderMode ? 24 : 20),
          Row(
            children: [
              Expanded(
                child: LiquidGlassButton.text(
                  onPressed: _isSaving ? null : _saveConfig,
                  text: _isSaving ? '保存中...' : '保存配置',
                  backgroundColor: AppColors.primaryGreen,
                  textColor: Colors.white,
                  isElderMode: widget.isElderMode,
                  isDisabled: _isSaving,
                  icon: _isSaving
                      ? SizedBox(
                          width: widget.isElderMode ? 24 : 20,
                          height: widget.isElderMode ? 24 : 20,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.save, color: Colors.white),
                ),
              ),
              SizedBox(width: widget.isElderMode ? 12 : 8),
              Expanded(
                child: LiquidGlassButton.text(
                  onPressed: _isTesting ? null : _testConfig,
                  text: _isTesting ? '测试中...' : '测试连接',
                  backgroundColor: AppColors.accentBlue,
                  textColor: Colors.white,
                  isElderMode: widget.isElderMode,
                  isDisabled: _isTesting,
                  icon: _isTesting
                      ? SizedBox(
                          width: widget.isElderMode ? 24 : 20,
                          height: widget.isElderMode ? 24 : 20,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.network_check, color: Colors.white),
                ),
              ),
            ],
          ),
          if (_hasCredentials) ...[
            SizedBox(height: widget.isElderMode ? 16 : 12),
            Row(
              children: [
                Expanded(
                  child: LiquidGlassButton.text(
                    onPressed: _clearConfig,
                    text: '清除配置',
                    backgroundColor: AppColors.dangerRed.withValues(alpha: 0.1),
                    textColor: AppColors.dangerRed,
                    isElderMode: widget.isElderMode,
                    icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return ElderTextField(
      controller: controller,
      labelText: label,
      hintText: hint,
      obscureText: obscureText,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildTextArea({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: widget.isElderMode ? 16 : 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: widget.isElderMode ? 8 : 4),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          padding: EdgeInsets.all(widget.isElderMode ? 12 : 10),
          child: TextField(
            controller: controller,
            maxLines: 4,
            minLines: 3,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: widget.isElderMode ? 16 : 14, color: AppColors.textHint),
              border: InputBorder.none,
              prefixIcon: Icon(icon, size: widget.isElderMode ? 24 : 20, color: AppColors.textHint),
              prefixIconConstraints: BoxConstraints(minWidth: widget.isElderMode ? 48 : 40),
            ),
            style: TextStyle(fontSize: widget.isElderMode ? 16 : 14),
          ),
        ),
      ],
    );
  }
}
