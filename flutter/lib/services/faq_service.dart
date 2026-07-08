class FAQService {
  static final List<FAQCategory> _categories = [
    FAQCategory(
      id: 'general',
      name: '常见问题',
      icon: '❓',
      questions: [
        FAQQuestion(
          id: 'q1',
          question: '术后多久可以出院？',
          answer: '出院时间取决于手术类型和恢复情况。一般来说，微创手术术后1-3天可出院，大型手术可能需要5-7天或更长时间。请遵循医生的建议。',
          tags: ['出院', '恢复'],
        ),
        FAQQuestion(
          id: 'q2',
          question: '术后需要注意什么？',
          answer: '术后需要注意：保持伤口清洁干燥、按时服药、注意饮食调理、适当休息和活动、定期复查。具体注意事项请遵循医嘱。',
          tags: ['注意事项', '护理'],
        ),
        FAQQuestion(
          id: 'q3',
          question: '如何应对术后疼痛？',
          answer: '术后疼痛是正常现象。可以按医嘱服用止痛药，也可以通过深呼吸、放松训练等方式缓解。如果疼痛剧烈或持续加重，请及时告知医生。',
          tags: ['疼痛', '止痛药'],
        ),
        FAQQuestion(
          id: 'q4',
          question: '术后饮食应该注意什么？',
          answer: '术后饮食应遵循清淡、易消化、营养均衡的原则。初期可能需要流质或半流质饮食，逐渐过渡到正常饮食。避免辛辣、油腻、生冷食物。',
          tags: ['饮食', '营养'],
        ),
        FAQQuestion(
          id: 'q5',
          question: '什么时候可以恢复正常活动？',
          answer: '恢复正常活动的时间因人而异，取决于手术类型和个人恢复情况。一般建议从温和的活动开始，如散步，逐渐增加活动量。请咨询医生的意见。',
          tags: ['活动', '运动'],
        ),
      ],
    ),
    FAQCategory(
      id: 'symptoms',
      name: '症状处理',
      icon: '🤒',
      questions: [
        FAQQuestion(
          id: 'q6',
          question: '术后发烧怎么办？',
          answer: '术后轻度发烧（38°C以下）可能是正常的吸收热。如果体温超过38.5°C或持续不退，可能是感染的信号，请及时联系医生。',
          tags: ['发烧', '感染'],
        ),
        FAQQuestion(
          id: 'q7',
          question: '伤口渗血怎么办？',
          answer: '少量渗血是正常的。如果渗血较多或颜色鲜红，请及时联系医生。不要自行揭开敷料查看。',
          tags: ['伤口', '出血'],
        ),
        FAQQuestion(
          id: 'q8',
          question: '恶心呕吐怎么办？',
          answer: '术后恶心呕吐较为常见，可以按医嘱服用止吐药。保持清淡饮食，少量多餐。如果呕吐频繁或呕吐物带血，请及时告知医生。',
          tags: ['恶心', '呕吐'],
        ),
        FAQQuestion(
          id: 'q9',
          question: '头晕乏力怎么办？',
          answer: '术后头晕乏力是正常的恢复过程。请保证充足休息，缓慢改变体位，避免突然站起。如果头晕持续或加重，请告知医生。',
          tags: ['头晕', '乏力'],
        ),
        FAQQuestion(
          id: 'q10',
          question: '失眠怎么办？',
          answer: '术后失眠很常见，可以尝试放松训练、保持规律作息、避免睡前使用电子产品。如果失眠严重影响休息，可以咨询医生是否需要药物帮助。',
          tags: ['失眠', '睡眠'],
        ),
      ],
    ),
    FAQCategory(
      id: 'medication',
      name: '用药指导',
      icon: '💊',
      questions: [
        FAQQuestion(
          id: 'q11',
          question: '忘记服药怎么办？',
          answer: '如果忘记服药，想起时如果接近下一次服药时间，可以跳过本次，下次按时服用。不要一次服用双倍剂量。具体请咨询医生。',
          tags: ['忘记', '服药'],
        ),
        FAQQuestion(
          id: 'q12',
          question: '药物有副作用怎么办？',
          answer: '任何药物都可能有副作用。如果出现轻微副作用如头晕、恶心等，可以继续观察。如果副作用严重或持续，请及时联系医生。',
          tags: ['副作用', '药物'],
        ),
        FAQQuestion(
          id: 'q13',
          question: '可以自行停药吗？',
          answer: '不可以。请严格按照医嘱服药，不要自行停药或改变剂量。如需调整用药，请先咨询医生。',
          tags: ['停药', '医嘱'],
        ),
        FAQQuestion(
          id: 'q14',
          question: '中药和西药可以一起吃吗？',
          answer: '请在服用前咨询医生，告知医生正在服用的所有药物，包括中药、保健品等，避免药物相互作用。',
          tags: ['中药', '西药', '相互作用'],
        ),
        FAQQuestion(
          id: 'q15',
          question: '如何正确储存药物？',
          answer: '药物应储存在阴凉干燥处，避免阳光直射和高温潮湿环境。部分药物需要冷藏。请按照药品说明书的要求储存。',
          tags: ['储存', '药物'],
        ),
      ],
    ),
    FAQCategory(
      id: 'recovery',
      name: '康复训练',
      icon: '🏃',
      questions: [
        FAQQuestion(
          id: 'q16',
          question: '什么时候开始康复训练？',
          answer: '康复训练的开始时间取决于手术类型。一般在术后1-2周开始，具体请遵循康复医生的指导。',
          tags: ['康复', '训练'],
        ),
        FAQQuestion(
          id: 'q17',
          question: '康复训练强度如何把握？',
          answer: '康复训练应循序渐进，避免过度劳累。以感觉轻微疲劳但不疼痛为宜。如果训练后出现持续疼痛或肿胀加重，请减少强度并咨询医生。',
          tags: ['强度', '训练'],
        ),
        FAQQuestion(
          id: 'q18',
          question: '可以在家做康复训练吗？',
          answer: '可以，但建议在康复医生指导下进行。医生会根据你的情况制定个性化的康复计划。请严格按照计划执行。',
          tags: ['在家', '康复'],
        ),
        FAQQuestion(
          id: 'q19',
          question: '康复训练需要多长时间？',
          answer: '康复训练的时长因人而异，可能需要几周甚至几个月。请保持耐心，坚持训练，定期复查评估进度。',
          tags: ['时长', '坚持'],
        ),
        FAQQuestion(
          id: 'q20',
          question: '康复期间可以工作吗？',
          answer: '取决于工作性质和恢复情况。一般建议术后至少休息2-4周，然后根据身体状况和医生建议逐步恢复工作。',
          tags: ['工作', '恢复'],
        ),
      ],
    ),
    FAQCategory(
      id: 'emotion',
      name: '情绪调节',
      icon: '💝',
      questions: [
        FAQQuestion(
          id: 'q21',
          question: '术后感到焦虑怎么办？',
          answer: '术后焦虑是正常的。可以尝试深呼吸、冥想、听音乐等方式放松。如果焦虑严重影响生活，请寻求家人支持或咨询心理医生。',
          tags: ['焦虑', '情绪'],
        ),
        FAQQuestion(
          id: 'q22',
          question: '如何保持积极心态？',
          answer: '保持积极心态有助于康复。可以设定小目标、庆祝每一个进步、与家人朋友交流、关注康复好消息。相信自己一定能康复！',
          tags: ['积极', '心态'],
        ),
        FAQQuestion(
          id: 'q23',
          question: '感到孤独怎么办？',
          answer: '术后感到孤独很常见。可以多与家人朋友沟通，加入康复群与病友交流，也可以寻求专业心理咨询师的帮助。',
          tags: ['孤独', '交流'],
        ),
        FAQQuestion(
          id: 'q24',
          question: '如何应对康复过程中的挫折？',
          answer: '康复过程中遇到挫折是正常的。请保持耐心，调整心态，及时与医生沟通调整康复计划。每一次挫折都是成长的机会。',
          tags: ['挫折', '耐心'],
        ),
        FAQQuestion(
          id: 'q25',
          question: '家人应该如何支持患者？',
          answer: '家人的支持对患者康复非常重要。请给予耐心陪伴、细心照顾、积极鼓励，帮助患者保持信心，共同度过康复期。',
          tags: ['家人', '支持'],
        ),
      ],
    ),
  ];

  static List<FAQCategory> getAllCategories() {
    return _categories;
  }

  static FAQCategory? getCategory(String id) {
    return _categories.firstWhere((c) => c.id == id, orElse: () => _categories[0]);
  }

  static List<FAQQuestion> searchFAQ(String query) {
    query = query.trim().toLowerCase();
    if (query.isEmpty) {
      return _categories.expand((c) => c.questions).toList();
    }

    final results = <FAQQuestion>[];
    for (final category in _categories) {
      for (final question in category.questions) {
        if (question.question.toLowerCase().contains(query) ||
            question.answer.toLowerCase().contains(query)) {
          results.add(question);
        }
      }
    }
    return results;
  }

  static List<String> getAllTags() {
    final tags = <String>{};
    for (final category in _categories) {
      for (final question in category.questions) {
        tags.addAll(question.tags);
      }
    }
    return tags.toList();
  }

  static List<FAQQuestion> getQuestionsByTag(String tag) {
    final results = <FAQQuestion>[];
    for (final category in _categories) {
      for (final question in category.questions) {
        if (question.tags.contains(tag)) {
          results.add(question);
        }
      }
    }
    return results;
  }
}

class FAQCategory {
  final String id;
  final String name;
  final String icon;
  final List<FAQQuestion> questions;

  FAQCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.questions,
  });
}

class FAQQuestion {
  final String id;
  final String question;
  final String answer;
  final List<String> tags;

  FAQQuestion({
    required this.id,
    required this.question,
    required this.answer,
    required this.tags,
  });
}