import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/providers/mode_provider.dart';
import 'package:rehabilitation_assistant/providers/dashboard_provider.dart';
import 'package:rehabilitation_assistant/providers/user_provider.dart';
import 'package:rehabilitation_assistant/providers/symptom_provider.dart';
import 'package:rehabilitation_assistant/providers/medication_provider.dart';
import 'package:rehabilitation_assistant/providers/task_provider.dart';
import 'package:rehabilitation_assistant/providers/surgery_provider.dart';
import 'package:rehabilitation_assistant/models/user.dart';
import 'package:rehabilitation_assistant/models/symptom.dart';
import 'package:rehabilitation_assistant/models/medication.dart';
import 'package:rehabilitation_assistant/models/task.dart';
import 'package:rehabilitation_assistant/models/surgery.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('ModeProvider', () {
    late ModeProvider modeProvider;

    setUp(() {
      modeProvider = ModeProvider();
    });

    test('initial mode is standard', () {
      expect(modeProvider.currentMode, equals(UserMode.standard));
      expect(modeProvider.isElderMode, isFalse);
    });

    test('setMode changes mode to elder', () {
      modeProvider.setMode(UserMode.elder);
      expect(modeProvider.currentMode, equals(UserMode.elder));
      expect(modeProvider.isElderMode, isTrue);
    });

    test('setMode changes mode to standard', () {
      modeProvider.setMode(UserMode.elder);
      modeProvider.setMode(UserMode.standard);
      expect(modeProvider.currentMode, equals(UserMode.standard));
      expect(modeProvider.isElderMode, isFalse);
    });

    test('initMode initializes mode correctly', () {
      modeProvider.initMode(UserMode.elder);
      expect(modeProvider.currentMode, equals(UserMode.elder));
      expect(modeProvider.isElderMode, isTrue);
    });

    test('isSpeaking returns false initially', () {
      expect(modeProvider.isSpeaking, isFalse);
    });
  });

  group('DashboardProvider', () {
    late DashboardProvider dashboardProvider;

    setUp(() {
      dashboardProvider = DashboardProvider();
    });

    test('initial state is loading false', () {
      expect(dashboardProvider.isLoading, isFalse);
      expect(dashboardProvider.isRefreshing, isFalse);
      expect(dashboardProvider.data, isNull);
      expect(dashboardProvider.error, isNull);
    });

    test('getters return default values when data is null', () {
      expect(dashboardProvider.user, isNull);
      expect(dashboardProvider.todayMedications, isEmpty);
      expect(dashboardProvider.medicationCompletedCount, equals(0));
      expect(dashboardProvider.medicationTotalCount, equals(0));
      expect(dashboardProvider.tasks, isEmpty);
      expect(dashboardProvider.taskCompletedCount, equals(0));
      expect(dashboardProvider.taskTotalCount, equals(0));
      expect(dashboardProvider.progress, isNull);
      expect(dashboardProvider.latestMedicalRecord, isNull);
    });

    test('clearError clears error message', () {
      dashboardProvider.refresh();
      dashboardProvider.clearError();
      expect(dashboardProvider.error, isNull);
    });

    test('lastRefreshTime is null initially', () {
      expect(dashboardProvider.lastRefreshTime, isNull);
    });
  });

  group('UserProvider', () {
    late UserProvider userProvider;

    setUp(() {
      userProvider = UserProvider();
    });

    test('initial state has no user', () {
      expect(userProvider.user, isNull);
      expect(userProvider.isLoggedIn, isFalse);
    });

    test('mode returns standard when user is null', () {
      expect(userProvider.mode, equals(UserMode.standard));
    });
  });

  group('SymptomProvider', () {
    late SymptomProvider symptomProvider;

    setUp(() {
      symptomProvider = SymptomProvider();
    });

    test('initial state is empty', () {
      expect(symptomProvider.symptoms, isEmpty);
      expect(symptomProvider.isLoading, isFalse);
      expect(symptomProvider.error, isNull);
    });

    test('todaySymptoms returns empty list initially', () {
      expect(symptomProvider.todaySymptoms, isEmpty);
    });
  });

  group('MedicationProvider', () {
    late MedicationProvider medicationProvider;

    setUp(() {
      medicationProvider = MedicationProvider();
    });

    test('initial state is empty', () {
      expect(medicationProvider.medications, isEmpty);
      expect(medicationProvider.todayMedications, isEmpty);
      expect(medicationProvider.completedCount, equals(0));
      expect(medicationProvider.totalCount, equals(0));
      expect(medicationProvider.isLoading, isFalse);
    });
  });

  group('TaskProvider', () {
    late TaskProvider taskProvider;

    setUp(() {
      taskProvider = TaskProvider();
    });

    test('initial state is empty', () {
      expect(taskProvider.tasks, isEmpty);
      expect(taskProvider.isLoading, isFalse);
    });

    test('pendingTasks returns empty list initially', () {
      expect(taskProvider.pendingTasks, isEmpty);
    });

    test('completedTasks returns empty list initially', () {
      expect(taskProvider.completedTasks, isEmpty);
    });

    test('totalTasks returns 0 initially', () {
      expect(taskProvider.totalTasks, equals(0));
    });

    test('pendingTaskCount returns 0 initially', () {
      expect(taskProvider.pendingTaskCount, equals(0));
    });
  });

  group('SurgeryProvider', () {
    late SurgeryProvider surgeryProvider;

    setUp(() {
      surgeryProvider = SurgeryProvider();
    });

    test('initial state is empty', () {
      expect(surgeryProvider.records, isEmpty);
      expect(surgeryProvider.isLoading, isFalse);
    });
  });

  group('Model Tests', () {
    test('User.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'phone': '13800138000',
        'nickname': '测试用户',
        'avatar_url': 'https://example.com/avatar.jpg',
        'mode': 1,
        'type': 0,
        'created_at': '2024-01-01T12:00:00Z',
      };

      final user = User.fromJson(json);

      expect(user.id, equals(1));
      expect(user.phone, equals('13800138000'));
      expect(user.nickname, equals('测试用户'));
      expect(user.avatarUrl, equals('https://example.com/avatar.jpg'));
      expect(user.mode, equals(UserMode.elder));
      expect(user.type, equals(UserType.normal));
    });

    test('SymptomRecord.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'user_id': 1,
        'symptom': '头痛',
        'description': '轻微头痛',
        'severity': 'mild',
        'frequency': 'once',
        'trigger': 'unknown',
        'occurred_at': '2024-01-01T12:00:00Z',
        'created_at': '2024-01-01T12:00:00Z',
      };

      final record = SymptomRecord.fromJson(json);

      expect(record.id, equals(1));
      expect(record.userId, equals(1));
      expect(record.symptom, equals('头痛'));
      expect(record.severity, equals(SymptomSeverity.mild));
    });

    test('Medication.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'user_id': 1,
        'name': '阿司匹林',
        'dosage': '100mg',
        'usage_type': 1,
        'frequency': '每日一次',
        'reminder_times': ['08:00'],
        'has_video': false,
        'treatment_phase': 2,
        'start_date': '2024-01-01',
        'end_date': '2024-02-01',
      };

      final medication = Medication.fromJson(json);

      expect(medication.id, equals(1));
      expect(medication.userId, equals(1));
      expect(medication.name, equals('阿司匹林'));
      expect(medication.dosage, equals('100mg'));
      expect(medication.usageType, equals(MedicationUsageType.oral));
      expect(medication.treatmentPhase, equals(TreatmentPhase.postoperative));
    });

    test('Task.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'user_id': 1,
        'title': '康复训练',
        'description': '每天半小时康复训练',
        'deadline': '2024-01-10T18:00:00Z',
        'status': 0,
        'is_overdue': false,
      };

      final task = Task.fromJson(json);

      expect(task.id, equals(1));
      expect(task.userId, equals(1));
      expect(task.title, equals('康复训练'));
      expect(task.status, equals(TaskStatus.pending));
      expect(task.isOverdue, isFalse);
    });

    test('SurgeryRecord.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'user_id': 1,
        'title': '膝关节置换手术',
        'type': 1,
        'surgery_date': '2024-01-01',
        'hospital': '三甲医院',
        'doctor': '张医生',
        'description': '手术顺利',
        'document_urls': [],
        'created_at': '2024-01-01T12:00:00Z',
      };

      final record = SurgeryRecord.fromJson(json);

      expect(record.id, equals(1));
      expect(record.userId, equals(1));
      expect(record.title, equals('膝关节置换手术'));
      expect(record.type, equals(SurgeryType.orthopedic));
      expect(record.hospital, equals('三甲医院'));
      expect(record.doctor, equals('张医生'));
    });
  });
}
