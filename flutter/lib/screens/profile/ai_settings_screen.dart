import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  final TextEditingController _secretIdController = TextEditingController();
  final TextEditingController _secretKeyController = TextEditingController();
  bool _isSaving = false;
  bool _hasCredentials = false;
  bool _showSecretKey = false;

  @override
  void initState() {
    super.initState();
    _loadCredentials();
  }

  @override
  void dispose() {
    _secretIdController.dispose();
    _secretKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final secretId = prefs.getString('ai_secret_id') ?? '';
    final secretKey = prefs.getString('ai_secret_key') ?? '';

    setState(() {
      _secretIdController.text = secretId;
      _secretKeyController.text = secretKey;
      _hasCredentials = secretId.isNotEmpty && secretKey.isNotEmpty;
    });

    if (_hasCredentials) {
      AIService.setCredentials(secretId, secretKey);
    }
  }

  Future<void> _saveCredentials() async {
    final secretId = _secretIdController.text.trim();
    final secretKey = _secretKeyController.text.trim();

    if (secretId.isEmpty || secretKey.isEmpty) {
      _showError('请填写完整的SecretId和SecretKey');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ai_secret_id', secretId);
      await prefs.setString('ai_secret_key', secretKey);

      AIService.setCredentials(secretId, secretKey);

      setState(() => _hasCredentials = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('API密钥配置成功')),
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

  Future<void> _clearCredentials() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('清除API密钥', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
        content: Text('确定要清除已配置的API密钥吗？清除后将使用本地分析模式。', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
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
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('ai_secret_id');
      await prefs.remove('ai_secret_key');

      _secretIdController.clear();
      _secretKeyController.clear();
      setState(() => _hasCredentials = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已清除API密钥，将使用本地分析模式')),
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
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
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
                  _hasCredentials
                      ? '已配置腾讯混元API密钥，可使用AI智能分析功能'
                      : '未配置API密钥，当前使用本地数据库分析',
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
                '如何获取API密钥',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 18 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          _buildInfoStep('1. 访问腾讯云官网：https://cloud.tencent.com'),
          _buildInfoStep('2. 登录账号，进入"控制台"'),
          _buildInfoStep('3. 搜索"云API密钥"，进入密钥管理'),
          _buildInfoStep('4. 点击"新建密钥"，获取SecretId和SecretKey'),
          _buildInfoStep('5. 确保账户已开通混元大模型服务'),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          Container(
            padding: EdgeInsets.all(widget.isElderMode ? 12 : 8),
            decoration: BoxDecoration(
              color: AppColors.warningOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8),
            ),
            child: Text(
              '提示：使用腾讯混元 hunyuan-lite 模型免费版，每日有免费调用额度。',
              style: TextStyle(
                fontSize: widget.isElderMode ? 15 : 13,
                color: AppColors.warningOrange,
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
            'API密钥配置',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          _buildTextField(
            controller: _secretIdController,
            label: 'SecretId',
            hint: '请输入腾讯云SecretId',
            icon: Icons.key_outlined,
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          _buildTextField(
            controller: _secretKeyController,
            label: 'SecretKey',
            hint: '请输入腾讯云SecretKey',
            icon: Icons.lock_outlined,
            obscureText: !_showSecretKey,
            suffixIcon: IconButton(
              icon: Icon(
                _showSecretKey ? Icons.visibility : Icons.visibility_off,
                color: AppColors.textHint,
              ),
              onPressed: () => setState(() => _showSecretKey = !_showSecretKey),
            ),
          ),
          SizedBox(height: widget.isElderMode ? 24 : 20),
          Row(
            children: [
              Expanded(
                child: LiquidGlassButton.text(
                  onPressed: _isSaving ? null : _saveCredentials,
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
            ],
          ),
          if (_hasCredentials) ...[
            SizedBox(height: widget.isElderMode ? 16 : 12),
            Row(
              children: [
                Expanded(
                  child: LiquidGlassButton.text(
                    onPressed: _clearCredentials,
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
}