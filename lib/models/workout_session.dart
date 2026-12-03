import 'package:hive_ce/hive_ce.dart';

part 'workout_session.g.dart';

@HiveType(typeId: 3)
class WorkoutSession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final List<String> targetMuscleGroups;

  @HiveField(3)
  final List<String> exerciseIds;

  @HiveField(4)
  final bool completed;

  @HiveField(5)
  final Map<String, List<WorkoutSet>> performance;

  WorkoutSession({
    required this.id,
    required this.date,
    required this.targetMuscleGroups,
    required this.exerciseIds,
    this.completed = false,
    this.performance = const {},
  });

  WorkoutSession copyWith({
    String? id,
    DateTime? date,
    List<String>? targetMuscleGroups,
    List<String>? exerciseIds,
    bool? completed,
    Map<String, List<WorkoutSet>>? performance,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      date: date ?? this.date,
      targetMuscleGroups: targetMuscleGroups ?? this.targetMuscleGroups,
      exerciseIds: exerciseIds ?? this.exerciseIds,
      completed: completed ?? this.completed,
      performance: performance ?? this.performance,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'targetMuscleGroups': targetMuscleGroups,
    'exerciseIds': exerciseIds,
    'completed': completed,
    'performance': performance.map(
      (key, sets) => MapEntry(key, sets.map((ws) => ws.toJson()).toList()),
    ),
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    final perfData = json['performance'] as Map?;
    final perf = <String, List<WorkoutSet>>{};
    if (perfData != null) {
      for (final entry in perfData.entries) {
        perf[entry.key.toString()] = (entry.value as List)
            .map((s) => WorkoutSet.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList();
      }
    }
    return WorkoutSession(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      targetMuscleGroups: List<String>.from(json['targetMuscleGroups'] ?? []),
      exerciseIds: List<String>.from(json['exerciseIds'] ?? []),
      completed: json['completed'] as bool? ?? false,
      performance: perf,
    );
  }
}

@HiveType(typeId: 12)
class WorkoutSet extends HiveObject {
  @HiveField(0)
  final double weightLbs;

  @HiveField(1)
  final double weightKg;

  @HiveField(2)
  final int reps;

  WorkoutSet({
    required this.weightLbs,
    required this.weightKg,
    required this.reps,
  });

  Map<String, dynamic> toJson() => {
    'weightLbs': weightLbs,
    'weightKg': weightKg,
    'reps': reps,
  };

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
    weightLbs: (json['weightLbs'] as num).toDouble(),
    weightKg: (json['weightKg'] as num).toDouble(),
    reps: (json['reps'] as num).toInt(),
  );
}
