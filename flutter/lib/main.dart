import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/user_provider.dart';
import 'providers/mode_provider.dart';
import 'providers/medical_provider.dart';
import 'providers/medication_provider.dart';
import 'providers/task_provider.dart';
import 'providers/surgery_provider.dart';
import 'providers/recovery_provider.dart';
import 'providers/report_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/symptom_provider.dart';
import 'providers/backup_provider.dart';
import 'providers/medical_case_provider.dart';
import 'providers/health_data_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ModeProvider()),
        ChangeNotifierProvider(create: (_) => MedicalProvider()),
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => SurgeryProvider()),
        ChangeNotifierProvider(create: (_) => RecoveryProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => SymptomProvider()),
        ChangeNotifierProvider(create: (_) => BackupProvider()),
        ChangeNotifierProvider(create: (_) => MedicalCaseProvider()),
        ChangeNotifierProvider(create: (_) => HealthDataProvider()),
      ],
      child: const RehabilitationApp(),
    ),
  );
}
