import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../models/day_log.dart';
import '../../../providers/workout_provider.dart';
import '../../workout/workout_session_screen.dart';
import '../add_activity_log_screen.dart';
import '../run_import_screen.dart';
import 'log_plank_dialog.dart';
import 'log_pushups_dialog.dart';

class DashboardFab extends StatelessWidget {
  const DashboardFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'dashboardMainFab',
      onPressed: () => _showQuickLogSheet(context),
      child: const Icon(Icons.add_rounded, size: 28),
    );
  }

  void _showQuickLogSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: AppSizes.handleWidth,
                    height: AppSizes.handleHeight,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text('Quick Log', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.fitness_center_rounded,
                        label: 'Workout',
                        subtitle: 'Gym / Routine',
                        color: AppColors.gym,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _showGymOptions(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.directions_run_rounded,
                        label: 'Run',
                        subtitle: 'Manual / Strava',
                        color: AppColors.run,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RunImportScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _QuickActionTile(
                  icon: Icons.sports_rounded,
                  label: 'Log a Sport',
                  subtitle: 'Cricket, Football, Badminton, Swim & more',
                  color: AppColors.football,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _showSportsOptions(context);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.self_improvement_rounded,
                        label: 'Plank',
                        subtitle: 'Hold time',
                        color: Colors.deepPurpleAccent,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          showLogPlankDialog(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.front_hand_rounded,
                        label: 'Pushups',
                        subtitle: 'Daily reps',
                        color: Colors.orange,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          showLogPushupsDialog(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGymOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final workout = ctx.watch<WorkoutProvider>();
        final routines = workout.routines;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: AppSizes.handleWidth,
                    height: AppSizes.handleHeight,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Start Workout',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.gym.withValues(alpha: 0.15),
                    child: const Icon(Icons.add_rounded, color: AppColors.gym),
                  ),
                  title: const Text('Empty Workout'),
                  subtitle: const Text('Start from scratch'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WorkoutSessionScreen(),
                      ),
                    );
                  },
                ),
                if (routines.isNotEmpty) ...[
                  const Divider(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    child: Text(
                      'Quick Start Routine',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 112,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: routines.length,
                      itemBuilder: (_, index) {
                        final routine = routines[index];
                        return Container(
                          width: 148,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: Card(
                            color: Color(routine.color).withValues(alpha: 0.12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMd,
                              ),
                              side: BorderSide(
                                color: Color(
                                  routine.color,
                                ).withValues(alpha: 0.35),
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMd,
                              ),
                              onTap: () {
                                Navigator.of(ctx).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => WorkoutSessionScreen(
                                      initialExercises: routine.exerciseIds,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      routine.name,
                                      style: theme.textTheme.titleSmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${routine.estimatedDuration} min',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSportsOptions(BuildContext context) {
    final sports = [
      (Icons.pool, 'Swim', AppColors.swim, ActivityType.swim),
      (Icons.sports_soccer, 'Football', AppColors.football, ActivityType.football),
      (Icons.sports_tennis, 'Table Tennis', AppColors.tt, ActivityType.tt),
      (Icons.sports_tennis, 'Badminton', AppColors.badminton, ActivityType.badminton),
      (Icons.sports_hockey, 'Hockey', AppColors.hockey, ActivityType.hockey),
      (Icons.sports_tennis, 'Tennis', AppColors.tennis, ActivityType.tennis),
      (Icons.sports_basketball, 'Basketball', AppColors.basketball, ActivityType.basketball),
      (Icons.sports_cricket, 'Cricket', AppColors.cricket, ActivityType.cricket),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: AppSizes.handleWidth,
                      height: AppSizes.handleHeight,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text('Log a Sport', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.5,
                    children: sports.map((s) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddActivityLogScreen(activityType: s.$4),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: s.$3.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMd,
                            ),
                            border: Border.all(
                              color: s.$3.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(s.$1, color: s.$3, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.$2,
                                  style: theme.textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.titleSmall),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
