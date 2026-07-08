import 'package:flutter/foundation.dart';
import '../models/medication.dart';
import '../services/medication_service.dart';
import '../services/notification_service.dart';

class MedicationProvider with ChangeNotifier {
  final MedicationService _service = MedicationService();
  final NotificationService _notificationService = NotificationService();
  bool _notificationInitialized = false;

  List<Medication> _medications = [];
  List<Medication> _todayMedications = [];
  int _completedCount = 0;
  int _totalCount = 0;
  bool _isLoading = false;

  List<Medication> get medications => _medications;
  List<Medication> get todayMedications => _todayMedications;
  int get completedCount => _completedCount;
  int get totalCount => _totalCount;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    await _notificationService.init();
    await loadMedications();
    await loadTodayMedications();
  }

  Future<void> loadMedications() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (!_notificationInitialized) {
        await _notificationService.init();
        _notificationInitialized = true;
      }
      _medications = await _service.getList();
      await _scheduleNotifications();
    } catch (e) {
      debugPrint('加载药品列表失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTodayMedications() async {
    try {
      final result = await _service.getToday();
      _todayMedications = result.medications;
      _completedCount = result.completedCount;
      _totalCount = result.totalCount;
      notifyListeners();
    } catch (e) {
      debugPrint('加载今日用药失败: $e');
    }
  }

  Future<void> _scheduleNotifications() async {
    final schedules = <MedicationSchedule>[];
    for (final med in _medications) {
      for (int i = 0; i < med.reminderTimes.length; i++) {
        final timeStr = med.reminderTimes[i];
        final timeParts = timeStr.split(':');
        if (timeParts.length == 2) {
          final hour = int.tryParse(timeParts[0]) ?? 8;
          final minute = int.tryParse(timeParts[1]) ?? 0;
          final now = DateTime.now();
          schedules.add(MedicationSchedule(
            id: med.id * 100 + i,
            medicationName: med.name,
            time: DateTime(now.year, now.month, now.day, hour, minute),
            payload: 'medication:${med.id}',
            daily: true,
          ));
        }
      }
    }

    await _notificationService.rescheduleMedicationReminders(schedules);
  }

  Future<int?> addMedication(Medication medication) async {
    final id = await _service.create(medication);
    if (id != null) {
      await loadMedications();
      await loadTodayMedications();
    }
    return id;
  }

  Future<bool> updateMedication(int id, Map<String, dynamic> data) async {
    final success = await _service.update(id, data);
    if (success) {
      await loadMedications();
      await loadTodayMedications();
    }
    return success;
  }

  Future<bool> deleteMedication(int id) async {
    final success = await _service.delete(id);
    if (success) {
      for (int i = 0; i < 100; i++) {
        _notificationService.cancelNotification(id * 100 + i);
      }
      await loadMedications();
      await loadTodayMedications();
    }
    return success;
  }

  Future<bool> takeMedication(int id) async {
    final success = await _service.take(id);
    if (success) {
      await loadTodayMedications();
    }
    return success;
  }
}
