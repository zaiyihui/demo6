/// 医嘱记录类型
enum MedicalRecordType {
  image, // 图片
  pdf,  // PDF
  voice, // 语音
}

/// 医嘱记录模型
class MedicalRecord {
  final int id;
  final int userId;
  final MedicalRecordType recordType;
  final String fileUrl;
  final String originalText;
  final ParsedResultData? parsedResult;
  final int rehabCycle;
  final String status;
  final DateTime? parsedAt;
  final DateTime createdAt;

  MedicalRecord({
    required this.id,
    required this.userId,
    required this.recordType,
    required this.fileUrl,
    required this.originalText,
    this.parsedResult,
    required this.rehabCycle,
    required this.status,
    this.parsedAt,
    required this.createdAt,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      recordType: _parseRecordType(json['record_type']),
      fileUrl: json['file_url'] ?? '',
      originalText: json['original_text'] ?? '',
      parsedResult: json['parsed_result'] != null
          ? ParsedResultData.fromJson(json['parsed_result'])
          : null,
      rehabCycle: json['rehab_cycle'] ?? 0,
      status: json['status'] ?? 'pending',
      parsedAt: json['parsed_at'] != null
          ? DateTime.parse(json['parsed_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  static MedicalRecordType _parseRecordType(int? type) {
    switch (type) {
      case 1:
        return MedicalRecordType.image;
      case 2:
        return MedicalRecordType.pdf;
      case 3:
        return MedicalRecordType.voice;
      default:
        return MedicalRecordType.image;
    }
  }

  String get recordTypeName {
    switch (recordType) {
      case MedicalRecordType.image:
        return '图片';
      case MedicalRecordType.pdf:
        return 'PDF';
      case MedicalRecordType.voice:
        return '语音';
    }
  }
}

/// 解析结果数据
class ParsedResultData {
  final int rehabCycle;
  final List<String> dietTaboos;
  final List<MedicationItem> medications;
  final String exerciseLimit;
  final String recheckTime;
  final List<AdviceItem> advices;

  ParsedResultData({
    required this.rehabCycle,
    required this.dietTaboos,
    required this.medications,
    required this.exerciseLimit,
    required this.recheckTime,
    required this.advices,
  });

  factory ParsedResultData.fromJson(Map<String, dynamic> json) {
    return ParsedResultData(
      rehabCycle: json['rehab_cycle'] ?? 0,
      dietTaboos: (json['diet_taboos'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      medications: (json['medications'] as List<dynamic>?)
              ?.map((e) => MedicationItem.fromJson(e))
              .toList() ??
          [],
      exerciseLimit: json['exercise_limit'] ?? '',
      recheckTime: json['recheck_time'] ?? '',
      advices: (json['advices'] as List<dynamic>?)
              ?.map((e) => AdviceItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

/// 药品项
class MedicationItem {
  final String name;
  final String dosage;
  final String time;
  final String duration;

  MedicationItem({
    required this.name,
    required this.dosage,
    required this.time,
    required this.duration,
  });

  factory MedicationItem.fromJson(Map<String, dynamic> json) {
    return MedicationItem(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      time: json['time'] ?? '',
      duration: json['duration'] ?? '',
    );
  }
}

/// 核心提醒项
class AdviceItem {
  final String type;
  final String content;
  final int priority;

  AdviceItem({
    required this.type,
    required this.content,
    required this.priority,
  });

  factory AdviceItem.fromJson(Map<String, dynamic> json) {
    return AdviceItem(
      type: json['type'] ?? '',
      content: json['content'] ?? '',
      priority: json['priority'] ?? 2,
    );
  }

  String get typeName {
    switch (type) {
      case 'diet':
        return '饮食';
      case 'exercise':
        return '运动';
      case 'medication':
        return '用药';
      case 'recheck':
        return '复查';
      default:
        return '其他';
    }
  }
}

/// 医嘱详情
class ParsedAdvice {
  final int id;
  final int recordId;
  final String adviceType;
  final String content;
  final int priority;

  ParsedAdvice({
    required this.id,
    required this.recordId,
    required this.adviceType,
    required this.content,
    required this.priority,
  });

  factory ParsedAdvice.fromJson(Map<String, dynamic> json) {
    return ParsedAdvice(
      id: json['id'] ?? 0,
      recordId: json['record_id'] ?? 0,
      adviceType: json['advice_type'] ?? '',
      content: json['content'] ?? '',
      priority: json['priority'] ?? 2,
    );
  }
}
