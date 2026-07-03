import 'task.dart';

/// 任务类型枚举
enum TaskType {
  medication,  // 用药任务
  custom,     // 自定义任务
  followup,   // 复查任务
}

/// 药物服药时间点
enum MedicationTimePoint {
  morning,   // 早上
  noon,      // 中午
  afternoon, // 下午
  evening,   // 晚上
  bedtime,   // 睡前
}

/// 用药任务关联模型
class MedicationTask {
  final int id;
  final int medicationId;
  final String medicationName;
  final String dosage;
  final DateTime scheduledTime;
  final MedicationTimePoint timePoint;
  final TaskType taskType;
  final bool isCompleted;
  final DateTime? completedAt;

  MedicationTask({
    required this.id,
    required this.medicationId,
    required this.medicationName,
    required this.dosage,
    required this.scheduledTime,
    required this.timePoint,
    required this.taskType,
    required this.isCompleted,
    this.completedAt,
  });

  /// 获取时间点描述
  String get timePointLabel {
    switch (timePoint) {
      case MedicationTimePoint.morning:
        return '早上';
      case MedicationTimePoint.noon:
        return '中午';
      case MedicationTimePoint.afternoon:
        return '下午';
      case MedicationTimePoint.evening:
        return '晚上';
      case MedicationTimePoint.bedtime:
        return '睡前';
    }
  }

  /// 转换为任务标题
  String get taskTitle {
    return '$medicationName $dosage';
  }

  /// 转换为任务描述
  String get taskDescription {
    return '时间: $timePointLabel ${scheduledTime.hour}:${scheduledTime.minute.toString().padLeft(2, '0')}';
  }
}

/// 治疗阶段配置
class TreatmentPhaseConfig {
  final String name;
  final int startDay;
  final int endDay;
  final List<MedicationSchedule> medications;

  const TreatmentPhaseConfig({
    required this.name,
    required this.startDay,
    required this.endDay,
    required this.medications,
  });

  /// 根据术后天数获取当前阶段
  static TreatmentPhaseConfig? getPhaseByDay(int days) {
    for (final phase in treatmentPhases) {
      if (days >= phase.startDay && days <= phase.endDay) {
        return phase;
      }
    }
    return null;
  }

  /// 治疗阶段配置
  static const List<TreatmentPhaseConfig> treatmentPhases = [
    // 术后急性期 (术后1-3天)
    TreatmentPhaseConfig(
      name: '术后急性期',
      startDay: 1,
      endDay: 3,
      medications: [
        MedicationSchedule(name: '头孢类抗生素', dosage: '1g', times: [MedicationTimePoint.morning, MedicationTimePoint.evening]),
        MedicationSchedule(name: '布洛芬', dosage: '0.3g', times: [MedicationTimePoint.morning, MedicationTimePoint.evening]),
        MedicationSchedule(name: '奥美拉唑', dosage: '20mg', times: [MedicationTimePoint.morning]),
      ],
    ),
    // 恢复期 (术后4-14天)
    TreatmentPhaseConfig(
      name: '恢复期',
      startDay: 4,
      endDay: 14,
      medications: [
        MedicationSchedule(name: '阿莫西林', dosage: '0.5g', times: [MedicationTimePoint.morning, MedicationTimePoint.noon, MedicationTimePoint.evening]),
        MedicationSchedule(name: '塞来昔布', dosage: '0.2g', times: [MedicationTimePoint.morning, MedicationTimePoint.evening]),
        MedicationSchedule(name: '维生素C', dosage: '0.1g', times: [MedicationTimePoint.morning, MedicationTimePoint.noon, MedicationTimePoint.evening]),
      ],
    ),
    // 康复期 (术后15-90天)
    TreatmentPhaseConfig(
      name: '康复期',
      startDay: 15,
      endDay: 90,
      medications: [
        MedicationSchedule(name: '钙片', dosage: '600mg', times: [MedicationTimePoint.morning, MedicationTimePoint.evening]),
        MedicationSchedule(name: '维生素D3', dosage: '400IU', times: [MedicationTimePoint.morning]),
        MedicationSchedule(name: '甲钴胺', dosage: '0.5mg', times: [MedicationTimePoint.morning, MedicationTimePoint.noon, MedicationTimePoint.evening]),
      ],
    ),
    // 维持期 (术后3个月后)
    TreatmentPhaseConfig(
      name: '维持期',
      startDay: 91,
      endDay: 999,
      medications: [
        MedicationSchedule(name: '复合维生素', dosage: '1片', times: [MedicationTimePoint.morning]),
        MedicationSchedule(name: '深海鱼油', dosage: '1000mg', times: [MedicationTimePoint.morning, MedicationTimePoint.evening]),
      ],
    ),
  ];
}

/// 药物服药计划
class MedicationSchedule {
  final String name;
  final String dosage;
  final List<MedicationTimePoint> times;

  const MedicationSchedule({
    required this.name,
    required this.dosage,
    required this.times,
  });
}

/// 任务生成规则
class TaskGenerationRule {
  /// 根据治疗阶段自动生成用药任务
  static List<Task> generateMedicationTasks({
    required int userId,
    required int postSurgeryDay,
    DateTime? fromDate,
  }) {
    final tasks = <Task>[];
    final phase = TreatmentPhaseConfig.getPhaseByDay(postSurgeryDay);

    if (phase == null) return tasks;

    final baseDate = fromDate ?? DateTime.now();
    final today = DateTime(baseDate.year, baseDate.month, baseDate.day);

    for (final med in phase.medications) {
      for (final timePoint in med.times) {
        final scheduledTime = _getTimeForTimePoint(today, timePoint);
        tasks.add(Task(
          id: 0,
          userId: userId,
          title: '${med.name} ${med.dosage}',
          description: '治疗阶段: ${phase.name}\n服药时间: ${_getTimePointLabel(timePoint)}',
          deadline: scheduledTime,
          status: TaskStatus.pending,
          isOverdue: scheduledTime.isBefore(DateTime.now()),
        ));
      }
    }

    return tasks;
  }

  static DateTime _getTimeForTimePoint(DateTime date, MedicationTimePoint timePoint) {
    switch (timePoint) {
      case MedicationTimePoint.morning:
        return DateTime(date.year, date.month, date.day, 8, 0);
      case MedicationTimePoint.noon:
        return DateTime(date.year, date.month, date.day, 12, 0);
      case MedicationTimePoint.afternoon:
        return DateTime(date.year, date.month, date.day, 15, 0);
      case MedicationTimePoint.evening:
        return DateTime(date.year, date.month, date.day, 18, 0);
      case MedicationTimePoint.bedtime:
        return DateTime(date.year, date.month, date.day, 21, 0);
    }
  }

  static String _getTimePointLabel(MedicationTimePoint timePoint) {
    switch (timePoint) {
      case MedicationTimePoint.morning:
        return '早上8:00';
      case MedicationTimePoint.noon:
        return '中午12:00';
      case MedicationTimePoint.afternoon:
        return '下午15:00';
      case MedicationTimePoint.evening:
        return '晚上18:00';
      case MedicationTimePoint.bedtime:
        return '睡前21:00';
    }
  }
}
