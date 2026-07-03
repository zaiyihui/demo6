import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rehabilitation_assistant/app.dart';
import 'package:rehabilitation_assistant/providers/user_provider.dart';
import 'package:rehabilitation_assistant/providers/mode_provider.dart';
import 'package:rehabilitation_assistant/providers/medical_provider.dart';
import 'package:rehabilitation_assistant/providers/medication_provider.dart';
import 'package:rehabilitation_assistant/providers/task_provider.dart';
import 'package:rehabilitation_assistant/providers/surgery_provider.dart';
import 'package:rehabilitation_assistant/providers/recovery_provider.dart';
import 'package:rehabilitation_assistant/providers/report_provider.dart';
import 'package:rehabilitation_assistant/providers/dashboard_provider.dart';

void main() {
  testWidgets('App starts and shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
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
        ],
        child: const RehabilitationApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('康复陪伴助手'), findsOneWidget);
  });
}
