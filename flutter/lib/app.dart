import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/user_provider.dart';
import 'providers/mode_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/record/record_screen.dart';
import 'screens/voice/voice_interaction_screen.dart';
import 'screens/help/emergency_help_screen.dart';
import 'screens/profile/patient_archive_screen.dart';

/// 康复陪伴助手应用
class RehabilitationApp extends StatefulWidget {
  const RehabilitationApp({super.key});

  @override
  State<RehabilitationApp> createState() => _RehabilitationAppState();
}

class _RehabilitationAppState extends State<RehabilitationApp> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // 使用 addPostFrameCallback 延迟初始化，避免在 build 过程中调用 notifyListeners()
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  Future<void> _init() async {
    final userProvider = context.read<UserProvider>();
    await userProvider.init();

    // 初始化模式
    if (userProvider.user != null) {
      context.read<ModeProvider>().initMode(userProvider.user!.mode);
    }

    if (mounted) {
      setState(() {
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, ModeProvider>(
      builder: (context, userProvider, modeProvider, _) {
        return MaterialApp(
          title: '康复陪伴助手',
          debugShowCheckedModeBanner: false,
          theme: modeProvider.isElderMode
              ? AppTheme.elderTheme
              : AppTheme.standardTheme,
          home: _buildHome(userProvider),
          routes: {
            '/record': (context) => const RecordScreen(),
            '/voice': (context) => const VoiceInteractionScreen(),
            '/help': (context) => const EmergencyHelpScreen(),
            '/archive': (context) => const PatientArchiveScreen(),
          },
        );
      },
    );
  }

  Widget _buildHome(UserProvider userProvider) {
    if (!_initialized || userProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!userProvider.isLoggedIn) {
      return const LoginScreen();
    }

    return const HomeScreen();
  }
}
