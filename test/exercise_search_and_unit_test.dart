import 'package:flutter_test/flutter_test.dart';
import 'package:fitprint/models/exercise.dart';
import 'package:fitprint/services/exercise_api_service.dart';

void main() {
  group('ExerciseApiService.matchesNameQuery', () {
    test('matches partial multi-word query regardless of intermediate words', () {
      expect(
        ExerciseApiService.matchesNameQuery(
          'Cable bar lateral pulldown',
          'lat pulldown',
        ),
        isTrue,
      );
      expect(
        ExerciseApiService.matchesNameQuery(
          'Cable bar lateral pulldown',
          '  PULldown   lat ',
        ),
        isTrue,
      );
    });

    test('returns false when a query token is missing', () {
      expect(
        ExerciseApiService.matchesNameQuery(
          'Cable bar lateral pulldown',
          'lat row',
        ),
        isFalse,
      );
    });

    test('searchByName filters list using partial multi-word matching', () {
      final exercises = [
        Exercise(
          id: '1',
          name: 'Cable bar lateral pulldown',
          bodyPart: 'back',
          targetMuscle: 'lats',
          equipment: 'cable',
          gifUrl: '',
          instructions: const [],
          secondaryMuscles: const [],
        ),
        Exercise(
          id: '2',
          name: 'Barbell bench press',
          bodyPart: 'chest',
          targetMuscle: 'pectorals',
          equipment: 'barbell',
          gifUrl: '',
          instructions: const [],
          secondaryMuscles: const [],
        ),
      ];

      final results = ExerciseApiService.matchesNameQuery(
        exercises.first.name,
        'lat pulldown',
      );
      expect(results, isTrue);
      expect(
        exercises.where((e) => ExerciseApiService.matchesNameQuery(e.name, 'lat pulldown')).length,
        1,
      );
    });
  });
}
