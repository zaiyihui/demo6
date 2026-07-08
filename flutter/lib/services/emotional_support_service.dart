import 'dart:math';

class EmotionalSupportService {
  static final List<DailyEncouragement> _encouragements = [
    DailyEncouragement(
      id: 1,
      title: '每一天都是进步',
      content: '康复之路虽然漫长，但每一步都在靠近目标。今天的你比昨天更坚强！',
      icon: '🌟',
      category: 'motivation',
    ),
    DailyEncouragement(
      id: 2,
      title: '相信自己',
      content: '你的身体正在努力恢复，请相信它的力量。耐心等待，美好终将到来。',
      icon: '💪',
      category: 'motivation',
    ),
    DailyEncouragement(
      id: 3,
      title: '小步快跑',
      content: '不要急于求成，康复需要时间。每一个小进步都值得庆祝！',
      icon: '🐢',
      category: 'motivation',
    ),
    DailyEncouragement(
      id: 4,
      title: '休息也是治疗',
      content: '好好休息不是偷懒，而是给身体修复的时间。放松心情，安心休养。',
      icon: '😴',
      category: 'relaxation',
    ),
    DailyEncouragement(
      id: 5,
      title: '你不是一个人',
      content: '家人和医生都在关心你，康复路上你并不孤单。有需要就说出来。',
      icon: '👨👩👧👦',
      category: 'support',
    ),
    DailyEncouragement(
      id: 6,
      title: '关注当下',
      content: '不要担心未来，专注于今天。做好今天的康复任务，就是最好的努力。',
      icon: '🌞',
      category: 'mindfulness',
    ),
    DailyEncouragement(
      id: 7,
      title: '感恩之心',
      content: '感谢自己的坚持，感谢家人的陪伴。心怀感恩，康复之路更温暖。',
      icon: '🙏',
      category: 'gratitude',
    ),
    DailyEncouragement(
      id: 8,
      title: '微笑面对',
      content: '保持微笑，积极的心态是最好的良药。笑一笑，明天会更好！',
      icon: '😊',
      category: 'positivity',
    ),
    DailyEncouragement(
      id: 9,
      title: '循序渐进',
      content: '康复是循序渐进的过程，不要和别人比较，走自己的节奏就好。',
      icon: '📈',
      category: 'motivation',
    ),
    DailyEncouragement(
      id: 10,
      title: '给自己点赞',
      content: '今天的你也很棒！无论进步多少，都要给自己一个大大的赞！',
      icon: '👍',
      category: 'positivity',
    ),
    DailyEncouragement(
      id: 11,
      title: '呼吸放松',
      content: '感到焦虑时，试试深呼吸。吸气4秒，屏息4秒，呼气6秒，心情会平静下来。',
      icon: '🌬️',
      category: 'relaxation',
    ),
    DailyEncouragement(
      id: 12,
      title: '康复故事',
      content: '许多人都经历过和你类似的康复过程，他们都成功了，你也一定可以！',
      icon: '📖',
      category: 'support',
    ),
    DailyEncouragement(
      id: 13,
      title: '享受小确幸',
      content: '发现生活中的小美好：一缕阳光、一杯热茶、家人的一句问候。',
      icon: '🌸',
      category: 'mindfulness',
    ),
    DailyEncouragement(
      id: 14,
      title: '耐心是美德',
      content: '康复需要耐心，就像种子发芽需要时间。你的耐心终将结出果实。',
      icon: '🌱',
      category: 'motivation',
    ),
    DailyEncouragement(
      id: 15,
      title: '相信医生',
      content: '你的医生是专业的，请相信他们的治疗方案，积极配合，康复更快。',
      icon: '👩⚕️',
      category: 'support',
    ),
  ];

  static final List<RelaxationTip> _relaxationTips = [
    RelaxationTip(
      id: 1,
      title: '4-7-8呼吸法',
      description: '一种简单有效的放松技巧：用鼻子深吸气4秒，屏息7秒，用嘴缓慢呼气8秒。重复几次，身心会逐渐放松。',
      duration: '2-3分钟',
      icon: '🌬️',
    ),
    RelaxationTip(
      id: 2,
      title: '身体扫描',
      description: '躺在床上，从脚尖开始，逐部位感受身体的放松。想象温暖的光芒从头顶流向脚底，每经过一个部位就放松该部位的肌肉。',
      duration: '5-10分钟',
      icon: '🧘',
    ),
    RelaxationTip(
      id: 3,
      title: '正念冥想',
      description: '专注于当下的呼吸，当思绪飘走时，轻轻将注意力拉回到呼吸上。不需要清空思绪，只需观察它的来来去去。',
      duration: '5-15分钟',
      icon: '🕉️',
    ),
    RelaxationTip(
      id: 4,
      title: '渐进式肌肉放松',
      description: '从脚趾开始，依次收紧和放松全身肌肉。收紧5秒，放松10秒，感受肌肉紧张和放松的差异。',
      duration: '10-15分钟',
      icon: '💆',
    ),
    RelaxationTip(
      id: 5,
      title: '想象放松',
      description: '闭上眼睛，想象自己身处一个安静舒适的地方（如海边、森林、花园）。用心感受那个地方的声音、气味和触感。',
      duration: '5-10分钟',
      icon: '🌳',
    ),
  ];

  static final List<RecoveryStory> _recoveryStories = [
    RecoveryStory(
      id: 1,
      title: '王阿姨的心脏康复之路',
      author: '王阿姨',
      content: '去年我做了心脏搭桥手术，一开始很担心自己再也不能正常生活了。但是在医生的指导下，我坚持康复训练，从一开始走路都气喘，到现在可以每天散步半小时。家人的支持也很重要，老伴每天陪我锻炼，给我做健康的饭菜。现在我已经恢复得很好了，还能帮家里做些家务。想告诉大家，不要害怕，坚持下去一定会好的！',
      recoveryDays: 90,
      surgeryType: '心脏手术',
      icon: '❤️',
    ),
    RecoveryStory(
      id: 2,
      title: '小李的膝盖手术康复记',
      author: '小李',
      content: '我是一名程序员，因为长期久坐导致膝盖出了问题，不得不做手术。术后康复训练真的很辛苦，每次弯曲膝盖都疼得冒汗。但是我告诉自己，这是必经之路。三个月后，我终于可以正常走路了，现在还能慢跑。康复期间，我学会了耐心和坚持，这对我的工作和生活都很有帮助。',
      recoveryDays: 100,
      surgeryType: '骨科手术',
      icon: '🦴',
    ),
    RecoveryStory(
      id: 3,
      title: '张先生的肾脏移植康复',
      author: '张先生',
      content: '十年前我得了肾病，去年终于等到了肾源做了移植手术。术后的恢复期很漫长，需要每天吃很多药，还要定期复查。但是想到新的肾脏在我的身体里正常工作，我就充满了希望。现在我已经恢复工作了，虽然不能像以前那样高强度工作，但能正常生活已经很满足了。感谢所有帮助过我的人！',
      recoveryDays: 180,
      surgeryType: '肾脏手术',
      icon: '🫘',
    ),
  ];

  static DailyEncouragement getTodayEncouragement() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return _encouragements[dayOfYear % _encouragements.length];
  }

  static DailyEncouragement getRandomEncouragement() {
    final random = Random();
    return _encouragements[random.nextInt(_encouragements.length)];
  }

  static List<DailyEncouragement> getAllEncouragements() {
    return _encouragements;
  }

  static List<DailyEncouragement> getEncouragementsByCategory(String category) {
    return _encouragements.where((e) => e.category == category).toList();
  }

  static List<String> getCategories() {
    return ['motivation', 'relaxation', 'support', 'mindfulness', 'gratitude', 'positivity'];
  }

  static List<RelaxationTip> getAllRelaxationTips() {
    return _relaxationTips;
  }

  static List<RecoveryStory> getAllRecoveryStories() {
    return _recoveryStories;
  }

  static List<RecoveryStory> getStoriesBySurgeryType(String surgeryType) {
    return _recoveryStories.where((s) => s.surgeryType == surgeryType).toList();
  }
}

class DailyEncouragement {
  final int id;
  final String title;
  final String content;
  final String icon;
  final String category;

  DailyEncouragement({
    required this.id,
    required this.title,
    required this.content,
    required this.icon,
    required this.category,
  });
}

class RelaxationTip {
  final int id;
  final String title;
  final String description;
  final String duration;
  final String icon;

  RelaxationTip({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.icon,
  });
}

class RecoveryStory {
  final int id;
  final String title;
  final String author;
  final String content;
  final int recoveryDays;
  final String surgeryType;
  final String icon;

  RecoveryStory({
    required this.id,
    required this.title,
    required this.author,
    required this.content,
    required this.recoveryDays,
    required this.surgeryType,
    required this.icon,
  });
}