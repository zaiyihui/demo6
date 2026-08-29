class SymptomWarningService {
  static final Map<String, SymptomWarning> _warnings = {
    // ---------- 眼部术后专用紧急预警（SMILE / 全飞秒） ----------
    '剧烈眼痛': SymptomWarning(
      symptomName: '剧烈眼痛',
      icon: '😵',
      warningLevel: WarningLevel.critical,
      description: '全飞秒术后剧烈眼痛属于异常信号，可能提示角膜问题',
      conditions: [
        WarningCondition(
          threshold: '出现难以忍受的眼痛',
          message: '剧烈眼痛不属于正常恢复表现',
          action: '立即联系运城眼科医院：0359-2222326，切勿揉眼',
        ),
      ],
      relatedComplications: ['角膜瓣移位', '感染性角膜炎', '高眼压'],
    ),
    '视力突然明显下降': SymptomWarning(
      symptomName: '视力突然明显下降',
      icon: '🌫️',
      warningLevel: WarningLevel.critical,
      description: '如蒙黑布般的视力突然下降需要立即就医',
      conditions: [
        WarningCondition(
          threshold: '突然看不清，如蒙黑布',
          message: '可能提示角膜或眼底急性问题',
          action: '立即联系医院：0359-2222326',
        ),
      ],
      relatedComplications: ['角膜回退', '角膜水肿加重', '眼底问题'],
    ),
    '黄绿色脓性分泌物': SymptomWarning(
      symptomName: '黄绿色脓性分泌物',
      icon: '💛',
      warningLevel: WarningLevel.critical,
      description: '大量黄绿色分泌物高度提示细菌感染',
      conditions: [
        WarningCondition(
          threshold: '分泌物多、颜色黄绿、呈脓性',
          message: '可能存在细菌性感染',
          action: '立即联系医院：0359-2222326，用无菌棉签从内向外擦拭',
        ),
      ],
      relatedComplications: ['细菌性结膜炎', '角膜炎'],
    ),
    '严重畏光睁不开眼': SymptomWarning(
      symptomName: '严重畏光睁不开眼',
      icon: '☀️',
      warningLevel: WarningLevel.critical,
      description: '极度畏光提示角膜上皮或炎症异常',
      conditions: [
        WarningCondition(
          threshold: '无法睁眼，遇光剧痛',
          message: '属于异常恢复情况',
          action: '立即联系医院：0359-2222326',
        ),
      ],
      relatedComplications: ['角膜上皮缺损', '严重炎症反应'],
    ),
    '眼球红紫伴头痛': SymptomWarning(
      symptomName: '眼球红紫伴头痛',
      icon: '🟣',
      warningLevel: WarningLevel.critical,
      description: '眼球红得发紫并伴随头痛，高度警惕眼压异常',
      conditions: [
        WarningCondition(
          threshold: '眼球深红发紫+同侧头痛',
          message: '可能提示眼压升高或其他严重问题',
          action: '立即联系医院：0359-2222326',
        ),
      ],
      relatedComplications: ['激素性高眼压', '青光眼急性发作'],
    ),
    '眼球红血丝/血雾': SymptomWarning(
      symptomName: '眼球红血丝/血雾',
      icon: '🩸',
      warningLevel: WarningLevel.medium,
      description: '术后第1天常见结膜下出血，属正常恢复',
      conditions: [
        WarningCondition(
          threshold: '仅白眼球上有片状红血丝/血雾',
          message: '结膜下出血，负压吸引或紧张导致，良性',
          action: '无需特殊处理，1-2周自行消退；如范围持续扩大再联系医生',
        ),
      ],
      relatedComplications: ['结膜下出血（良性）'],
    ),
    '视力雾感波动': SymptomWarning(
      symptomName: '视力雾感波动',
      icon: '🌁',
      warningLevel: WarningLevel.medium,
      description: '术后初期角膜水肿与泪膜不稳定会导致雾感',
      conditions: [
        WarningCondition(
          threshold: '轻微雾感、时好时坏，非突然黑蒙',
          message: '属于正常恢复期表现',
          action: '多闭眼休息，按时滴药；突然下降按重症处理',
        ),
      ],
      relatedComplications: ['角膜水肿', '泪膜不稳定'],
    ),
    // ---------- 通用术后预警（原有） ----------
    '发热': SymptomWarning(
      symptomName: '发热',
      icon: '🌡️',
      warningLevel: WarningLevel.critical,
      description: '术后发热可能是感染的信号',
      conditions: [
        WarningCondition(
          threshold: '体温≥38.5°C',
          message: '体温超过38.5°C，可能存在感染',
          action: '立即联系医生或前往医院',
        ),
        WarningCondition(
          threshold: '术后3天持续发热',
          message: '术后3天仍有发热，需排查感染',
          action: '及时告知医生',
        ),
      ],
      relatedComplications: ['感染', '肺炎', '切口感染'],
    ),
    '呼吸困难': SymptomWarning(
      symptomName: '呼吸困难',
      icon: '😰',
      warningLevel: WarningLevel.critical,
      description: '呼吸困难可能是严重并发症的信号',
      conditions: [
        WarningCondition(
          threshold: '呼吸急促≥24次/分钟',
          message: '呼吸急促，可能存在心肺问题',
          action: '立即拨打急救电话',
        ),
        WarningCondition(
          threshold: '出现喘息或胸闷',
          message: '喘息或胸闷，可能是肺部并发症',
          action: '立即联系医生',
        ),
      ],
      relatedComplications: ['肺部感染', '心力衰竭', '肺栓塞'],
    ),
    '剧烈疼痛': SymptomWarning(
      symptomName: '剧烈疼痛',
      icon: '😫',
      warningLevel: WarningLevel.high,
      description: '持续剧烈疼痛可能提示问题',
      conditions: [
        WarningCondition(
          threshold: '疼痛评分≥7分',
          message: '疼痛剧烈，影响休息和活动',
          action: '及时服用止痛药，如无效联系医生',
        ),
        WarningCondition(
          threshold: '疼痛持续加重',
          message: '疼痛越来越严重，可能存在问题',
          action: '告知医生评估',
        ),
      ],
      relatedComplications: ['感染', '出血', '神经损伤'],
    ),
    '伤口渗血': SymptomWarning(
      symptomName: '伤口渗血',
      icon: '🩸',
      warningLevel: WarningLevel.high,
      description: '伤口大量渗血需要警惕',
      conditions: [
        WarningCondition(
          threshold: '渗血浸湿敷料',
          message: '伤口渗血较多，浸湿敷料',
          action: '立即联系医生或前往医院',
        ),
        WarningCondition(
          threshold: '出血颜色鲜红',
          message: '伤口流出鲜红色血液',
          action: '立即就医',
        ),
      ],
      relatedComplications: ['出血', '血肿'],
    ),
    '头晕': SymptomWarning(
      symptomName: '头晕',
      icon: '😵',
      warningLevel: WarningLevel.medium,
      description: '头晕可能与体位或血压有关',
      conditions: [
        WarningCondition(
          threshold: '频繁头晕',
          message: '频繁头晕，可能存在血压问题',
          action: '缓慢改变体位，监测血压',
        ),
        WarningCondition(
          threshold: '头晕伴恶心呕吐',
          message: '头晕伴随恶心呕吐',
          action: '及时告知医生',
        ),
      ],
      relatedComplications: ['低血压', '贫血', '脱水'],
    ),
    '恶心呕吐': SymptomWarning(
      symptomName: '恶心呕吐',
      icon: '🤮',
      warningLevel: WarningLevel.medium,
      description: '术后恶心呕吐较为常见，但需关注',
      conditions: [
        WarningCondition(
          threshold: '频繁呕吐',
          message: '频繁呕吐，无法进食',
          action: '告知医生，可能需要药物控制',
        ),
        WarningCondition(
          threshold: '呕吐物带血',
          message: '呕吐物中带血',
          action: '立即联系医生',
        ),
      ],
      relatedComplications: ['胃肠功能紊乱', '出血'],
    ),
    '尿量减少': SymptomWarning(
      symptomName: '尿量减少',
      icon: '💧',
      warningLevel: WarningLevel.high,
      description: '尿量减少可能提示肾脏功能问题',
      conditions: [
        WarningCondition(
          threshold: '4小时无尿',
          message: '4小时没有排尿',
          action: '立即联系医生',
        ),
        WarningCondition(
          threshold: '尿量<400ml/24h',
          message: '每日尿量少于400ml',
          action: '告知医生评估肾功能',
        ),
      ],
      relatedComplications: ['肾功能不全', '脱水', '尿路梗阻'],
    ),
    '肿胀': SymptomWarning(
      symptomName: '肿胀',
      icon: '🫣',
      warningLevel: WarningLevel.medium,
      description: '肢体肿胀需要关注',
      conditions: [
        WarningCondition(
          threshold: '肿胀持续加重',
          message: '肿胀越来越严重',
          action: '抬高患肢，必要时告知医生',
        ),
        WarningCondition(
          threshold: '肿胀伴疼痛发热',
          message: '肿胀伴随疼痛和发热',
          action: '及时就医，排查感染或血栓',
        ),
      ],
      relatedComplications: ['深静脉血栓', '感染', '淋巴水肿'],
    ),
    '心慌': SymptomWarning(
      symptomName: '心慌',
      icon: '💓',
      warningLevel: WarningLevel.high,
      description: '心慌可能与心脏问题有关',
      conditions: [
        WarningCondition(
          threshold: '心率≥100次/分钟',
          message: '心率过快，心慌不适',
          action: '休息并监测心率，持续不缓解联系医生',
        ),
        WarningCondition(
          threshold: '心慌伴胸痛',
          message: '心慌伴随胸痛',
          action: '立即拨打急救电话',
        ),
      ],
      relatedComplications: ['心律失常', '心力衰竭', '心肌缺血'],
    ),
    '意识模糊': SymptomWarning(
      symptomName: '意识模糊',
      icon: '😴',
      warningLevel: WarningLevel.critical,
      description: '意识改变是紧急情况',
      conditions: [
        WarningCondition(
          threshold: '嗜睡或难以唤醒',
          message: '异常嗜睡，难以唤醒',
          action: '立即拨打急救电话',
        ),
        WarningCondition(
          threshold: '意识不清',
          message: '意识模糊，无法正常交流',
          action: '立即就医',
        ),
      ],
      relatedComplications: ['感染性休克', '脑卒中', '电解质紊乱'],
    ),
  };

  static SymptomWarning? getWarning(String symptomName) {
    return _warnings[symptomName];
  }

  static List<SymptomWarning> checkSymptoms(List<String> symptomNames) {
    final warnings = <SymptomWarning>[];
    for (final name in symptomNames) {
      final warning = _warnings[name];
      if (warning != null) {
        warnings.add(warning);
      }
    }
    return warnings;
  }

  static List<SymptomWarning> searchWarnings(String query) {
    query = query.trim().toLowerCase();
    if (query.isEmpty) return _warnings.values.toList();

    final results = <SymptomWarning>[];
    for (final entry in _warnings.entries) {
      final warning = entry.value;
      if (warning.symptomName.toLowerCase().contains(query) ||
          warning.description.toLowerCase().contains(query)) {
        results.add(warning);
      }
    }
    return results;
  }

  static List<SymptomWarning> getCriticalWarnings() {
    return _warnings.values
        .where((w) => w.warningLevel == WarningLevel.critical)
        .toList();
  }

  static List<SymptomWarning> getHighWarnings() {
    return _warnings.values
        .where((w) => w.warningLevel == WarningLevel.high)
        .toList();
  }

  static List<SymptomWarning> getAllWarnings() {
    return _warnings.values.toList();
  }
}

class SymptomWarning {
  final String symptomName;
  final String icon;
  final WarningLevel warningLevel;
  final String description;
  final List<WarningCondition> conditions;
  final List<String> relatedComplications;

  SymptomWarning({
    required this.symptomName,
    required this.icon,
    required this.warningLevel,
    required this.description,
    required this.conditions,
    required this.relatedComplications,
  });
}

class WarningCondition {
  final String threshold;
  final String message;
  final String action;

  WarningCondition({
    required this.threshold,
    required this.message,
    required this.action,
  });
}

enum WarningLevel {
  critical,
  high,
  medium,
}