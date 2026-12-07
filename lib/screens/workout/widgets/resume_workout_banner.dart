import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/storage_service.dart';
import '../workout_session_screen.dart';

class ResumeWorkoutBanner extends StatelessWidget {
  const ResumeWorkoutBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: StorageService.instance.settingsBox.listenable(
        keys: const ['workout_draft'],
      ),
      builder: (context, _, _) {
        final draft = StorageService.instance.getWorkoutDraft();
        if (draft == null) return const SizedBox.shrink();

        final count = draft.exerciseIds.length;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.gym.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.gym.withValues(alpha: 0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.fitness_center, color: AppColors.gym),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Workout in Progress',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$count exercise${count == 1 ? '' : 's'} saved',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => StorageService.instance.clearWorkoutDraft(),
                  child: const Text('Discard'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkoutSessionScreen(draftSession: draft),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gym,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Resume'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
