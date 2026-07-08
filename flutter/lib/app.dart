import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/user_provider.dart';
import 'providers/mode_provider.dart';
import 'services/network_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/record/record_screen.dart';
import 'screens/voice/voice_interaction_screen.dart';
import 'screens/help/emergency_help_screen.dart';
import 'screens/profile/patient_archive_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/profile/history_screen.dart';
import 'screens/medication/medication_list_screen.dart';
import 'screens/medication/add_medication_screen.dart';
import 'screens/medication/medication_detail_screen.dart';
import 'screens/family/family_list_screen.dart';
import 'screens/family/add_family_screen.dart';
import 'screens/task/task_list_screen.dart';
import 'screens/task/add_task_screen.dart';
import 'screens/medical/upload_screen.dart';
import 'screens/medical/medical_list_screen.dart';
import 'screens/medical/medical_detail_screen.dart';
import 'screens/medical_case/medical_case_center_screen.dart';
import 'widgets/network_status_bar.dart';
import 'widgets/error_boundary.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  Future<void> _init() async {
    final userProvider = context.read<UserProvider>();
    final modeProvider = context.read<ModeProvider>();
    await userProvider.init();

    if (mounted) {
      if (userProvider.user != null) {
        modeProvider.initMode(userProvider.user!.mode);
      }

      setState(() {
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NetworkService()),
      ],
      child: Consumer3<UserProvider, ModeProvider, NetworkService>(
        builder: (context, userProvider, modeProvider, networkService, _) {
          return MaterialApp(
            title: '康复陪伴助手',
            debugShowCheckedModeBanner: false,
            theme: modeProvider.isElderMode ? AppTheme.elderTheme : AppTheme.standardTheme,
            home: _buildHome(userProvider),
            routes: {
              '/record': (context) => const RecordScreen(),
              '/voice': (context) => const VoiceInteractionScreen(),
              '/help': (context) => const EmergencyHelpScreen(),
              '/archive': (context) => const PatientArchiveScreen(),
              '/medications': (context) => const MedicationListScreen(),
              '/medications/add': (context) => const AddMedicationScreen(),
              '/medications/detail': (context) => const MedicationDetailScreen(),
              '/family': (context) => const FamilyListScreen(),
              '/family/add': (context) => const AddFamilyScreen(),
              '/task': (context) => const TaskListScreen(),
              '/task/add': (context) => const AddTaskScreen(),
              '/medical/upload': (context) => const UploadScreen(type: 'image'),
              '/medical/list': (context) => const MedicalListScreen(),
              '/medical/detail': (context) => const MedicalDetailScreen(recordId: 0),
              '/settings': (context) => const SettingsScreen(),
              '/history': (context) => const HistoryScreen(),
              '/medical-case': (context) => const MedicalCaseCenterScreen(),
            },
            builder: (context, child) {
              return ErrorBoundary(
                child: Column(
                  children: [
                    const NetworkStatusBar(),
                    Expanded(child: child ?? const SizedBox.shrink()),
                  ],
                ),
              );
            },
          );
        },
      ),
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
