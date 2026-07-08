import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import 'medical_service.dart';

class TabooService {
  static final Map<String, List<String>> _defaultTaboos = {
    '辛辣刺激': ['辣椒', '花椒', '芥末', '生姜', '大蒜', '洋葱', '胡椒', '咖喱', '辣椒油'],
    '生冷食物': ['冰淇淋', '冷饮', '生鱼片', '凉菜', '冰西瓜', '冰镇饮料', '雪糕', '刺身'],
    '油腻食物': ['炸鸡', '肥肉', '薯条', '奶油', '油炸食品', '烧烤', '油条', '方便面'],
    '高糖食物': ['糖果', '蛋糕', '巧克力', '含糖饮料', '甜点', '蜂蜜', '果酱'],
    '高盐食物': ['咸菜', '腌肉', '咸鱼', '酱菜', '加工肉类', '火腿', '香肠'],
    '烟酒': ['香烟', '白酒', '啤酒', '红酒', '黄酒', '电子烟'],
    '海鲜': ['虾', '蟹', '贝类', '鱿鱼', '海带', '紫菜'],
    '豆类': ['黄豆', '绿豆', '豆腐', '豆浆', '扁豆', '豌豆'],
    '乳制品': ['牛奶', '奶酪', '黄油', '酸奶'],
  };

  static final Map<String, TabooCategory> _tabooCategories = {
    '辛辣刺激': TabooCategory(
      name: '辛辣刺激',
      icon: '🌶️',
      description: '刺激肠胃，加重炎症反应',
      color: const Color(0xFFFF5252),
    ),
    '生冷食物': TabooCategory(
      name: '生冷食物',
      icon: '❄️',
      description: '损伤脾胃功能，影响消化',
      color: const Color(0xFF4FC3F7),
    ),
    '油腻食物': TabooCategory(
      name: '油腻食物',
      icon: '🍟',
      description: '加重肝胆负担，影响血脂',
      color: const Color(0xFFFFB74D),
    ),
    '高糖食物': TabooCategory(
      name: '高糖食物',
      icon: '🍬',
      description: '影响血糖控制，增加代谢负担',
      color: const Color(0xFFF48FB1),
    ),
    '高盐食物': TabooCategory(
      name: '高盐食物',
      icon: '🧂',
      description: '升高血压，增加肾脏负担',
      color: const Color(0xFF9E9E9E),
    ),
    '烟酒': TabooCategory(
      name: '烟酒',
      icon: '🚭',
      description: '损害心血管和呼吸系统',
      color: const Color(0xFF616161),
    ),
    '海鲜': TabooCategory(
      name: '海鲜',
      icon: '🦐',
      description: '易引起过敏反应，加重肾脏负担',
      color: const Color(0xFF26C6DA),
    ),
    '豆类': TabooCategory(
      name: '豆类',
      icon: '🫘',
      description: '易引起胀气，加重消化负担',
      color: const Color(0xFF8BC34A),
    ),
    '乳制品': TabooCategory(
      name: '乳制品',
      icon: '🥛',
      description: '可能引起乳糖不耐受或过敏',
      color: const Color(0xFFECEFF1),
    ),
  };

  static final Map<String, SceneTaboo> _sceneTaboos = {
    '洗头': SceneTaboo(
      query: '洗头',
      title: '洗头',
      description: '术后洗头需要根据手术部位和恢复情况而定',
      canDo: true,
      conditions: [
        '头部手术需等待切口愈合，通常7-10天',
        '耳部手术后避免水进入耳道',
        '颈椎手术后避免长时间低头',
      ],
      precautions: [
        '水温不宜过高或过低',
        '洗完后及时吹干',
        '避免用力揉搓伤口部位',
      ],
    ),
    '洗澡': SceneTaboo(
      query: '洗澡',
      title: '洗澡',
      description: '术后洗澡需等待切口愈合',
      canDo: true,
      conditions: [
        '一般术后7-14天可洗澡',
        '切口完全愈合、无红肿渗液',
        '心脏手术后避免水温过高',
      ],
      precautions: [
        '采用淋浴而非盆浴',
        '避免用力搓洗伤口',
        '洗完后保持伤口干燥',
      ],
    ),
    '坐高铁': SceneTaboo(
      query: '坐高铁',
      title: '乘坐高铁',
      description: '术后出行需根据恢复情况而定',
      canDo: true,
      conditions: [
        '术后至少恢复2-4周',
        '无明显不适症状',
        '携带必要药品',
      ],
      precautions: [
        '选择靠窗座位方便休息',
        '避免长时间保持同一姿势',
        '随身携带病历和联系方式',
      ],
    ),
    '坐飞机': SceneTaboo(
      query: '坐飞机',
      title: '乘坐飞机',
      description: '高空飞行对身体有一定要求',
      canDo: true,
      conditions: [
        '术后至少恢复4-6周',
        '心肺功能良好',
        '无血栓风险',
      ],
      precautions: [
        '提前告知航空公司特殊情况',
        '飞行中定时活动肢体',
        '随身携带常用药物',
      ],
    ),
    '运动': SceneTaboo(
      query: '运动',
      title: '运动锻炼',
      description: '术后运动需循序渐进',
      canDo: true,
      conditions: [
        '术后早期以散步为主',
        '听从医生建议的运动强度',
        '避免剧烈运动',
      ],
      precautions: [
        '运动前热身，运动后拉伸',
        '如有不适立即停止',
        '保持规律，循序渐进',
      ],
    ),
    '同房': SceneTaboo(
      query: '同房',
      title: '性生活',
      description: '术后恢复性生活需谨慎',
      canDo: true,
      conditions: [
        '术后至少恢复4-6周',
        '伤口完全愈合',
        '身体状况良好',
      ],
      precautions: [
        '避免过度疲劳',
        '采取安全体位',
        '如有不适立即停止',
      ],
    ),
    '喝酒': SceneTaboo(
      query: '喝酒',
      title: '饮酒',
      description: '术后饮酒对恢复不利',
      canDo: false,
      conditions: [
        '术后恢复期应完全戒酒',
        '酒精影响伤口愈合',
        '与药物可能产生反应',
      ],
      precautions: [
        '避免任何含酒精饮品',
        '告知家人监督',
        '康复期结束后也应适量',
      ],
    ),
    '吸烟': SceneTaboo(
      query: '吸烟',
      title: '吸烟',
      description: '吸烟严重影响术后恢复',
      canDo: false,
      conditions: [
        '术后应立即戒烟',
        '吸烟影响血液循环',
        '增加并发症风险',
      ],
      precautions: [
        '远离吸烟环境',
        '寻求戒烟帮助',
        '家人监督和支持',
      ],
    ),
    '喝茶': SceneTaboo(
      query: '喝茶',
      title: '喝茶',
      description: '术后喝茶需注意时间和种类',
      canDo: true,
      conditions: [
        '避免浓茶和睡前喝茶',
        '服药前后1-2小时避免喝茶',
        '消化系统术后需谨慎',
      ],
      precautions: [
        '选择清淡的茶',
        '控制饮用量',
        '观察身体反应',
      ],
    ),
    '喝咖啡': SceneTaboo(
      query: '喝咖啡',
      title: '喝咖啡',
      description: '咖啡因可能影响睡眠和心率',
      canDo: true,
      conditions: [
        '避免空腹饮用',
        '心脏手术后谨慎',
        '下午和晚上避免饮用',
      ],
      precautions: [
        '选择黑咖啡或少糖',
        '控制每日摄入量',
        '观察心率变化',
      ],
    ),
    '染发': SceneTaboo(
      query: '染发',
      title: '染发',
      description: '化学物质可能刺激身体',
      canDo: true,
      conditions: [
        '术后至少恢复1个月',
        '皮肤无过敏史',
        '避免过敏体质',
      ],
      precautions: [
        '提前做皮肤过敏测试',
        '选择正规产品',
        '染发后彻底清洗',
      ],
    ),
    '烫发': SceneTaboo(
      query: '烫发',
      title: '烫发',
      description: '高温和化学药剂对身体有刺激',
      canDo: true,
      conditions: [
        '术后至少恢复1个月',
        '避免过敏体质',
        '头皮无伤口',
      ],
      precautions: [
        '选择温和产品',
        '缩短烫发时间',
        '烫发后做好护理',
      ],
    ),
    '拔牙': SceneTaboo(
      query: '拔牙',
      title: '拔牙',
      description: '术后拔牙需考虑凝血功能',
      canDo: true,
      conditions: [
        '术后至少恢复2周',
        '凝血功能正常',
        '无感染风险',
      ],
      precautions: [
        '提前告知医生手术史',
        '拔牙后遵循医嘱',
        '注意口腔卫生',
      ],
    ),
    '补牙': SceneTaboo(
      query: '补牙',
      title: '补牙',
      description: '相对安全的口腔治疗',
      canDo: true,
      conditions: [
        '身体状况良好',
        '无严重凝血问题',
        '口腔无炎症',
      ],
      precautions: [
        '提前告知医生手术史',
        '治疗后注意饮食',
        '保持口腔清洁',
      ],
    ),
    '洗牙': SceneTaboo(
      query: '洗牙',
      title: '洗牙',
      description: '常规口腔清洁，相对安全',
      canDo: true,
      conditions: [
        '术后至少恢复1周',
        '凝血功能正常',
        '无严重心血管问题',
      ],
      precautions: [
        '提前告知医生手术史',
        '洗牙后注意饮食',
        '观察有无出血',
      ],
    ),
    '晒太阳': SceneTaboo(
      query: '晒太阳',
      title: '晒太阳',
      description: '适度晒太阳有益健康',
      canDo: true,
      conditions: [
        '避免阳光强烈时段',
        '皮肤无伤口或过敏',
        '控制时间',
      ],
      precautions: [
        '做好防晒措施',
        '避免长时间暴晒',
        '观察皮肤反应',
      ],
    ),
    '泡脚': SceneTaboo(
      query: '泡脚',
      title: '泡脚',
      description: '促进血液循环，有益恢复',
      canDo: true,
      conditions: [
        '水温不宜过高',
        '足部无伤口',
        '糖尿病患者需特别注意',
      ],
      precautions: [
        '控制水温在40度左右',
        '时间不宜过长',
        '泡脚后擦干保暖',
      ],
    ),
    '蒸桑拿': SceneTaboo(
      query: '蒸桑拿',
      title: '蒸桑拿',
      description: '高温环境对身体要求较高',
      canDo: false,
      conditions: [
        '术后至少恢复3个月',
        '心肺功能良好',
        '无高血压问题',
      ],
      precautions: [
        '避免过热环境',
        '时间不宜过长',
        '出现不适立即停止',
      ],
    ),
    '按摩': SceneTaboo(
      query: '按摩',
      title: '按摩',
      description: '适度按摩有助于放松',
      canDo: true,
      conditions: [
        '术后至少恢复2周',
        '避开手术部位',
        '选择专业按摩师',
      ],
      precautions: [
        '告知按摩师手术史',
        '避免力度过大',
        '如有不适立即停止',
      ],
    ),
    '艾灸': SceneTaboo(
      query: '艾灸',
      title: '艾灸',
      description: '中医调理方式，需谨慎使用',
      canDo: true,
      conditions: [
        '术后至少恢复1个月',
        '无过敏情况',
        '遵从专业指导',
      ],
      precautions: [
        '选择正规场所',
        '避免烫伤',
        '观察身体反应',
      ],
    ),
  };

  static Future<TabooResult> getTaboosFromMedicalRecord() async {
    try {
      final medicalService = MedicalService();
      final records = await medicalService.getRecords();

      List<String> allDietTaboos = [];
      List<String> allExerciseLimits = [];
      List<AdviceItem> allAdvices = [];

      for (final record in records) {
        if (record.parsedResult != null) {
          allDietTaboos.addAll(record.parsedResult!.dietTaboos);
          if (record.parsedResult!.exerciseLimit.isNotEmpty) {
            allExerciseLimits.add(record.parsedResult!.exerciseLimit);
          }
          allAdvices.addAll(record.parsedResult!.advices);
        }
      }

      if (allDietTaboos.isNotEmpty || allExerciseLimits.isNotEmpty) {
        return _buildDynamicTabooResult(allDietTaboos, allExerciseLimits, allAdvices);
      }

      return getDefaultTabooResult();
    } catch (e) {
      return getDefaultTabooResult();
    }
  }

  static TabooResult _buildDynamicTabooResult(
    List<String> dietTaboos,
    List<String> exerciseLimits,
    List<AdviceItem> advices,
  ) {
    final dynamicCategories = <TabooCategory>[];

    for (final taboo in dietTaboos) {
      String matchedCategory = '其他禁忌';
      for (final categoryName in _defaultTaboos.keys) {
        if (_defaultTaboos[categoryName]?.contains(taboo) ?? false) {
          matchedCategory = categoryName;
          break;
        }
      }

      if (!dynamicCategories.any((c) => c.name == matchedCategory)) {
        dynamicCategories.add(_tabooCategories[matchedCategory] ??
            TabooCategory(
              name: matchedCategory,
              icon: '⚠️',
              description: '医嘱中提及的禁忌',
              color: const Color(0xFFEF5350),
            ));
      }
    }

    final specificItems = <String>[];
    for (final taboo in dietTaboos) {
      if (!specificItems.contains(taboo)) {
        specificItems.add(taboo);
      }
    }

    return TabooResult(
      isDynamic: true,
      categories: dynamicCategories,
      specificItems: specificItems,
      exerciseLimits: exerciseLimits.toSet().toList(),
      advices: advices.where((a) => a.type == 'diet').toList(),
      source: '您的医疗记录',
    );
  }

  static TabooResult getDefaultTabooResult() {
    return TabooResult(
      isDynamic: false,
      categories: _tabooCategories.values.toList(),
      specificItems: [],
      exerciseLimits: [],
      advices: [],
      source: '通用健康建议',
    );
  }

  static List<TabooCategory> getAllDefaultCategories() {
    return _tabooCategories.values.toList();
  }

  static List<String> getItemsForCategory(String categoryName) {
    return _defaultTaboos[categoryName] ?? [];
  }

  static SceneTaboo? searchScene(String query) {
    query = query.trim();
    if (query.isEmpty) return null;

    for (final key in _sceneTaboos.keys) {
      if (key.contains(query) || query.contains(key)) {
        return _sceneTaboos[key];
      }
    }

    return null;
  }

  static List<SceneTaboo> searchScenes(String query) {
    query = query.trim().toLowerCase();
    if (query.isEmpty) return _sceneTaboos.values.toList();

    final results = <SceneTaboo>[];
    for (final entry in _sceneTaboos.entries) {
      final scene = entry.value;
      if (scene.query.toLowerCase().contains(query) ||
          scene.title.toLowerCase().contains(query) ||
          scene.description.toLowerCase().contains(query)) {
        results.add(scene);
      }
    }
    return results;
  }

  static List<SceneTaboo> getAllSceneTaboos() {
    return _sceneTaboos.values.toList();
  }

  static List<String> getSceneCategories() {
    return ['日常活动', '出行交通', '饮食饮品', '美容美发', '医疗保健', '休闲娱乐'];
  }

  static List<SceneTaboo> getScenesByCategory(String category) {
    final categoryMap = {
      '日常活动': ['洗头', '洗澡', '运动', '同房', '晒太阳', '泡脚'],
      '出行交通': ['坐高铁', '坐飞机'],
      '饮食饮品': ['喝酒', '吸烟', '喝茶', '喝咖啡'],
      '美容美发': ['染发', '烫发'],
      '医疗保健': ['拔牙', '补牙', '洗牙', '艾灸'],
      '休闲娱乐': ['蒸桑拿', '按摩'],
    };

    final queries = categoryMap[category] ?? [];
    return queries.map((q) => _sceneTaboos[q]).whereType<SceneTaboo>().toList();
  }
}

class TabooCategory {
  final String name;
  final String icon;
  final String description;
  final Color color;

  TabooCategory({
    required this.name,
    required this.icon,
    required this.description,
    required this.color,
  });
}

class TabooResult {
  final bool isDynamic;
  final List<TabooCategory> categories;
  final List<String> specificItems;
  final List<String> exerciseLimits;
  final List<AdviceItem> advices;
  final String source;

  TabooResult({
    required this.isDynamic,
    required this.categories,
    required this.specificItems,
    required this.exerciseLimits,
    required this.advices,
    required this.source,
  });
}

class SceneTaboo {
  final String query;
  final String title;
  final String description;
  final bool canDo;
  final List<String> conditions;
  final List<String> precautions;

  SceneTaboo({
    required this.query,
    required this.title,
    required this.description,
    required this.canDo,
    required this.conditions,
    required this.precautions,
  });
}