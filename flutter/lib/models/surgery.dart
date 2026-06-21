/// 手术类型
enum SurgeryType {
  heart,      // 心脏手术
  orthopedic, // 骨科手术
  neurosurgery, // 神经外科
  general,    // 普通外科
  other,      // 其他
}

/// 手术记录模型
class SurgeryRecord {
  final int id;
  final int userId;
  final String title;
  final SurgeryType type;
  final DateTime surgeryDate;
  final String hospital;
  final String doctor;
  final String description;
  final List<String> documentUrls;
  final DateTime createdAt;

  SurgeryRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.surgeryDate,
    required this.hospital,
    required this.doctor,
    required this.description,
    required this.documentUrls,
    required this.createdAt,
  });

  factory SurgeryRecord.fromJson(Map<String, dynamic> json) {
    return SurgeryRecord(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      title: json['title'] ?? '',
      type: _parseSurgeryType(json['type'] ?? 4),
      surgeryDate: DateTime.parse(json['surgery_date']),
      hospital: json['hospital'] ?? '',
      doctor: json['doctor'] ?? '',
      description: json['description'] ?? '',
      documentUrls: List<String>.from(json['document_urls'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'type': type.index,
      'surgery_date': surgeryDate.toIso8601String(),
      'hospital': hospital,
      'doctor': doctor,
      'description': description,
      'document_urls': documentUrls,
    };
  }

  static SurgeryType _parseSurgeryType(int index) {
    switch (index) {
      case 0:
        return SurgeryType.heart;
      case 1:
        return SurgeryType.orthopedic;
      case 2:
        return SurgeryType.neurosurgery;
      case 3:
        return SurgeryType.general;
      default:
        return SurgeryType.other;
    }
  }

  String get typeName {
    switch (type) {
      case SurgeryType.heart:
        return '心脏手术';
      case SurgeryType.orthopedic:
        return '骨科手术';
      case SurgeryType.neurosurgery:
        return '神经外科';
      case SurgeryType.general:
        return '普通外科';
      case SurgeryType.other:
        return '其他手术';
    }
  }
}
