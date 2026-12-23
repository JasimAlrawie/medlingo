import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';

class StreakCalendarHeatmap extends StatelessWidget {
  const StreakCalendarHeatmap({super.key, required this.activities});

  final List<DailyActivityData> activities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byDate = {for (final a in activities) a.dateKey: a.xpEarned};
    final now = DateTime.now();
    final days = List.generate(
      42,
      (i) => now.subtract(Duration(days: 41 - i)),
    );

    Color colorForXp(int xp) {
      if (xp <= 0) {
        return Theme.of(context).colorScheme.surfaceContainerHighest;
      }
      if (xp < 30) return AppColors.primaryTeal.withValues(alpha: 0.35);
      if (xp < 60) return AppColors.primaryTeal.withValues(alpha: 0.65);
      return AppColors.primaryTeal;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.streakHeatmap, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, idx) {
                final key = toLocalDateKey(days[idx]);
                final xp = byDate[key] ?? 0;
                return Tooltip(
                  message: '$key: $xp XP',
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorForXp(xp),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
