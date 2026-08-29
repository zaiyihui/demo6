import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/models/medication.dart';

void main() {
  final surgeryDate = DateTime(2026, 8, 28);

  // 与导入 SQL 一致的氟米龙 5 步阶梯减量规则
  final taperRule = TaperRule.fromJson(const {
    'enabled': true,
    'type': 'step_down',
    'steps': [
      {
        'step': 1,
        'day_start': 1,
        'day_end': 7,
        'date_start': '2026-08-28',
        'date_end': '2026-09-03',
        'times_per_day': 4,
        'times': ['08:05', '12:35', '17:05', '21:35'],
        'label': '第1-7天',
      },
      {
        'step': 2,
        'day_start': 8,
        'day_end': 12,
        'date_start': '2026-09-04',
        'date_end': '2026-09-08',
        'times_per_day': 3,
        'times': ['08:05', '14:05', '21:35'],
        'label': '第8-12天',
      },
      {
        'step': 3,
        'day_start': 13,
        'day_end': 17,
        'date_start': '2026-09-09',
        'date_end': '2026-09-13',
        'times_per_day': 2,
        'times': ['08:05', '21:35'],
        'label': '第13-17天',
      },
      {
        'step': 4,
        'day_start': 18,
        'day_end': 22,
        'date_start': '2026-09-14',
        'date_end': '2026-09-18',
        'times_per_day': 1,
        'times': ['08:05'],
        'label': '第18-22天',
      },
      {
        'step': 5,
        'day_start': 23,
        'day_end': 999,
        'date_start': '2026-09-19',
        'date_end': '',
        'times_per_day': 0,
        'times': <String>[],
        'label': '第23天起，停药',
      },
    ],
    'critical_reminders': ['每次用前必须充分摇匀成乳白色', '严禁擅自停药'],
  });

  Medication buildMedication({TaperRule? rule}) {
    return Medication(
      id: 1,
      userId: 1,
      name: '氟米龙滴眼液',
      brand: '氟美童 0.1%',
      dosage: '1滴/眼',
      usageType: MedicationUsageType.eyeDrops,
      frequency: '阶梯减量',
      reminderTimes: const ['08:05', '12:35', '17:05', '21:35'],
      hasVideo: false,
      treatmentPhase: TreatmentPhase.postoperative,
      startDate: surgeryDate,
      endDate: DateTime(2026, 9, 18),
      eyes: 'both',
      singleUse: false,
      preservativeFree: false,
      packageType: EyeDropPackageType.bottleSuspension,
      category: 'steroid',
      action: '激素，抗炎，防止角膜回退',
      intervalMinutesBetweenDrugs: 5,
      dropOrderPriority: 2,
      taperRule: rule,
    );
  }

  group('TaperRule 边界测试', () {
    test('各阶梯边界天数取到正确步骤', () {
      expect(taperRule.getStepForDay(1)!.timesPerDay, 4);
      expect(taperRule.getStepForDay(7)!.step, 1); // 第7天仍属阶梯1
      expect(taperRule.getStepForDay(8)!.step, 2); // 第8天进入阶梯2
      expect(taperRule.getStepForDay(12)!.timesPerDay, 3);
      expect(taperRule.getStepForDay(13)!.timesPerDay, 2);
      expect(taperRule.getStepForDay(17)!.timesPerDay, 2);
      expect(taperRule.getStepForDay(18)!.timesPerDay, 1);
      expect(taperRule.getStepForDay(22)!.timesPerDay, 1);
      expect(taperRule.getStepForDay(23)!.timesPerDay, 0); // 停药
      expect(taperRule.getStepForDay(365)!.timesPerDay, 0); // 长期停药
    });

    test('规则外日期返回 null', () {
      // 若最后一步 day_end 有限，超出后应返回 null
      final limited = TaperRule(
        enabled: true,
        type: 'step_down',
        steps: const [],
        criticalReminders: const [],
      );
      expect(limited.getStepForDay(5), isNull);
    });

    test('fromJson/toJson 往返一致', () {
      final json = taperRule.toJson();
      final restored = TaperRule.fromJson(json);
      expect(restored.enabled, taperRule.enabled);
      expect(restored.steps.length, 5);
      expect(restored.steps[1].timesPerDay, 3);
      expect(restored.criticalReminders.length, 2);
    });
  });

  group('Medication 阶梯减量提醒计算', () {
    test('术后第1天返回4次', () {
      final m = buildMedication(rule: taperRule);
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 8, 28)),
        4,
      );
      expect(
        m.getTodayReminderTimes(surgeryDate, now: DateTime(2026, 8, 28)),
        const ['08:05', '12:35', '17:05', '21:35'],
      );
    });

    test('术后第10天自动降为3次', () {
      final m = buildMedication(rule: taperRule);
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 9, 6)),
        3,
      );
      expect(
        m.getTodayReminderTimes(surgeryDate, now: DateTime(2026, 9, 6)),
        const ['08:05', '14:05', '21:35'],
      );
    });

    test('术后第20天为1次，第25天为0次', () {
      final m = buildMedication(rule: taperRule);
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 9, 16)),
        1,
      );
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 9, 21)),
        0,
      );
      expect(
        m.getTodayReminderTimes(surgeryDate, now: DateTime(2026, 9, 21)),
        isEmpty,
      );
    });

    test('无规则时回退到 reminderTimes', () {
      final m = buildMedication(); // rule: null
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 9, 21)),
        4,
      );
    });

    test('规则未启用时回退到 reminderTimes', () {
      final m = buildMedication(
        rule: TaperRule(
          enabled: false,
          type: 'step_down',
          steps: taperRule.steps,
          criticalReminders: const [],
        ),
      );
      expect(
        m.getTodayTimesPerDay(surgeryDate, now: DateTime(2026, 9, 21)),
        4,
      );
    });
  });

  group('Medication JSON 解析', () {
    test('fromJson 支持滴眼类型与扩展字段', () {
      final m = Medication.fromJson({
        'id': 3,
        'user_id': 1,
        'name': '左氧氟沙星滴眼液',
        'brand': '康小清',
        'dosage': '1-2滴/眼',
        'usage_type': 4,
        'frequency': '每日4次',
        'reminder_times': ['08:00', '12:30'],
        'treatment_phase': 2,
        'start_date': '2026-08-28',
        'end_date': '2026-09-03',
        'eyes': 'both',
        'single_use': true,
        'preservative_free': true,
        'package_type': 'single_use_vial',
        'category': 'antibiotic',
        'interval_minutes_between_drugs': 5,
        'drop_order_priority': 1,
        'special_instructions': ['每次新开一支，滴完双眼即丢弃'],
      });

      expect(m.usageType, MedicationUsageType.eyeDrops);
      expect(m.usageTypeName, '滴眼');
      expect(m.packageType, EyeDropPackageType.singleUseVial);
      expect(m.singleUse, isTrue);
      expect(m.displayName, '左氧氟沙星滴眼液(康小清)');
      expect(m.specialInstructions!.first, contains('丢弃'));
    });

    test('fromJson 无品牌时 displayName 不加括号', () {
      final m = Medication.fromJson({
        'id': 4,
        'user_id': 1,
        'name': '玻璃酸钠滴眼液',
        'usage_type': 4,
      });
      expect(m.displayName, '玻璃酸钠滴眼液');
    });

    test('toJson 输出滴眼类型编码为4', () {
      final m = buildMedication(rule: taperRule);
      final json = m.toJson();
      expect(json['usage_type'], 4);
      expect(json['package_type'], 'EyeDropPackageType.bottleSuspension'
          .split('.')
          .last);
      expect((json['taper_rule'] as Map)['enabled'], isTrue);
    });

    test('isActive 边界：起止当日均有效', () {
      final m = buildMedication(rule: taperRule);
      expect(m.isActive(DateTime(2026, 8, 28)), isTrue); // 开始日
      expect(m.isActive(DateTime(2026, 9, 18)), isTrue); // 结束日
      expect(m.isActive(DateTime(2026, 9, 19)), isFalse); // 结束次日
      expect(m.isActive(DateTime(2026, 8, 27)), isFalse); // 开始前一日
    });
  });
}
