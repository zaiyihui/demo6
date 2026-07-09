import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../services/network_service.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../config/theme.dart';
import '../../config/app_config.dart';
import '../../utils/error_handler.dart';
import '../../screens/home/home_screen.dart';

/// 登录页面
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.loginBackground),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 48),
              LiquidGlass(
                borderRadius: 28,
                padding: const EdgeInsets.all(32),
                backgroundColor: AppColors.glassWhiteLight,
                borderColor: AppColors.glassBorderLight,
                elevation: 8,
                sigmaX: 20,
                sigmaY: 20,
                child: Icon(
                  Icons.medical_services_outlined,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '康复陪伴助手',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '让康复之路不再孤单',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              LiquidGlass(
                borderRadius: 20,
                padding: EdgeInsets.zero,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                backgroundColor: AppColors.glassWhiteLight,
                borderColor: AppColors.glassBorderLight,
                sigmaX: 16,
                sigmaY: 16,
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textSecondaryLight,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '账号登录'),
                    Tab(text: '手机验证码'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: LiquidGlass(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  backgroundColor: AppColors.glassWhiteLight,
                  borderColor: AppColors.glassBorderLight,
                  elevation: 12,
                  sigmaX: 24,
                  sigmaY: 24,
                  child: TabBarView(
                    controller: _tabController,
                    children: const [
                      AccountLoginTab(),
                      PhoneLoginTab(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 账号密码登录
class AccountLoginTab extends StatefulWidget {
  const AccountLoginTab({super.key});

  @override
  State<AccountLoginTab> createState() => _AccountLoginTabState();
}

class _AccountLoginTabState extends State<AccountLoginTab> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final bool _obscurePassword = true;
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入账号';
    }
    if (value.length < 3) {
      return '账号至少3个字符';
    }
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(value)) {
      return '账号只能包含字母、数字和下划线';
    }
    return null;
  }

  bool _isDemoAccount(String username) {
    return RegExp(r'^demo[1-2]$').hasMatch(username) || RegExp(r'^test[1-9]$|^test10$').hasMatch(username);
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    final username = _usernameController.text.trim();
    if (_isDemoAccount(username)) {
      return null;
    }
    if (value.length < 8) {
      return '密码至少8位';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return '密码必须包含大写字母';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return '密码必须包含小写字母';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return '密码必须包含数字';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = context.read<UserProvider>();

    if (!AppConfig.useMockData) {
      final networkService = context.read<NetworkService>();
      final isConnected = await networkService.checkConnection();
      if (!isConnected) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('当前无网络连接，请检查网络设置')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    bool success;
    if (_isRegisterMode) {
      success = await userProvider.register(username, password);
    } else {
      success = await userProvider.passwordLogin(username, password);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!success) {
      final error = userProvider.error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? (_isRegisterMode ? '注册失败' : '登录失败'))),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiquidGlassTextField(
              controller: _usernameController,
              validator: _validateUsername,
              labelText: '账号',
              hintText: '请输入账号',
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 16),

            LiquidGlassTextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: _validatePassword,
              labelText: '密码',
              hintText: '请输入密码',
              keyboardType: TextInputType.visiblePassword,
            ),
            const SizedBox(height: 8),

            // 密码提示
            if (_isRegisterMode)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '密码要求：',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    Text('• 至少8位字符', style: TextStyle(fontSize: 12)),
                    Text('• 包含大小写字母', style: TextStyle(fontSize: 12)),
                    Text('• 包含数字', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            Semantics(
              label: _isRegisterMode ? '注册按钮' : '登录按钮',
              hint: _isRegisterMode ? '点击进行注册' : '点击进行登录',
              button: true,
              onTapHint: _isRegisterMode ? '注册账号' : '登录账号',
              enabled: !_isLoading,
              child: _isLoading
                  ? Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                            SizedBox(width: 8),
                            Text('正在登录...', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    )
                  : LiquidGlassButton.text(
                      text: _isRegisterMode ? '注册' : '登录',
                      onPressed: _submit,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      borderRadius: 16,
                    ),
            ),
            const SizedBox(height: 16),

            // 切换登录/注册
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isRegisterMode ? '已有账号？' : '还没有账号？',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Semantics(
                  label: _isRegisterMode ? '去登录链接' : '去注册链接',
                  hint: _isRegisterMode ? '点击跳转到登录页面' : '点击跳转到注册页面',
                  button: true,
                  onTapHint: _isRegisterMode ? '切换到登录' : '切换到注册',
                  child: TextButton(
                    onPressed: () {
                      setState(() => _isRegisterMode = !_isRegisterMode);
                    },
                    child: Text(_isRegisterMode ? '去登录' : '去注册'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 手机验证码登录
class PhoneLoginTab extends StatefulWidget {
  const PhoneLoginTab({super.key});

  @override
  State<PhoneLoginTab> createState() => _PhoneLoginTabState();
}

class _PhoneLoginTabState extends State<PhoneLoginTab> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入手机号';
    }
    if (value.length != 11) {
      return '手机号格式不正确';
    }
    if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
      return '请输入有效的手机号';
    }
    return null;
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userProvider = context.read<UserProvider>();
    final phone = _phoneController.text.trim();
    final success = await userProvider.sendSms(phone);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SmsVerifyScreen(phone: phone),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('发送验证码失败，请稍后重试')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiquidGlassTextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              validator: _validatePhone,
              labelText: '手机号',
              hintText: '请输入手机号',
            ),
            const SizedBox(height: 24),

            _isLoading
                ? Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          SizedBox(width: 8),
                          Text('发送中...', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  )
                : LiquidGlassButton.text(
                    text: '获取验证码',
                    onPressed: _sendCode,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    borderRadius: 16,
                  ),

            const SizedBox(height: 48),

            // 第三方登录预留
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey[300])),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '其他登录方式',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey[300])),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildThirdPartyButton(Icons.chat, '微信', Colors.green),
                const SizedBox(width: 32),
                _buildThirdPartyButton(Icons.music_note, '抖音', Colors.black),
                const SizedBox(width: 32),
                _buildThirdPartyButton(Icons.payment, '支付宝', Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThirdPartyButton(IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('第三方登录功能开发中')),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }
}

/// 短信验证码页面
class SmsVerifyScreen extends StatefulWidget {
  final String phone;

  const SmsVerifyScreen({super.key, required this.phone});

  @override
  State<SmsVerifyScreen> createState() => _SmsVerifyScreenState();
}

class _SmsVerifyScreenState extends State<SmsVerifyScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _countdown = 60;
  bool _countingDown = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _countingDown = true;
      _countdown = 60;
    });

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _countdown--);
      }
      return _countdown > 0;
    });
  }

  String? _validateCode(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入验证码';
    }
    if (value.length != 6) {
      return '验证码为6位数字';
    }
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userProvider = context.read<UserProvider>();
    final code = _codeController.text.trim();
    final success = await userProvider.login(widget.phone, code);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      final error = userProvider.error;
      showErrorToast(context, AppError.fromType(ErrorType.auth, message: error ?? '登录失败'));
    }
  }

  Future<void> _resendCode() async {
    if (_countingDown) return;

    final userProvider = context.read<UserProvider>();
    final success = await userProvider.sendSms(widget.phone);

    if (!mounted) return;

    if (success) {
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('验证码已发送')),
      );
    } else {
      showErrorToast(context, AppError.fromType(ErrorType.network, message: '发送验证码失败'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('验证手机号'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '验证码已发送至',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.phone,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 32),

                // 验证码输入
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  validator: _validateCode,
                  maxLength: 6,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 8,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: '请输入6位验证码',
                  ),
                ),
                const SizedBox(height: 24),

                // 登录按钮
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              ),
                              SizedBox(width: 8),
                              Text('验证中...', style: TextStyle(color: Colors.white)),
                            ],
                          )
                        : const Text('登录', style: TextStyle(color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 16),

                // 重新发送
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '没有收到验证码？',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    TextButton(
                      onPressed: _countingDown ? null : _resendCode,
                      child: Text(
                        _countingDown ? '${_countdown}s后重发' : '重新发送',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
