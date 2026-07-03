import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import 'medical_service.dart';

class TabooService {
  static final Map<String, List<String>> _defaultTaboos = {
    '辛辣刺激': ['辣椒', '花椒', '芥末', '生姜', '大蒜', '洋葱', '胡椒'],
    '生冷食物': ['冰淇淋', '冷饮', '生鱼片', '凉菜', '冰西瓜', '冰镇饮料'],
    '油腻食物': ['炸鸡', '肥肉', '薯条', '奶油', '油炸食品', '烧烤'],
    '高糖食物': ['糖果', '蛋糕', '巧克力', '含糖饮料', '甜点'],
    '高盐食物': ['咸菜', '腌肉', '咸鱼', '酱菜', '加工肉类'],
    '烟酒': ['香烟', '白酒', '啤酒', '红酒', '黄酒'],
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
