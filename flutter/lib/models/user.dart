import 'package:hive/hive.dart';

/// 用户模式枚举
enum UserMode {
  standard,
  elder,
}

/// 用户类型枚举
enum UserType {
  normal,
  test,
  demo,
}

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String phone;
  @HiveField(2)
  final String nickname;
  @HiveField(3)
  final String? avatarUrl;
  @HiveField(4)
  final int modeIndex;
  @HiveField(5)
  final int typeIndex;
  @HiveField(6)
  final String createdAt;

  User({
    required this.id,
    required this.phone,
    required this.nickname,
    this.avatarUrl,
    required UserMode mode,
    required UserType type,
    required DateTime createdAt,
  })  : modeIndex = mode.index,
        typeIndex = type.index,
        createdAt = createdAt.toIso8601String();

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

  UserMode get mode => UserMode.values[modeIndex];
  UserType get type => UserType.values[typeIndex];
  DateTime get createdAtDateTime => DateTime.parse(createdAt);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'nickname': nickname,
      'avatar_url': avatarUrl,
      'mode': mode == UserMode.elder ? 1 : 0,
      'type': type == UserType.test ? 1 : (type == UserType.demo ? 2 : 0),
      'created_at': createdAt,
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
      createdAt: createdAt ?? createdAtDateTime,
    );
  }
}

class UserAdapter extends TypeAdapter<User> {
  @override
  User read(BinaryReader reader) {
    return User(
      id: reader.read(),
      phone: reader.read(),
      nickname: reader.read(),
      avatarUrl: reader.read(),
      mode: UserMode.values[reader.read()],
      type: UserType.values[reader.read()],
      createdAt: DateTime.parse(reader.read()),
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.write(obj.id);
    writer.write(obj.phone);
    writer.write(obj.nickname);
    writer.write(obj.avatarUrl);
    writer.write(obj.mode.index);
    writer.write(obj.type.index);
    writer.write(obj.createdAt);
  }

  @override
  int get typeId => 0;
}
