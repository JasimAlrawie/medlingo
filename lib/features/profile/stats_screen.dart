import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../gamification/gamification_providers.dart';
import '../gamification/widgets/badge_grid.dart';
import '../gamification/widgets/streak_calendar_heatmap.dart';
import '../path/path_providers.dart';
import '../review/domain/sm2_scheduler.dart';
import '../review/review_providers.dart';
import 'widgets/unit_mastery_list.dart';
import 'widgets/xp_bar_chart.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(userStatsStreamProvider).valueOrNull;
    final activity = ref.watch(recentActivityProvider).valueOrNull ?? const [];
    final progress = ref.watch(allProgressProvider).valueOrNull ?? const [];
    final badges = ref.watch(unlockedBadgesProvider).valueOrNull ?? const [];
    final units = ref.watch(unitsStreamProvider).valueOrNull ?? const [];
    final lessons = ref.watch(lessonsStreamProvider).valueOrNull ?? const [];
    final completions = ref.watch(completionsStreamProvider).valueOrNull ?? const [];

    final masteredCount = progress.where((p) {
      return Sm2Scheduler.isMastered(
        Sm2State(
          repetitions: p.repetitions,
          easeFactor: p.easeFactor,
          intervalDays: p.intervalDays,
          dueDateKey: p.dueDate,
        ),
      );
    }).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navStats)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: masteredCount / AppConstants.totalExpectedTerms,
                          strokeWidth: 9,
                          color: AppColors.primaryTeal,
                          backgroundColor:
                              Theme.of(context).colorScheme.surfaceContainerHighest,
                        ),
                        Center(
                          child: Text(
                            '$masteredCount',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.masteredProgress(
                              masteredCount, AppConstants.totalExpectedTerms),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${stats?.totalXp ?? 0} XP  •  ${l10n.streakDays(stats?.currentStreak ?? 0)}',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          XpBarChart(activities: activity),
          const SizedBox(height: 12),
          StreakCalendarHeatmap(activities: activity),
          const SizedBox(height: 12),
          UnitMasteryList(
            units: units,
            lessons: lessons,
            completions: completions,
          ),
          const SizedBox(height: 12),
          BadgeGrid(unlocked: badges),
        ],
      ),
    );
  }
}
