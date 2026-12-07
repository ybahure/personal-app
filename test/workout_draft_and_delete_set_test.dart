import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:provider/provider.dart';
import 'package:fitprint/models/exercise.dart';
import 'package:fitprint/models/user_profile.dart';
import 'package:fitprint/models/workout_session.dart';
import 'package:fitprint/providers/profile_provider.dart';
import 'package:fitprint/screens/workout/widgets/exercise_track_card.dart';
import 'package:fitprint/services/storage_service.dart';

class _FakeProfileProvider extends ChangeNotifier implements ProfileProvider {
  @override
  UserProfile? get profile => UserProfile(
    name: 'Test',
    age: 25,
    height: 175,
    weight: 70,
    gender: 'Male',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Workout draft persistence in StorageService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fitprint_draft_test_');
      Hive.init(tempDir.path);
      final settingsBox = await Hive.openBox('settings_draft_test');
      StorageService.instance = StorageService()..settingsBox = settingsBox;
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('saveWorkoutDraft, getWorkoutDraft, and clearWorkoutDraft round-trip', () async {
      expect(StorageService.instance.getWorkoutDraft(), isNull);

      final draft = WorkoutSession(
        id: 'draft-1',
        date: DateTime(2026, 12, 7),
        targetMuscleGroups: ['back'],
        exerciseIds: ['ex-1'],
        performance: {
          'ex-1': [
            WorkoutSet(weightLbs: 110.23, weightKg: 50.0, reps: 10),
            WorkoutSet(weightLbs: 132.28, weightKg: 60.0, reps: 8),
          ],
        },
      );

      await StorageService.instance.saveWorkoutDraft(draft);
      final restored = StorageService.instance.getWorkoutDraft();
      expect(restored, isNotNull);
      expect(restored!.id, 'draft-1');
      expect(restored.exerciseIds, ['ex-1']);
      expect(restored.performance['ex-1']!.length, 2);
      expect(restored.performance['ex-1']![1].weightKg, 60.0);
      expect(restored.performance['ex-1']![1].reps, 8);

      await StorageService.instance.clearWorkoutDraft();
      expect(StorageService.instance.getWorkoutDraft(), isNull);
    });
  });

  group('ExerciseTrackCard set deletion', () {
    testWidgets('deletes an extra set and notifies onChanged', (tester) async {
      List<WorkoutSet> latestSets = [];
      final exercise = Exercise(
        id: 'ex-1',
        name: 'Bench Press',
        bodyPart: 'chest',
        targetMuscle: 'pectorals',
        equipment: 'barbell',
        gifUrl: '',
        instructions: const [],
        secondaryMuscles: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<ProfileProvider>.value(
              value: _FakeProfileProvider(),
              child: SingleChildScrollView(
                child: ExerciseTrackCard(
                  exercise: exercise,
                  index: 0,
                  initialSets: [
                    WorkoutSet(weightLbs: 110, weightKg: 50, reps: 10),
                    WorkoutSet(weightLbs: 132, weightKg: 60, reps: 8),
                  ],
                  onChanged: (sets) => latestSets = sets,
                ),
              ),
            ),
          ),
        ),
      );

      // Both sets have delete icons when count > 1
      final deleteButtons = find.byTooltip('Delete set');
      expect(deleteButtons, findsNWidgets(2));

      await tester.tap(deleteButtons.last);
      await tester.pumpAndSettle();

      expect(latestSets.length, 1);
      expect(latestSets.first.weightKg, 50);
      expect(latestSets.first.reps, 10);
      // Only 1 set left, so delete button is hidden
      expect(find.byTooltip('Delete set'), findsNothing);
    });
  });
}
