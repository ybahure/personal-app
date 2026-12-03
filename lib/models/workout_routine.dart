import 'package:hive_ce/hive_ce.dart';

part 'workout_routine.g.dart';

@HiveType(typeId: 10)
class WorkoutRoutine extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> exerciseIds;

  @HiveField(3)
  final int color;

  @HiveField(4)
  final List<String> targetMuscles;

  WorkoutRoutine({
    required this.id,
    required this.name,
    required this.exerciseIds,
    required this.color,
    this.targetMuscles = const [],
  });

  /// Estimated duration in minutes (assuming ~3 mins per exercise)
  int get estimatedDuration => exerciseIds.length * 3;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'exerciseIds': exerciseIds,
    'color': color,
    'targetMuscles': targetMuscles,
  };

  factory WorkoutRoutine.fromJson(Map<String, dynamic> json) => WorkoutRoutine(
    id: json['id'] as String,
    name: json['name'] as String,
    exerciseIds: List<String>.from(json['exerciseIds'] ?? []),
    color: (json['color'] as num?)?.toInt() ?? 0xFF000000,
    targetMuscles: List<String>.from(json['targetMuscles'] ?? []),
  );
}
