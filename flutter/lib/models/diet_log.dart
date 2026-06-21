/// 饮食日志模型
class DietLog {
  final int id;
  final int userId;
  final String mealType; // breakfast, lunch, dinner, snack
  final DateTime mealTime;
  final List<String>? foodImages;
  final List<String>? recognizedFoods;
  final List<String>? riskFoods;
  final String? notes;
  final DateTime createdAt;

  DietLog({
    required this.id,
    required this.userId,
    required this.mealType,
    required this.mealTime,
    this.foodImages,
    this.recognizedFoods,
    this.riskFoods,
    this.notes,
    required this.createdAt,
  });

  factory DietLog.fromJson(Map<String, dynamic> json) {
    return DietLog(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      mealType: json['meal_type'] ?? 'snack',
      mealTime: json['meal_time'] != null
          ? DateTime.parse(json['meal_time'])
          : DateTime.now(),
      foodImages: json['food_images'] != null
          ? List<String>.from(json['food_images'])
          : null,
      recognizedFoods: json['recognized_foods'] != null
          ? List<String>.from(json['recognized_foods'])
          : null,
      riskFoods: json['risk_foods'] != null
          ? List<String>.from(json['risk_foods'])
          : null,
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'meal_type': mealType,
      'meal_time': mealTime.toIso8601String(),
      'food_images': foodImages,
      'recognized_foods': recognizedFoods,
      'risk_foods': riskFoods,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  DietLog copyWith({
    int? id,
    int? userId,
    String? mealType,
    DateTime? mealTime,
    List<String>? foodImages,
    List<String>? recognizedFoods,
    List<String>? riskFoods,
    String? notes,
    DateTime? createdAt,
  }) {
    return DietLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mealType: mealType ?? this.mealType,
      mealTime: mealTime ?? this.mealTime,
      foodImages: foodImages ?? this.foodImages,
      recognizedFoods: recognizedFoods ?? this.recognizedFoods,
      riskFoods: riskFoods ?? this.riskFoods,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 餐食类型显示文本
  String get mealTypeText {
    switch (mealType) {
      case 'breakfast':
        return '早餐';
      case 'lunch':
        return '午餐';
      case 'dinner':
        return '晚餐';
      default:
        return '加餐';
    }
  }

  /// 餐食类型图标
  String get mealTypeIcon {
    switch (mealType) {
      case 'breakfast':
        return '🌅';
      case 'lunch':
        return '☀️';
      case 'dinner':
        return '🌙';
      default:
        return '🍪';
    }
  }
}

/// 忌口隐患食材
class RiskFoodDatabase {
  static const Map<String, String> riskFoods = {
    // 辛辣刺激类
    '辣椒': '辛辣刺激可能影响伤口愈合',
    '花椒': '辛辣刺激可能引起肠胃不适',
    '胡椒': '可能刺激消化道',
    '芥末': '辛辣刺激可能影响恢复',

    // 生冷类
    '冰淇淋': '生冷食物可能引起肠胃不适',
    '冰水': '可能影响血液循环',
    '生鱼片': '生冷食物可能含有细菌',
    '凉菜': '术后初期建议食用温热食物',

    // 发物类
    '羊肉': '部分术后患者应避免',
    '海鲜': '可能引起过敏反应',
    '虾': '海鲜类可能引起不适',
    '螃蟹': '可能影响伤口愈合',
    '牛肉': '部分体质者应适量',
    '鸡肉': '术后初期应适量',

    // 油腻类
    '炸鸡': '油腻食物不易消化',
    '薯条': '油炸食品不易消化',
    '肥肉': '高脂肪可能影响恢复',
    '奶油': '油腻食物可能引起不适',

    // 酒类
    '白酒': '酒精影响伤口愈合',
    '啤酒': '酒精影响恢复',
    '红酒': '酒精影响药物代谢',
    '米酒': '酒精影响恢复',

    // 浓茶咖啡
    '浓茶': '可能影响休息',
    '咖啡': '可能影响睡眠和药物吸收',
  };

  /// 推荐食物
  static const Map<String, String> recommendedFoods = {
    '小米粥': '易消化，养胃',
    '南瓜粥': '富含维生素，促进恢复',
    '山药': '健脾益胃',
    '红枣': '补血养气',
    '鸡蛋': '优质蛋白质',
    '鱼汤': '补充蛋白质，促进愈合',
    '鸡汤': '滋补身体',
    '牛奶': '补充钙质和蛋白质',
    '酸奶': '促进消化',
    '苹果': '富含维生素',
    '香蕉': '易消化，补充能量',
    '猕猴桃': '富含维生素C',
    '菠菜': '富含铁和维生素',
    '西兰花': '富含维生素和膳食纤维',
  };

  /// 检查食物是否为风险食物
  static bool isRiskFood(String foodName) {
    return riskFoods.containsKey(foodName);
  }

  /// 获取食物风险原因
  static String? getRiskReason(String foodName) {
    return riskFoods[foodName];
  }

  /// 检查食物是否推荐
  static bool isRecommendedFood(String foodName) {
    return recommendedFoods.containsKey(foodName);
  }

  /// 获取食物推荐原因
  static String? getRecommendedReason(String foodName) {
    return recommendedFoods[foodName];
  }
}
