import 'package:hive_ce/hive_ce.dart';

part 'achievement.g.dart';

@HiveType(typeId: 14)
class Achievement extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String badgeId;

  @HiveField(2)
  final DateTime dateUnlocked;

  @HiveField(3)
  bool hasViewed;

  Achievement({
    required this.id,
    required this.badgeId,
    required this.dateUnlocked,
    this.hasViewed = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'badgeId': badgeId,
    'dateUnlocked': dateUnlocked.toIso8601String(),
    'hasViewed': hasViewed,
  };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'] as String,
    badgeId: json['badgeId'] as String,
    dateUnlocked: DateTime.parse(json['dateUnlocked'] as String),
    hasViewed: json['hasViewed'] as bool? ?? false,
  );
}
