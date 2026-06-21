import 'user.dart';

/// 亲友关系
enum FamilyRelation {
  parent, // 父母
  child,  // 子女
  spouse, // 配偶
  other,  // 其他
}

/// 亲友绑定模型
class FamilyBinding {
  final int id;
  final int familyId;
  final FamilyRelation relation;
  final User? familyUser;

  FamilyBinding({
    required this.id,
    required this.familyId,
    required this.relation,
    this.familyUser,
  });

  factory FamilyBinding.fromJson(Map<String, dynamic> json) {
    return FamilyBinding(
      id: json['id'] ?? 0,
      familyId: json['family_id'] ?? 0,
      relation: _parseRelation(json['relation']),
      familyUser:
          json['family_user'] != null ? User.fromJson(json['family_user']) : null,
    );
  }

  static FamilyRelation _parseRelation(String? relation) {
    switch (relation) {
      case '父母':
        return FamilyRelation.parent;
      case '子女':
        return FamilyRelation.child;
      case '配偶':
        return FamilyRelation.spouse;
      default:
        return FamilyRelation.other;
    }
  }

  String get relationName {
    switch (relation) {
      case FamilyRelation.parent:
        return '父母';
      case FamilyRelation.child:
        return '子女';
      case FamilyRelation.spouse:
        return '配偶';
      case FamilyRelation.other:
        return '其他';
    }
  }
}
