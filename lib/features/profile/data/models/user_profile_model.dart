import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_profile_model.g.dart';

@JsonSerializable()
class UserProfileModel extends Equatable {
  final String? id;
  final String? email;
  final String? name;
  final String? picture;
  final String? nickname;
  final DateTime? updatedAt;
  final DateTime? createdAt;
  final int? usedStorage;
  final int? level;
  final int? xp;
  final List<Achievement>? achievements;

  const UserProfileModel({
    this.id,
    this.email,
    this.name,
    this.picture,
    this.nickname,
    this.updatedAt,
    this.createdAt,
    this.usedStorage,
    this.level,
    this.xp,
    this.achievements,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    picture,
    nickname,
    updatedAt,
    createdAt,
    usedStorage,
    level,
    xp,
    achievements,
  ];
}

@JsonSerializable()
class Achievement extends Equatable {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int xp;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.xp,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);

  Map<String, dynamic> toJson() => _$AchievementToJson(this);

  @override
  List<Object?> get props => [id, name, description, icon, xp];
}
