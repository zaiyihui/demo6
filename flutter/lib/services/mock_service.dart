import 'package:dio/dio.dart';

class MockService {
  static MockService? _instance;
  factory MockService() => _instance ??= MockService._();
  MockService._();

  final Map<String, dynamic> _demoUsers = {
    'demo1': {
      'id': 1,
      'phone': '13800138001',
      'nickname': '康复助手演示用户',
      'avatar_url': null,
      'mode': 0,
      'type': 2,
      'created_at': '2024-01-15T10:00:00Z',
    },
    'demo2': {
      'id': 2,
      'phone': '13800138002',
      'nickname': '术后康复体验用户',
      'avatar_url': null,
      'mode': 0,
      'type': 2,
      'created_at': '2024-02-20T14:30:00Z',
    },
    'test1': {
      'id': 11,
      'phone': '13800138011',
      'nickname': '测试用户1',
      'avatar_url': null,
      'mode': 0,
      'type': 1,
      'created_at': '2024-03-01T09:00:00Z',
    },
    'test2': {
      'id': 12,
      'phone': '13800138012',
      'nickname': '测试用户2',
      'avatar_url': null,
      'mode': 0,
      'type': 1,
      'created_at': '2024-03-02T10:00:00Z',
    },
  };

  final Map<String, String> _passwords = {
    'demo1': 'Demo1234',
    'demo2': 'Demo1234',
    'test1': 'Test1234',
    'test2': 'Test1234',
  };

  Response successResponse(dynamic data) {
    return Response(
      requestOptions: RequestOptions(path: ''),
      statusCode: 200,
      data: {
        'code': 0,
        'message': 'success',
        'data': data,
      },
    );
  }

  Response errorResponse(String message, {int code = 400}) {
    return Response(
      requestOptions: RequestOptions(path: ''),
      statusCode: code,
      data: {
        'code': code,
        'message': message,
        'data': null,
      },
    );
  }

  Future<Response> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (_demoUsers.containsKey(username) && _passwords[username] == password) {
      final userData = _demoUsers[username]!;
      return successResponse({
        'token': 'mock_token_${username}_${DateTime.now().millisecondsSinceEpoch}',
        'refresh_token': 'mock_refresh_$username',
        'user': userData,
      });
    }
    return errorResponse('用户名或密码错误', code: 401);
  }

  Future<Response> getDashboard(int userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    return successResponse({
      'today_progress': 65,
      'total_tasks': 5,
      'completed_tasks': 3,
      'pending_tasks': 2,
      'symptom_count': 2,
      'medication_count': 3,
      'next_appointment': '2024-07-15',
      'recovery_days': 23,
      'risk_level': 'low',
      'urgent_alerts': [],
      'recent_symptoms': [
        {
          'id': 1,
          'symptom': '轻微疼痛',
          'severity': 0,
          'occurred_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
        },
        {
          'id': 2,
          'symptom': '乏力',
          'severity': 0,
          'occurred_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
        },
      ],
      'quick_actions': [
        {'id': 1, 'title': '症状记录', 'icon': 'symptom', 'count': 2},
        {'id': 2, 'title': '用药提醒', 'icon': 'medication', 'count': 1},
        {'id': 3, 'title': '康复指导', 'icon': 'guide', 'count': 0},
      ],
    });
  }

  Future<Response> getTasks(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();
    return successResponse({
      'total': 12,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'title': '服用降压药',
          'description': '每日早晨8点服用',
          'deadline': now.add(const Duration(hours: 2)).toIso8601String(),
          'status': 0,
          'is_overdue': false,
          'medication_id': 1,
        },
        {
          'id': 2,
          'user_id': userId,
          'title': '康复训练',
          'description': '上肢伸展运动15分钟',
          'deadline': now.add(const Duration(hours: 4)).toIso8601String(),
          'status': 0,
          'is_overdue': false,
          'medication_id': 0,
        },
        {
          'id': 3,
          'user_id': userId,
          'title': '伤口换药',
          'description': '按医嘱进行伤口清洁',
          'deadline': now.add(const Duration(days: 1)).toIso8601String(),
          'status': 0,
          'is_overdue': false,
          'medication_id': 0,
        },
        {
          'id': 4,
          'user_id': userId,
          'title': '复查预约',
          'description': '下周三上午9点复诊',
          'deadline': now.add(const Duration(days: 5)).toIso8601String(),
          'status': 0,
          'is_overdue': false,
          'medication_id': 0,
        },
      ],
    });
  }

  Future<Response> getSymptoms(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();
    return successResponse({
      'total': 8,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'symptom': '疼痛',
          'description': '伤口周围轻微疼痛',
          'severity': 0,
          'frequency': 1,
          'trigger': 0,
          'body_part': 'abdomen',
          'occurred_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
          'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
        },
        {
          'id': 2,
          'user_id': userId,
          'symptom': '乏力',
          'description': '全身乏力，精神不振',
          'severity': 0,
          'frequency': 2,
          'trigger': 1,
          'body_part': 'whole_body',
          'occurred_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
          'created_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
        },
        {
          'id': 3,
          'user_id': userId,
          'symptom': '头晕',
          'description': '起身时短暂头晕',
          'severity': 0,
          'frequency': 1,
          'trigger': 0,
          'body_part': 'head',
          'occurred_at': now.subtract(const Duration(days: 1)).toIso8601String(),
          'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        },
      ],
    });
  }

  Future<Response> getMedications(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'total': 5,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'name': '硝苯地平缓释片',
          'dosage': '1片',
          'frequency': '每日一次',
          'time': '08:00',
          'duration': '长期',
          'notes': '晨起空腹服用',
          'status': 1,
        },
        {
          'id': 2,
          'user_id': userId,
          'name': '阿莫西林胶囊',
          'dosage': '2粒',
          'frequency': '每日三次',
          'time': '08:00, 12:00, 18:00',
          'duration': '7天',
          'notes': '饭后服用',
          'status': 1,
        },
        {
          'id': 3,
          'user_id': userId,
          'name': '康复新液',
          'dosage': '10ml',
          'frequency': '每日三次',
          'time': '08:00, 12:00, 18:00',
          'duration': '14天',
          'notes': '口服',
          'status': 1,
        },
      ],
    });
  }

  Future<Response> getComplications(int userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return successResponse({
      'total': 3,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'name': '伤口感染',
          'risk_level': 'low',
          'description': '伤口周围出现红肿、发热可能是感染迹象',
          'warning_signs': ['伤口红肿扩大', '体温升高', '渗液增多'],
          'preventive_measures': ['保持伤口清洁', '按时换药', '避免沾水'],
          'created_at': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
        },
        {
          'id': 2,
          'user_id': userId,
          'name': '深静脉血栓',
          'risk_level': 'medium',
          'description': '长时间卧床可能导致下肢静脉血栓',
          'warning_signs': ['下肢肿胀', '皮肤温度升高', '疼痛'],
          'preventive_measures': ['适当活动', '抬高患肢', '穿戴弹力袜'],
          'created_at': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        },
        {
          'id': 3,
          'user_id': userId,
          'name': '肺部感染',
          'risk_level': 'low',
          'description': '术后肺部感染风险',
          'warning_signs': ['咳嗽', '咳痰', '呼吸困难'],
          'preventive_measures': ['深呼吸训练', '定时翻身拍背', '保持室内通风'],
          'created_at': DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
        },
      ],
    });
  }

  Future<Response> getSurgery(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'id': 1,
      'user_id': userId,
      'type': '胆囊切除术',
      'sub_type': '腹腔镜胆囊切除术',
      'hospital': '第一人民医院',
      'doctor': '张医生',
      'surgery_date': '2024-06-22',
      'discharge_date': '2024-06-28',
      'recovery_plan': '术后4周内避免重体力劳动，逐步恢复正常活动',
      'follow_up_date': '2024-07-15',
      'notes': '恢复良好，继续保持',
      'created_at': '2024-06-22T08:00:00Z',
    });
  }

  Future<Response> getProgress(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();
    final data = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      data.add({
        'date': date.toIso8601String().split('T')[0],
        'progress': 50 + (i * 5) + (DateTime.now().millisecondsSinceEpoch % 10),
        'tasks_completed': 2 + (i % 3),
        'symptoms_recorded': i % 2,
      });
    }

    return successResponse({
      'total': 30,
      'page': 1,
      'page_size': 20,
      'data': data,
      'weekly_summary': {
        'avg_progress': 68,
        'total_tasks': 14,
        'completed_tasks': 11,
        'symptoms': 3,
        'improvement': 5,
      },
    });
  }

  Future<Response> getMedicalRecords(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'total': 5,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'type': '手术记录',
          'title': '腹腔镜胆囊切除术记录',
          'content': '手术顺利完成，患者生命体征平稳，术后转入普通病房观察。',
          'doctor': '张医生',
          'hospital': '第一人民医院',
          'record_date': '2024-06-22',
          'created_at': '2024-06-22T10:00:00Z',
        },
        {
          'id': 2,
          'user_id': userId,
          'type': '复查记录',
          'title': '术后第一次复查',
          'content': '伤口愈合良好，无感染迹象，建议继续康复训练。',
          'doctor': '张医生',
          'hospital': '第一人民医院',
          'record_date': '2024-07-05',
          'created_at': '2024-07-05T09:00:00Z',
        },
      ],
    });
  }

  Future<Response> getFamilyMembers(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'total': 3,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'user_id': userId,
          'name': '李女士',
          'relationship': '配偶',
          'phone': '13900139001',
          'avatar_url': null,
          'can_view': true,
          'can_edit': true,
          'created_at': '2024-01-20T10:00:00Z',
        },
        {
          'id': 2,
          'user_id': userId,
          'name': '小王',
          'relationship': '子女',
          'phone': '13700137001',
          'avatar_url': null,
          'can_view': true,
          'can_edit': false,
          'created_at': '2024-02-15T14:00:00Z',
        },
      ],
    });
  }

  Future<Response> getRecovery(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'id': 1,
      'user_id': userId,
      'surgery_type': '胆囊切除术',
      'current_phase': '恢复期',
      'recovery_days': 23,
      'total_days': 90,
      'progress': 25,
      'milestones': [
        {'phase': '术后1周', 'goal': '伤口愈合', 'completed': true},
        {'phase': '术后2周', 'goal': '恢复饮食', 'completed': true},
        {'phase': '术后4周', 'goal': '正常活动', 'completed': false},
        {'phase': '术后3个月', 'goal': '完全康复', 'completed': false},
      ],
      'daily_goals': [
        {'id': 1, 'title': '适当活动', 'target': '30分钟', 'achieved': true},
        {'id': 2, 'title': '按时服药', 'target': '3次', 'achieved': true},
        {'id': 3, 'title': '饮食控制', 'target': '低脂饮食', 'achieved': true},
      ],
    });
  }

  Future<Response> searchTaboos(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final taboos = [
      {
        'id': 1,
        'title': '术后饮食禁忌',
        'category': '饮食',
        'content': '术后恢复期应避免辛辣刺激、油腻食物，戒烟戒酒。',
        'related_symptoms': ['恶心', '腹泻'],
        'risk_level': 'high',
      },
      {
        'id': 2,
        'title': '剧烈运动禁忌',
        'category': '活动',
        'content': '术后4周内避免剧烈运动和重体力劳动，防止伤口裂开。',
        'related_symptoms': ['疼痛', '伤口渗液'],
        'risk_level': 'high',
      },
      {
        'id': 3,
        'title': '洗澡注意事项',
        'category': '日常护理',
        'content': '拆线前避免伤口沾水，可进行擦浴。拆线后1周内洗澡建议使用防水贴。',
        'related_symptoms': ['伤口红肿'],
        'risk_level': 'medium',
      },
    ];

    final filtered = taboos.where((t) =>
        (t['title'] as String).toLowerCase().contains(query.toLowerCase()) ||
        (t['category'] as String).toLowerCase().contains(query.toLowerCase())).toList();

    return successResponse({
      'total': filtered.length,
      'page': 1,
      'page_size': 20,
      'data': filtered,
    });
  }

  Future<Response> getGuidance(int userId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return successResponse({
      'id': 1,
      'user_id': userId,
      'surgery_type': '胆囊切除术',
      'guides': [
        {
          'id': 1,
          'title': '术后饮食指导',
          'category': '饮食',
          'content': '术后初期以流食为主，逐渐过渡到半流食和普通饮食。避免高脂肪、高胆固醇食物。',
          'tips': ['少食多餐', '细嚼慢咽', '保持饮食清淡'],
        },
        {
          'id': 2,
          'title': '康复训练指导',
          'category': '运动',
          'content': '术后第2天可下床活动，进行简单的肢体锻炼。术后1周可进行散步等轻度运动。',
          'tips': ['循序渐进', '避免过度劳累', '保持正确姿势'],
        },
        {
          'id': 3,
          'title': '伤口护理指导',
          'category': '护理',
          'content': '保持伤口清洁干燥，按时换药。如出现红肿、渗液、发热等症状应及时就医。',
          'tips': ['避免搔抓伤口', '穿着宽松衣物', '定期复查'],
        },
      ],
    });
  }

  Future<Response> getFAQ() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return successResponse({
      'total': 10,
      'page': 1,
      'page_size': 20,
      'data': [
        {
          'id': 1,
          'question': '术后多久可以洗澡？',
          'answer': '拆线后1周内建议使用防水贴保护伤口，1周后可正常洗澡。',
          'category': '日常护理',
        },
        {
          'id': 2,
          'question': '术后饮食需要注意什么？',
          'answer': '术后初期以流食为主，逐渐过渡。避免辛辣、油腻、生冷食物，戒烟戒酒。',
          'category': '饮食',
        },
        {
          'id': 3,
          'question': '出现疼痛怎么办？',
          'answer': '轻微疼痛可自行缓解，如疼痛剧烈或持续不缓解，请及时联系医生。',
          'category': '症状',
        },
        {
          'id': 4,
          'question': '多久可以恢复正常工作？',
          'answer': '一般术后2-4周可恢复轻度工作，具体根据手术类型和个人恢复情况而定。',
          'category': '恢复',
        },
      ],
    });
  }

  Future<Response> getEmotionalSupport(int userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return successResponse({
      'id': 1,
      'user_id': userId,
      'mood_score': 75,
      'suggestions': [
        {
          'id': 1,
          'type': 'relaxation',
          'title': '深呼吸练习',
          'description': '每天进行5分钟深呼吸，帮助放松身心。',
        },
        {
          'id': 2,
          'type': 'activity',
          'title': '听舒缓音乐',
          'description': '听一些舒缓的音乐有助于缓解焦虑情绪。',
        },
        {
          'id': 3,
          'type': 'social',
          'title': '与家人沟通',
          'description': '多与家人朋友交流，分享感受有助于情绪调节。',
        },
      ],
      'daily_message': '今天是康复的第23天，你做得很好！保持积极心态，继续加油！',
    });
  }

  Future<Response> getProfile(int userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    for (final entry in _demoUsers.entries) {
      if (entry.value['id'] == userId) {
        return successResponse(entry.value);
      }
    }
    return successResponse(_demoUsers['demo1']);
  }

  Future<Response> switchMode(int userId, int mode) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return successResponse({'success': true, 'mode': mode});
  }

  Future<Response> updateProfile(int userId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return successResponse({'success': true});
  }

  Future<Response> submitSymptom(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return successResponse({
      'success': true,
      'id': 100,
      'message': '症状记录成功',
    });
  }

  Future<Response> completeTask(int taskId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return successResponse({'success': true});
  }
}
