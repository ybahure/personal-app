import 'package:flutter_test/flutter_test.dart';
import 'package:fitprint/models/achievement.dart';
import 'package:fitprint/models/activity_log.dart';
import 'package:fitprint/models/body_metrics.dart';
import 'package:fitprint/models/coffee_log.dart';
import 'package:fitprint/models/day_log.dart';
import 'package:fitprint/models/run_log.dart';
import 'package:fitprint/models/sleep_log.dart';
import 'package:fitprint/models/user_profile.dart';
import 'package:fitprint/models/workout_routine.dart';
import 'package:fitprint/models/workout_session.dart';

void main() {
  group('Hive model JSON round-trip serialization', () {
    test('DayLog preserves steps, walkDistanceKm, plankSeconds, pushupsCount, and links', () {
      final original = DayLog(
        id: 'day-1',
        date: DateTime(2026, 12, 3),
        activities: [ActivityType.gym, ActivityType.basketball],
        sessionId: 'sess-1',
        runLogId: 'run-1',
        steps: 10432,
        walkDistanceKm: 7.85,
        plankSeconds: 90,
        pushupsCount: 40,
      );

      final restored = DayLog.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.date, original.date);
      expect(restored.activities, original.activities);
      expect(restored.sessionId, 'sess-1');
      expect(restored.runLogId, 'run-1');
      expect(restored.steps, 10432);
      expect(restored.walkDistanceKm, closeTo(7.85, 0.001));
      expect(restored.plankSeconds, 90);
      expect(restored.pushupsCount, 40);
    });

    test('UserProfile preserves dailyStepGoal, dailyWalkKmGoal, age, and gender', () {
      final original = UserProfile(
        name: 'Yash',
        age: 27,
        height: 178,
        weight: 74.5,
        gender: 'Male',
        weeklyGoal: 5,
        weightUnit: 'kg',
        birthDate: DateTime(1999, 5, 10),
        dailyStepGoal: 12000,
        dailyWalkKmGoal: 8.5,
      );

      final restored = UserProfile.fromJson(original.toJson());
      expect(restored.name, 'Yash');
      expect(restored.age, 27);
      expect(restored.gender, 'Male');
      expect(restored.weeklyGoal, 5);
      expect(restored.weightUnit, 'kg');
      expect(restored.birthDate, DateTime(1999, 5, 10));
      expect(restored.dailyStepGoal, 12000);
      expect(restored.dailyWalkKmGoal, closeTo(8.5, 0.001));
    });

    test('SleepLog, BodyMetrics, WorkoutSession, ActivityLog, Achievement, RunLog, WorkoutRoutine, CoffeeLog round-trip', () {
      final sleep = SleepLog.fromJson(
        SleepLog(
          id: 's1',
          date: DateTime(2026, 12, 3),
          bedtime: DateTime(2026, 12, 2, 23, 0),
          wakeTime: DateTime(2026, 12, 3, 7, 0),
          avoidedScreentime: true,
          quality: 8,
          mood: 'Rested',
          notes: 'Good',
          morningErection: 4,
          period: false,
        ).toJson(),
      );
      expect(sleep.morningErection, 4);
      expect(sleep.period, false);

      final metrics = BodyMetrics.fromJson(
        BodyMetrics(
          id: 'm1',
          date: DateTime(2026, 12, 3),
          weight: 74.0,
          bmi: 23.4,
          minerals: 3.8,
          waistHipRatio: 0.85,
        ).toJson(),
      );
      expect(metrics.bmi, closeTo(23.4, 0.001));
      expect(metrics.minerals, closeTo(3.8, 0.001));
      expect(metrics.waistHipRatio, closeTo(0.85, 0.001));

      final session = WorkoutSession.fromJson(
        WorkoutSession(
          id: 'ws1',
          date: DateTime(2026, 12, 3),
          targetMuscleGroups: ['back'],
          exerciseIds: ['ex1'],
          completed: true,
          performance: {
            'ex1': [WorkoutSet(weightLbs: 110.2, weightKg: 50.0, reps: 10)],
          },
        ).toJson(),
      );
      expect(session.performance['ex1']!.first.weightKg, 50.0);
      expect(session.performance['ex1']!.first.reps, 10);

      final activity = ActivityLog.fromJson(
        ActivityLog(
          id: 'a1',
          date: DateTime(2026, 12, 3),
          type: ActivityType.hockey,
          durationMinutes: 60,
          perceivedEffort: 7,
          notes: 'Match',
        ).toJson(),
      );
      expect(activity, isNotNull);
      expect(activity!.type, ActivityType.hockey);

      final ach = Achievement.fromJson(
        Achievement(
          id: 'ach1',
          badgeId: 'first_workout',
          dateUnlocked: DateTime(2026, 12, 3),
          hasViewed: true,
        ).toJson(),
      );
      expect(ach.hasViewed, isTrue);

      final run = RunLog.fromJson(
        RunLog(
          id: 'r1',
          date: DateTime(2026, 12, 3),
          distanceKm: 5.02,
          durationSeconds: 1714,
          elevationGain: 125,
          source: 'strava',
        ).toJson(),
      );
      expect(run.elevationGain, 125);

      final routine = WorkoutRoutine.fromJson(
        WorkoutRoutine(
          id: 'rt1',
          name: 'Pull',
          exerciseIds: ['ex1'],
          color: 0xFF2196F3,
          targetMuscles: ['back'],
        ).toJson(),
      );
      expect(routine.targetMuscles, ['back']);

      final coffee = CoffeeLog.fromJson(
        CoffeeLog(
          id: 'c1',
          date: DateTime(2026, 12, 3),
          brand: 'Blue Tokai',
          roastLevel: 'Medium',
          rating: 5,
        ).toJson(),
      );
      expect(coffee.brand, 'Blue Tokai');
      expect(coffee.rating, 5);
    });
  });
}
