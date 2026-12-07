import 'package:hive_ce/hive_ce.dart';

part 'day_log.g.dart';

@HiveType(typeId: 1)
enum ActivityType {
  @HiveField(0)
  gym,
  @HiveField(1)
  run,
  @HiveField(2)
  swim,
  @HiveField(3)
  football,
  @HiveField(4)
  tt,
  @HiveField(5)
  badminton,
  @HiveField(6)
  hockey,
  @HiveField(7)
  tennis,
  @HiveField(8)
  basketball,
  @HiveField(9)
  cricket,
}

@HiveType(typeId: 2)
class DayLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final List<ActivityType> activities;

  @HiveField(3)
  final String? sessionId;

  @HiveField(4)
  final String? runLogId;

  @HiveField(5)
  final int? steps;

  @HiveField(6)
  final double? walkDistanceKm;

  @HiveField(7)
  final int? plankSeconds;

  @HiveField(8)
  final int? pushupsCount;

  DayLog({
    required this.id,
    required this.date,
    required this.activities,
    this.sessionId,
    this.runLogId,
    this.steps,
    this.walkDistanceKm,
    this.plankSeconds,
    this.pushupsCount,
  });

  DayLog copyWith({
    String? id,
    DateTime? date,
    List<ActivityType>? activities,
    String? sessionId,
    String? runLogId,
    int? steps,
    double? walkDistanceKm,
    int? plankSeconds,
    int? pushupsCount,
  }) {
    return DayLog(
      id: id ?? this.id,
      date: date ?? this.date,
      activities: activities ?? this.activities,
      sessionId: sessionId ?? this.sessionId,
      runLogId: runLogId ?? this.runLogId,
      steps: steps ?? this.steps,
      walkDistanceKm: walkDistanceKm ?? this.walkDistanceKm,
      plankSeconds: plankSeconds ?? this.plankSeconds,
      pushupsCount: pushupsCount ?? this.pushupsCount,
    );
  }

  bool get hasGym => activities.contains(ActivityType.gym);
  bool get hasRun => activities.contains(ActivityType.run);
  bool get hasSwim => activities.contains(ActivityType.swim);
  bool get hasFootball => activities.contains(ActivityType.football);
  bool get hasTT => activities.contains(ActivityType.tt);
  bool get hasBadminton => activities.contains(ActivityType.badminton);
  bool get hasHockey => activities.contains(ActivityType.hockey);
  bool get hasTennis => activities.contains(ActivityType.tennis);
  bool get hasBasketball => activities.contains(ActivityType.basketball);
  bool get hasCricket => activities.contains(ActivityType.cricket);

  /// Date key for calendar lookups (yyyy-MM-dd)
  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'dateKey': dateKey,
    'date': date.toIso8601String(),
    'activities': activities.map((a) => a.index).toList(),
    if (sessionId != null) 'sessionId': sessionId,
    if (runLogId != null) 'runLogId': runLogId,
    if (steps != null) 'steps': steps,
    if (walkDistanceKm != null) 'walkDistanceKm': walkDistanceKm,
    if (plankSeconds != null) 'plankSeconds': plankSeconds,
    if (pushupsCount != null) 'pushupsCount': pushupsCount,
  };

  factory DayLog.fromJson(Map<String, dynamic> json) => DayLog(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    activities: (json['activities'] as List? ?? [])
        .whereType<int>()
        .where((i) => i >= 0 && i < ActivityType.values.length)
        .map((i) => ActivityType.values[i])
        .toList(),
    sessionId: json['sessionId'] as String?,
    runLogId: json['runLogId'] as String?,
    steps: (json['steps'] as num?)?.toInt(),
    walkDistanceKm: (json['walkDistanceKm'] as num?)?.toDouble(),
    plankSeconds: (json['plankSeconds'] as num?)?.toInt(),
    pushupsCount: (json['pushupsCount'] as num?)?.toInt(),
  );
}
