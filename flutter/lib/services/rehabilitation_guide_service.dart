import 'package:flutter/material.dart';

class RehabilitationGuideService {
  static final Map<String, SurgeryGuide> _surgeryGuides = {
    '耳部手术': SurgeryGuide(
      surgeryType: '耳部手术',
      icon: '👂',
      color: const Color(0xFF4FC3F7),
      phases: [
        RecoveryPhase(
          name: '术后1-3天',
          description: '术后初期，重点是伤口护理和休息',
          duration: '第1-3天',
          items: [
            GuideItem(
              title: '卧床休息',
              description: '保持半卧位，避免头部剧烈活动',
              icon: '🛏️',
              importance: Importance.high,
            ),
            GuideItem(
              title: '伤口护理',
              description: '保持耳部敷料干燥清洁，避免沾水',
              icon: '🩹',
              importance: Importance.high,
            ),
            GuideItem(
              title: '饮食调理',
              description: '流质或半流质饮食，避免咀嚼硬物',
              icon: '🥣',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '疼痛管理',
              description: '遵医嘱服用止痛药，记录疼痛程度',
              icon: '💊',
              importance: Importance.medium,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后4-7天',
          description: '逐渐恢复，开始进行简单活动',
          duration: '第4-7天',
          items: [
            GuideItem(
              title: '下床活动',
              description: '在家人陪伴下缓慢下床活动，避免头晕',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '拆线准备',
              description: '观察伤口愈合情况，准备拆线',
              icon: '🏥',
              importance: Importance.high,
            ),
            GuideItem(
              title: '耳部清洁',
              description: '用棉签轻轻清洁外耳道，勿深入',
              icon: '🧹',
              importance: Importance.low,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后2-4周',
          description: '恢复期，逐步恢复正常生活',
          duration: '第2-4周',
          items: [
            GuideItem(
              title: '洗头洗澡',
              description: '拆线后3天可洗头，避免水进入耳道',
              icon: '🚿',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '避免噪音',
              description: '远离嘈杂环境，保护听力',
              icon: '🔇',
              importance: Importance.high,
            ),
            GuideItem(
              title: '定期复查',
              description: '按医嘱时间复查，评估恢复情况',
              icon: '📅',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后1-3个月',
          description: '康复后期，恢复正常生活和工作',
          duration: '第1-3个月',
          items: [
            GuideItem(
              title: '恢复工作',
              description: '根据身体情况逐步恢复工作',
              icon: '💼',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '听力训练',
              description: '进行简单的听力康复训练',
              icon: '🎧',
              importance: Importance.low,
            ),
            GuideItem(
              title: '运动锻炼',
              description: '避免剧烈运动，选择散步等温和运动',
              icon: '🏃',
              importance: Importance.medium,
            ),
          ],
        ),
      ],
      precautions: [
        '避免用力擤鼻涕',
        '不要自行挖耳朵',
        '避免坐飞机（气压变化影响耳部）',
        '出现头晕、恶心及时就医',
      ],
      complications: [
        '感染',
        '出血',
        '耳鸣',
        '眩晕',
      ],
    ),
    '肾脏手术': SurgeryGuide(
      surgeryType: '肾脏手术',
      icon: '🫘',
      color: const Color(0xFF8BC34A),
      phases: [
        RecoveryPhase(
          name: '术后1-3天',
          description: '术后初期，密切观察生命体征',
          duration: '第1-3天',
          items: [
            GuideItem(
              title: '卧床休息',
              description: '绝对卧床，避免翻身过猛',
              icon: '🛏️',
              importance: Importance.high,
            ),
            GuideItem(
              title: '饮食管理',
              description: '禁食或流质饮食，观察排气情况',
              icon: '🥣',
              importance: Importance.high,
            ),
            GuideItem(
              title: '引流管护理',
              description: '保持引流管通畅，记录引流量',
              icon: '🩸',
              importance: Importance.high,
            ),
            GuideItem(
              title: '疼痛管理',
              description: '遵医嘱使用止痛药',
              icon: '💊',
              importance: Importance.medium,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后4-7天',
          description: '逐渐恢复饮食和活动',
          duration: '第4-7天',
          items: [
            GuideItem(
              title: '饮食过渡',
              description: '从流质过渡到半流质，少量多餐',
              icon: '🍲',
              importance: Importance.high,
            ),
            GuideItem(
              title: '下床活动',
              description: '在家人搀扶下床边活动',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '拔除引流管',
              description: '根据引流情况拔除引流管',
              icon: '🏥',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后2-4周',
          description: '恢复期，注意饮食和休息',
          duration: '第2-4周',
          items: [
            GuideItem(
              title: '清淡饮食',
              description: '低盐低脂饮食，控制蛋白质摄入',
              icon: '🥗',
              importance: Importance.high,
            ),
            GuideItem(
              title: '伤口护理',
              description: '保持伤口清洁干燥',
              icon: '🩹',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '复查',
              description: '术后1周、2周复查血常规和肾功能',
              icon: '📅',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后1-3个月',
          description: '康复后期，逐渐恢复正常生活',
          duration: '第1-3个月',
          items: [
            GuideItem(
              title: '恢复工作',
              description: '根据身体情况逐步恢复工作',
              icon: '💼',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '避免劳累',
              description: '保证充足睡眠，避免熬夜',
              icon: '😴',
              importance: Importance.high,
            ),
            GuideItem(
              title: '定期随访',
              description: '术后1个月、3个月、6个月复查',
              icon: '📅',
              importance: Importance.high,
            ),
          ],
        ),
      ],
      precautions: [
        '避免使用肾毒性药物',
        '控制饮水量',
        '避免剧烈运动',
        '监测血压',
      ],
      complications: [
        '出血',
        '感染',
        '肾功能不全',
        '尿瘘',
      ],
    ),
    '心脏手术': SurgeryGuide(
      surgeryType: '心脏手术',
      icon: '❤️',
      color: const Color(0xFFFF5252),
      phases: [
        RecoveryPhase(
          name: '术后1-3天',
          description: '重症监护期，密切监测生命体征',
          duration: '第1-3天',
          items: [
            GuideItem(
              title: '监护治疗',
              description: '在ICU接受监护，监测心率、血压',
              icon: '🏥',
              importance: Importance.high,
            ),
            GuideItem(
              title: '呼吸机支持',
              description: '可能需要呼吸机辅助呼吸',
              icon: '💨',
              importance: Importance.high,
            ),
            GuideItem(
              title: '镇静镇痛',
              description: '使用镇静药物，减轻疼痛和焦虑',
              icon: '💊',
              importance: Importance.high,
            ),
            GuideItem(
              title: '液体管理',
              description: '严格控制输液量和速度',
              icon: '💧',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后4-7天',
          description: '普通病房恢复期',
          duration: '第4-7天',
          items: [
            GuideItem(
              title: '脱离呼吸机',
              description: '逐渐脱机，练习自主呼吸',
              icon: '🫁',
              importance: Importance.high,
            ),
            GuideItem(
              title: '早期活动',
              description: '在床上进行肢体活动',
              icon: '🦵',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '饮食恢复',
              description: '从流质饮食开始，少量多餐',
              icon: '🥣',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '伤口护理',
              description: '观察胸部伤口有无渗血',
              icon: '🩹',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后2-4周',
          description: '出院后居家康复期',
          duration: '第2-4周',
          items: [
            GuideItem(
              title: '规律服药',
              description: '严格按医嘱服用抗凝等药物',
              icon: '💊',
              importance: Importance.high,
            ),
            GuideItem(
              title: '适度活动',
              description: '散步等温和运动，避免劳累',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '饮食调理',
              description: '低盐低脂饮食，控制体重',
              icon: '🥗',
              importance: Importance.high,
            ),
            GuideItem(
              title: '伤口复查',
              description: '术后14天左右拆线',
              icon: '🏥',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后1-3个月',
          description: '康复后期，逐步恢复正常生活',
          duration: '第1-3个月',
          items: [
            GuideItem(
              title: '康复训练',
              description: '在康复医生指导下进行心脏康复训练',
              icon: '🏃',
              importance: Importance.high,
            ),
            GuideItem(
              title: '恢复工作',
              description: '根据身体情况逐步恢复工作',
              icon: '💼',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '定期复查',
              description: '术后1个月、3个月复查心脏功能',
              icon: '📅',
              importance: Importance.high,
            ),
            GuideItem(
              title: '情绪调节',
              description: '保持良好心态，避免情绪激动',
              icon: '🧘',
              importance: Importance.medium,
            ),
          ],
        ),
      ],
      precautions: [
        '避免剧烈运动',
        '控制血压和心率',
        '避免情绪激动',
        '戒烟限酒',
      ],
      complications: [
        '心律失常',
        '心力衰竭',
        '感染',
        '血栓形成',
      ],
    ),
    '骨科手术': SurgeryGuide(
      surgeryType: '骨科手术',
      icon: '🦴',
      color: const Color(0xFFFFB74D),
      phases: [
        RecoveryPhase(
          name: '术后1-3天',
          description: '术后初期，固定制动',
          duration: '第1-3天',
          items: [
            GuideItem(
              title: '体位护理',
              description: '保持患肢抬高，促进血液循环',
              icon: '🛏️',
              importance: Importance.high,
            ),
            GuideItem(
              title: '疼痛管理',
              description: '遵医嘱使用止痛药',
              icon: '💊',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '肿胀观察',
              description: '观察患肢肿胀情况',
              icon: '🦵',
              importance: Importance.high,
            ),
            GuideItem(
              title: '活动指导',
              description: '在医生指导下进行未固定关节活动',
              icon: '🤸',
              importance: Importance.medium,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后4-7天',
          description: '逐渐开始康复训练',
          duration: '第4-7天',
          items: [
            GuideItem(
              title: '康复训练',
              description: '开始被动或主动关节活动',
              icon: '🏋️',
              importance: Importance.high,
            ),
            GuideItem(
              title: '下床活动',
              description: '在家人搀扶下练习站立',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '支具使用',
              description: '按医嘱佩戴支具',
              icon: '🩹',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后2-4周',
          description: '恢复期，加强康复训练',
          duration: '第2-4周',
          items: [
            GuideItem(
              title: '康复计划',
              description: '按照康复计划进行训练',
              icon: '📋',
              importance: Importance.high,
            ),
            GuideItem(
              title: '负重练习',
              description: '根据恢复情况逐渐增加负重',
              icon: '⚖️',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '定期复查',
              description: '术后2周复查，评估恢复情况',
              icon: '📅',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后1-3个月',
          description: '康复后期，恢复正常生活',
          duration: '第1-3个月',
          items: [
            GuideItem(
              title: '逐步恢复',
              description: '根据身体情况逐步恢复正常活动',
              icon: '🏃',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '恢复工作',
              description: '根据工作性质决定返回工作时间',
              icon: '💼',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '持续康复',
              description: '坚持康复训练，防止肌肉萎缩',
              icon: '🧘',
              importance: Importance.high,
            ),
          ],
        ),
      ],
      precautions: [
        '避免过早负重',
        '防止跌倒',
        '坚持康复训练',
        '注意保暖',
      ],
      complications: [
        '深静脉血栓',
        '关节僵硬',
        '感染',
        '骨折不愈合',
      ],
    ),
    '腹部手术': SurgeryGuide(
      surgeryType: '腹部手术',
      icon: '🩺',
      color: const Color(0xFFF48FB1),
      phases: [
        RecoveryPhase(
          name: '术后1-3天',
          description: '术后初期，禁食观察',
          duration: '第1-3天',
          items: [
            GuideItem(
              title: '禁食观察',
              description: '禁食，等待排气',
              icon: '🚫',
              importance: Importance.high,
            ),
            GuideItem(
              title: '胃肠减压',
              description: '必要时进行胃肠减压',
              icon: '💨',
              importance: Importance.high,
            ),
            GuideItem(
              title: '早期活动',
              description: '在床上翻身，促进肠道蠕动',
              icon: '🛏️',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '疼痛管理',
              description: '遵医嘱使用止痛药',
              icon: '💊',
              importance: Importance.medium,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后4-7天',
          description: '逐渐恢复饮食',
          duration: '第4-7天',
          items: [
            GuideItem(
              title: '饮食恢复',
              description: '排气后开始流质饮食',
              icon: '🥣',
              importance: Importance.high,
            ),
            GuideItem(
              title: '下床活动',
              description: '在家人搀扶下下床活动',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '伤口护理',
              description: '观察腹部伤口有无渗血',
              icon: '🩹',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后2-4周',
          description: '恢复期，加强活动',
          duration: '第2-4周',
          items: [
            GuideItem(
              title: '饮食调理',
              description: '清淡易消化饮食，少量多餐',
              icon: '🥗',
              importance: Importance.high,
            ),
            GuideItem(
              title: '规律活动',
              description: '每天散步，促进恢复',
              icon: '🚶',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '拆线复查',
              description: '术后7-10天拆线',
              icon: '🏥',
              importance: Importance.high,
            ),
          ],
        ),
        RecoveryPhase(
          name: '术后1-3个月',
          description: '康复后期，恢复正常生活',
          duration: '第1-3个月',
          items: [
            GuideItem(
              title: '恢复工作',
              description: '根据身体情况逐步恢复工作',
              icon: '💼',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '避免劳累',
              description: '保证充足休息，避免熬夜',
              icon: '😴',
              importance: Importance.medium,
            ),
            GuideItem(
              title: '定期随访',
              description: '按医嘱时间复查',
              icon: '📅',
              importance: Importance.high,
            ),
          ],
        ),
      ],
      precautions: [
        '避免暴饮暴食',
        '避免剧烈运动',
        '保持大便通畅',
        '注意保暖',
      ],
      complications: [
        '感染',
        '出血',
        '肠粘连',
        '切口疝',
      ],
    ),
  };

  static SurgeryGuide? getGuideForSurgery(String surgeryType) {
    return _surgeryGuides[surgeryType];
  }

  static SurgeryGuide? searchGuide(String query) {
    query = query.trim();
    if (query.isEmpty) return null;

    for (final key in _surgeryGuides.keys) {
      if (key.contains(query) || query.contains(key)) {
        return _surgeryGuides[key];
      }
    }
    return null;
  }

  static List<SurgeryGuide> getAllGuides() {
    return _surgeryGuides.values.toList();
  }

  static List<String> getAvailableSurgeryTypes() {
    return _surgeryGuides.keys.toList();
  }
}

class SurgeryGuide {
  final String surgeryType;
  final String icon;
  final Color color;
  final List<RecoveryPhase> phases;
  final List<String> precautions;
  final List<String> complications;

  SurgeryGuide({
    required this.surgeryType,
    required this.icon,
    required this.color,
    required this.phases,
    required this.precautions,
    required this.complications,
  });
}

class RecoveryPhase {
  final String name;
  final String description;
  final String duration;
  final List<GuideItem> items;

  RecoveryPhase({
    required this.name,
    required this.description,
    required this.duration,
    required this.items,
  });
}

class GuideItem {
  final String title;
  final String description;
  final String icon;
  final Importance importance;

  GuideItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.importance,
  });
}

enum Importance {
  high,
  medium,
  low,
}