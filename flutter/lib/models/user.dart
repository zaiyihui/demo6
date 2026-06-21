/// 用户模式枚举
enum UserMode {
  standard, // 标准版
  elder,    // 长辈模式
}

/// 用户类型枚举
enum UserType {
  normal, // 普通用户
  test,   // 内测账号
  demo,   // 公开内测账号
}

/// 用户模型
class User {
  final int id;
  final String phone;
  final String nickname;
  final String? avatarUrl;
  final UserMode mode;
  final UserType type;
  final DateTime createdAt;

  User({
    required this.id,
    required this.phone,
    required this.nickname,
    this.avatarUrl,
    required this.mode,
    required this.type,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      nickname: json['nickname'] ?? '',
      avatarUrl: json['avatar_url'],
      mode: json['mode'] == 1 ? UserMode.elder : UserMode.standard,
      type: _parseUserType(json['type']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  static UserType _parseUserType(dynamic value) {
    if (value == null) return UserType.normal;
    if (value is int) {
      switch (value) {
        case 1:
          return UserType.test;
        case 2:
          return UserType.demo;
        default:
          return UserType.normal;
      }
    }
    return UserType.normal;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'nickname': nickname,
      'avatar_url': avatarUrl,
      'mode': mode == UserMode.elder ? 1 : 0,
      'type': type == UserType.test ? 1 : (type == UserType.demo ? 2 : 0),
      'created_at': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? phone,
    String? nickname,
    String? avatarUrl,
    UserMode? mode,
    UserType? type,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      mode: mode ?? this.mode,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
