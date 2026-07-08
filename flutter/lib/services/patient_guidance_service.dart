import '../models/medical_case.dart';
import '../models/rehabilitation_info.dart';
import '../models/complication.dart';
import './complication_service.dart';
import './taboo_service.dart';

class PatientGuidanceService {
  static Future<PatientGuidanceResult> generateGuidance({
    required List<SurgeryHistory>? surgeryHistory,
    required List<DiseaseHistory>? diseaseHistory,
    List<String>? recentSymptoms,
  }) async {
    final guidance = PatientGuidanceResult();

    if (surgeryHistory != null && surgeryHistory.isNotEmpty) {
      for (final surgery in surgeryHistory) {
        final surgeryGuidance = await _generateSurgeryGuidance(surgery);
        guidance.surgeryGuidance.add(surgeryGuidance);
      }
    }

    if (diseaseHistory != null && diseaseHistory.isNotEmpty) {
      for (final disease in diseaseHistory.where((d) => d.isActive)) {
        final diseaseGuidance = await _generateDiseaseGuidance(disease);
        guidance.diseaseGuidance.add(diseaseGuidance);
      }
    }

    final tabooResult = await TabooService.getTaboosFromMedicalRecord();
    guidance.dietTaboos = tabooResult;

    if (recentSymptoms != null && recentSymptoms.isNotEmpty) {
      for (final symptom in recentSymptoms) {
        final symptomGuide = await _generateSymptomGuide(symptom);
        guidance.symptomGuides.add(symptomGuide);
      }
    }

    final rehabTips = _generateRehabilitationTips(surgeryHistory, diseaseHistory);
    guidance.rehabilitationTips.addAll(rehabTips);

    guidance.overallRiskLevel = _calculateOverallRisk(guidance);
    guidance.lastUpdated = DateTime.now();

    return guidance;
  }

  static Future<SurgeryGuidance> _generateSurgeryGuidance(SurgeryHistory surgery) async {
    final surgeryDateStr = surgery.surgeryDate ?? DateTime.now().toIso8601String().split('T').first;
    final daysSinceSurgery = DateTime.now().difference(DateTime.parse(surgeryDateStr)).inDays;

    final surgeryDisease = ComplicationService.diseases.firstWhere(
      (d) => d.name == surgery.surgeryName ||
             surgery.surgeryName.contains(d.name) ||
             d.name.contains(surgery.surgeryName),
      orElse: () => Disease(id: '', name: '', icon: '', description: ''),
    );

    List<ComplicationInfo> complications = [];
    if (surgeryDisease.id.isNotEmpty) {
      complications = await ComplicationService.getComplications(surgeryDisease.id);
    }

    final relevantComplications = complications.where((comp) {
      return ComplicationService.isInRiskWindow(daysSinceSurgery, comp.onsetTime);
    }).toList();

    final symptomsToWatch = <String>{};
    final precautions = <String>{};

    for (final comp in relevantComplications) {
      symptomsToWatch.addAll(comp.clinicalManifestations);
      precautions.addAll(comp.preventiveMeasures);
    }

    String recoveryPhase = _determineRecoveryPhase(daysSinceSurgery);

    return SurgeryGuidance(
      surgeryName: surgery.surgeryName,
      surgeryDate: surgeryDateStr,
      daysSinceSurgery: daysSinceSurgery,
      recoveryPhase: recoveryPhase,
      recoveryPhaseDescription: _getRecoveryPhaseDescription(recoveryPhase),
      complications: relevantComplications,
      symptomsToWatch: symptomsToWatch.toList(),
      precautions: precautions.toList(),
    );
  }

  static Future<DiseaseGuidance> _generateDiseaseGuidance(DiseaseHistory disease) async {
    final complications = await ComplicationService.getDiseaseRelatedComplications(disease.diseaseName);

    final symptomsToWatch = <String>{};
    final precautions = <String>{};

    for (final comp in complications) {
      symptomsToWatch.addAll(comp.clinicalManifestations);
      precautions.addAll(comp.preventiveMeasures);
    }

    return DiseaseGuidance(
      diseaseName: disease.diseaseName,
      diseaseType: disease.diseaseType,
      diseaseTypeLabel: disease.diseaseType.label,
      diagnosisDate: disease.diagnosisDate ?? '未知',
      isActive: disease.isActive,
      treatmentPlan: disease.treatmentPlan,
      complications: complications,
      symptomsToWatch: symptomsToWatch.toList(),
      precautions: precautions.toList(),
    );
  }

  static Future<SymptomGuide> _generateSymptomGuide(String symptom) async {
    final recommendations = ComplicationService.getSymptomRecommendations(symptom);

    return SymptomGuide(
      symptom: symptom,
      recommendations: recommendations,
      relatedComplications: await ComplicationService.findComplicationsBySymptom(symptom),
    );
  }

  static List<DailyRehabilitationInfo> _generateRehabilitationTips(
    List<SurgeryHistory>? surgeryHistory,
    List<DiseaseHistory>? diseaseHistory,
  ) {
    final tips = <DailyRehabilitationInfo>[];

    if (surgeryHistory != null && surgeryHistory.isNotEmpty) {
      final surgery = surgeryHistory.first;
      final surgeryDateStr = surgery.surgeryDate ?? DateTime.now().toIso8601String().split('T').first;
      final daysSinceSurgery = DateTime.now().difference(DateTime.parse(surgeryDateStr)).inDays;

      if (daysSinceSurgery <= 3) {
        tips.add(DailyRehabilitationInfo(
          id: 100,
          title: '术后早期注意事项',
          content: '术后前3天是恢复的关键期，请务必卧床休息，避免剧烈活动。如有任何不适，请立即告知医护人员。',
          category: 'recovery',
          publishedAt: DateTime.now(),
        ));
      } else if (daysSinceSurgery <= 7) {
        tips.add(DailyRehabilitationInfo(
          id: 101,
          title: '术后一周康复要点',
          content: '术后1周可以开始进行轻度的康复训练，但要注意循序渐进。保持伤口清洁干燥，观察体温变化。',
          category: 'exercise',
          publishedAt: DateTime.now(),
        ));
      } else if (daysSinceSurgery <= 30) {
        tips.add(DailyRehabilitationInfo(
          id: 102,
          title: '术后恢复期指导',
          content: '术后1个月内逐渐增加活动量，但仍需避免重体力劳动。坚持康复训练，注意饮食营养均衡。',
          category: 'recovery',
          publishedAt: DateTime.now(),
        ));
      }
    }

    if (diseaseHistory != null) {
      final hasCardiovascular = diseaseHistory.any(
          (d) => d.diseaseType == DiseaseType.cardiovascular);
      if (hasCardiovascular) {
        tips.add(DailyRehabilitationInfo(
          id: 103,
          title: '心血管疾病日常护理',
          content: '请保持情绪稳定，避免情绪大起大落。按时服药，定期监测血压、心率变化。',
          category: 'care',
          publishedAt: DateTime.now(),
        ));
      }

      final hasDiabetes = diseaseHistory.any(
          (d) => d.diseaseType == DiseaseType.endocrine && d.diseaseName.contains('糖'));
      if (hasDiabetes) {
        tips.add(DailyRehabilitationInfo(
          id: 104,
          title: '糖尿病饮食指导',
          content: '控制总热量摄入，多吃蔬菜，适量摄入优质蛋白质。定时定量进餐，避免高糖食物。',
          category: 'diet',
          publishedAt: DateTime.now(),
        ));
      }
    }

    return tips;
  }

  static RiskLevel _calculateOverallRisk(PatientGuidanceResult guidance) {
    int highRiskCount = 0;
    int mediumRiskCount = 0;

    for (final surgery in guidance.surgeryGuidance) {
      for (final comp in surgery.complications) {
        if (comp.riskLevel == RiskLevel.high) highRiskCount++;
        if (comp.riskLevel == RiskLevel.medium) mediumRiskCount++;
      }
    }

    for (final disease in guidance.diseaseGuidance) {
      for (final comp in disease.complications) {
        if (comp.riskLevel == RiskLevel.high) highRiskCount++;
        if (comp.riskLevel == RiskLevel.medium) mediumRiskCount++;
      }
    }

    if (highRiskCount >= 2) return RiskLevel.high;
    if (highRiskCount >= 1) return RiskLevel.medium;
    if (mediumRiskCount >= 2) return RiskLevel.medium;
    return RiskLevel.low;
  }

  static String _determineRecoveryPhase(int daysSinceSurgery) {
    if (daysSinceSurgery <= 3) return '急性期';
    if (daysSinceSurgery <= 7) return '早期恢复期';
    if (daysSinceSurgery <= 30) return '中期恢复期';
    if (daysSinceSurgery <= 90) return '后期恢复期';
    return '康复期';
  }

  static String _getRecoveryPhaseDescription(String phase) {
    switch (phase) {
      case '急性期':
        return '术后0-3天，身体处于应激状态，需要密切观察生命体征';
      case '早期恢复期':
        return '术后4-7天，可以开始进行轻度活动和康复训练';
      case '中期恢复期':
        return '术后8-30天，逐渐增加活动量，注意伤口愈合情况';
      case '后期恢复期':
        return '术后31-90天，全面康复训练，准备回归正常生活';
      case '康复期':
        return '术后90天以上，基本恢复正常，但仍需定期复查';
      default:
        return '';
    }
  }
}

class PatientGuidanceResult {
  List<SurgeryGuidance> surgeryGuidance = [];
  List<DiseaseGuidance> diseaseGuidance = [];
  List<SymptomGuide> symptomGuides = [];
  List<DailyRehabilitationInfo> rehabilitationTips = [];
  late TabooResult dietTaboos;
  RiskLevel overallRiskLevel = RiskLevel.low;
  DateTime? lastUpdated;

  bool get hasSurgeryGuidance => surgeryGuidance.isNotEmpty;
  bool get hasDiseaseGuidance => diseaseGuidance.isNotEmpty;
  bool get hasSymptomGuides => symptomGuides.isNotEmpty;
}

class SurgeryGuidance {
  final String surgeryName;
  final String surgeryDate;
  final int daysSinceSurgery;
  final String recoveryPhase;
  final String recoveryPhaseDescription;
  final List<ComplicationInfo> complications;
  final List<String> symptomsToWatch;
  final List<String> precautions;

  SurgeryGuidance({
    required this.surgeryName,
    required this.surgeryDate,
    required this.daysSinceSurgery,
    required this.recoveryPhase,
    required this.recoveryPhaseDescription,
    required this.complications,
    required this.symptomsToWatch,
    required this.precautions,
  });
}

class DiseaseGuidance {
  final String diseaseName;
  final DiseaseType diseaseType;
  final String diseaseTypeLabel;
  final String diagnosisDate;
  final bool isActive;
  final String? treatmentPlan;
  final List<ComplicationInfo> complications;
  final List<String> symptomsToWatch;
  final List<String> precautions;

  DiseaseGuidance({
    required this.diseaseName,
    required this.diseaseType,
    required this.diseaseTypeLabel,
    required this.diagnosisDate,
    required this.isActive,
    this.treatmentPlan,
    required this.complications,
    required this.symptomsToWatch,
    required this.precautions,
  });
}

class SymptomGuide {
  final String symptom;
  final List<String> recommendations;
  final List<ComplicationInfo> relatedComplications;

  SymptomGuide({
    required this.symptom,
    required this.recommendations,
    required this.relatedComplications,
  });
}