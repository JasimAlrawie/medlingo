import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/quest_definitions.dart';

class BadgeGrid extends StatelessWidget {
  const BadgeGrid({super.key, required this.unlocked});

  final List<UnlockedBadge> unlocked;

  IconData _iconFor(String key) {
    switch (key) {
      case 'local_fire_department':
        return Symbols.local_fire_department_rounded;
      case 'workspace_premium':
        return Symbols.workspace_premium_rounded;
      case 'stars':
        return Symbols.stars_rounded;
      case 'verified':
        return Symbols.verified_rounded;
      case 'military_tech':
        return Symbols.military_tech_rounded;
      default:
        return Symbols.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final unlockedIds = unlocked.map((e) => e.badgeId).toSet();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.badges, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: BadgeDefinition.all.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, idx) {
                final b = BadgeDefinition.all[idx];
                final active = unlockedIds.contains(b.id);
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.xpGold.withValues(alpha: 0.14)
                        : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active ? AppColors.xpGold : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _iconFor(b.iconKey),
                        size: 28,
                        color: active ? AppColors.xpGold : Colors.grey,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isAr ? b.titleAr : b.titleEn,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: active ? null : Colors.grey,
                            ),
                      ),
                    ],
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
