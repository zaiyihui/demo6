import 'package:flutter/foundation.dart';
import '../services/patient_guidance_service.dart';
import '../services/complication_service.dart';
import '../services/taboo_service.dart';
import '../models/complication.dart';
import '../models/medical_case.dart';

class HealthDataProvider extends ChangeNotifier {
  PatientGuidanceResult? _guidanceResult;
  bool _isLoading = true;
  List<ComplicationInfo> _smartAlerts = [];
  bool _isLoadingAlerts = false;
  Set<String> _activeSymptoms = {};
  int _relatedTabooCount = 0;

  PatientGuidanceResult? get guidanceResult => _guidanceResult;
  bool get isLoading => _isLoading;
  List<ComplicationInfo> get smartAlerts => _smartAlerts;
  bool get isLoadingAlerts => _isLoadingAlerts;
  Set<String> get activeSymptoms => _activeSymptoms;
  int get relatedTabooCount => _relatedTabooCount;

  Future<void> loadAllData(List<SurgeryHistory>? surgeryHistory, List<DiseaseHistory>? diseaseHistory, List<String>? recentSymptoms) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await PatientGuidanceService.generateGuidance(
        surgeryHistory: surgeryHistory,
        diseaseHistory: diseaseHistory,
        recentSymptoms: recentSymptoms,
      );

      _guidanceResult = result;

      await _loadSmartAlerts(surgeryHistory, diseaseHistory, recentSymptoms);

      if (recentSymptoms != null && recentSymptoms.isNotEmpty) {
        _activeSymptoms = Set.from(recentSymptoms);
        _updateRelatedTabooCount();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadSmartAlerts(List<SurgeryHistory>? surgeryHistory, List<DiseaseHistory>? diseaseHistory, List<String>? recentSymptoms) async {
    _isLoadingAlerts = true;
    notifyListeners();

    try {
      final alerts = await ComplicationService.generateSmartAlerts(
        surgeryHistory: surgeryHistory,
        diseaseHistory: diseaseHistory,
        recentSymptoms: recentSymptoms,
      );

      _smartAlerts = alerts;
      _isLoadingAlerts = false;
      notifyListeners();
    } catch (e) {
      _isLoadingAlerts = false;
      notifyListeners();
    }
  }

  void updateActiveSymptoms(Set<String> symptoms) {
    _activeSymptoms = symptoms;
    _updateRelatedTabooCount();
    notifyListeners();
  }

  void setActiveSymptoms(List<String> symptoms) {
    _activeSymptoms = Set.from(symptoms);
    _updateRelatedTabooCount();
    notifyListeners();
  }

  void addActiveSymptom(String symptom) {
    _activeSymptoms.add(symptom);
    _updateRelatedTabooCount();
    notifyListeners();
  }

  void removeActiveSymptom(String symptom) {
    _activeSymptoms.remove(symptom);
    _updateRelatedTabooCount();
    notifyListeners();
  }

  Future<void> refreshGuidance(List<SurgeryHistory>? surgeryHistory, List<DiseaseHistory>? diseaseHistory) async {
    if (_guidanceResult == null) return;

    final updatedResult = await PatientGuidanceService.generateGuidance(
      surgeryHistory: surgeryHistory,
      diseaseHistory: diseaseHistory,
      recentSymptoms: _activeSymptoms.isNotEmpty ? _activeSymptoms.toList() : null,
    );

    _guidanceResult = updatedResult;
    await _loadSmartAlerts(surgeryHistory, diseaseHistory, _activeSymptoms.isNotEmpty ? _activeSymptoms.toList() : null);
    notifyListeners();
  }

  void _updateRelatedTabooCount() {
    if (_guidanceResult == null || _activeSymptoms.isEmpty) {
      _relatedTabooCount = 0;
      return;
    }

    int count = 0;
    final taboos = _guidanceResult!.dietTaboos;

    for (final item in taboos.specificItems) {
      if (hasSymptomMatch(item)) count++;
    }

    for (final category in taboos.categories) {
      for (final item in TabooService.getItemsForCategory(category.name)) {
        if (hasSymptomMatch(item)) count++;
      }
    }

    _relatedTabooCount = count;
  }

  bool hasSymptomMatch(String tabooItem) {
    for (final symptom in _activeSymptoms) {
      if (tabooItem.contains(symptom) || symptom.contains(tabooItem)) {
        return true;
      }
    }
    return false;
  }

  void clearActiveSymptoms() {
    _activeSymptoms.clear();
    _relatedTabooCount = 0;
    notifyListeners();
  }
}