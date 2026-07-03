import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../config/theme.dart';
import '../../utils/error_handler.dart';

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
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 48),
              // Logo和标题
              LiquidGlass(
                borderRadius: 24,
                blur: 20,
                padding: const EdgeInsets.all(24),
                backgroundColor: const Color.fromRGBO(255, 255, 255, 0.6),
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
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '让康复之路不再孤单',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // 登录方式切换
              LiquidGlass(
                borderRadius: 16,
                blur: 16,
                padding: EdgeInsets.zero,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                backgroundColor: const Color.fromRGBO(255, 255, 255, 0.7),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey[700],
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '账号登录'),
                    Tab(text: '手机验证码'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tab内容
              Expanded(
                child: LiquidGlass(
                  borderRadius: 24,
                  blur: 20,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  backgroundColor: const Color.fromRGBO(255, 255, 255, 0.8),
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
  bool _obscurePassword = true;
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

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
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

    setState(() => _isLoading = true);

    bool success;
    if (_isRegisterMode) {
      success = await context.read<UserProvider>().register(
            _usernameController.text.trim(),
            _passwordController.text,
          );
    } else {
      success = await context.read<UserProvider>().passwordLogin(
            _usernameController.text.trim(),
            _passwordController.text,
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!success) {
      final error = context.read<UserProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? (_isRegisterMode ? '注册失败' : '登录失败'))),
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
            // 账号输入
            TextFormField(
              controller: _usernameController,
              validator: _validateUsername,
              decoration: const InputDecoration(
                labelText: '账号',
                hintText: '请输入账号',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),

            // 密码输入
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: _validatePassword,
              decoration: InputDecoration(
                labelText: '密码',
                hintText: '请输入密码',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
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

            // 登录/注册按钮
            Semantics(
              label: _isRegisterMode ? '注册按钮' : '登录按钮',
              hint: _isRegisterMode ? '点击进行注册' : '点击进行登录',
              button: true,
              onTapHint: _isRegisterMode ? '注册账号' : '登录账号',
              enabled: !_isLoading,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isRegisterMode ? '注册' : '登录'),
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

    final success = await context
        .read<UserProvider>()
        .sendSms(_phoneController.text.trim());

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SmsVerifyScreen(phone: _phoneController.text.trim()),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('发送验证码失败，请稍后重试')),
        );
      }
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
            // 手机号输入
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              validator: _validatePhone,
              decoration: const InputDecoration(
                labelText: '手机号',
                hintText: '请输入手机号',
                prefixIcon: Icon(Icons.phone_android),
              ),
            ),
            const SizedBox(height: 24),

            // 发送验证码按钮
            ElevatedButton(
              onPressed: _isLoading ? null : _sendCode,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('获取验证码'),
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

    final success = await context
        .read<UserProvider>()
        .login(widget.phone, _codeController.text.trim());

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
      } else {
        final error = context.read<UserProvider>().error;
        showErrorToast(context, AppError.fromType(ErrorType.auth, message: error ?? '登录失败'));
      }
    }
  }

  Future<void> _resendCode() async {
    if (_countingDown) return;

    final success = await context
        .read<UserProvider>()
        .sendSms(widget.phone);

    if (mounted && success) {
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('验证码已发送')),
      );
    } else if (mounted) {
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
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('登录'),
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
