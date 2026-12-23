import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/quest_definitions.dart';
import '../gamification_providers.dart';
import '../gamification_service.dart';

class DailyQuestsCard extends ConsumerWidget {
  const DailyQuestsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final questsAsync = ref.watch(todayQuestsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Symbols.task_alt_rounded, color: AppColors.primaryTeal),
                const SizedBox(width: 8),
                Text(l10n.dailyQuests, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            questsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text(e.toString()),
              data: (quests) {
                if (quests.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: quests.map((q) {
                    final def = QuestDefinition.dailyTemplates.firstWhere(
                      (t) => t.type == q.type,
                      orElse: () => QuestDefinition.dailyTemplates.first,
                    );
                    final ratio = (q.currentValue / q.targetValue).clamp(0.0, 1.0);
                    final canClaim = !q.isClaimed && q.currentValue >= q.targetValue;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr ? def.titleAr : def.titleEn,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 8,
                                    backgroundColor:
                                        Theme.of(context).colorScheme.surfaceContainerHighest,
                                    color: q.isClaimed
                                        ? AppColors.correctEmerald
                                        : AppColors.xpGold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${q.currentValue.clamp(0, q.targetValue)} / ${q.targetValue}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (q.isClaimed)
                            Chip(
                              label: Text(l10n.claimed),
                              backgroundColor:
                                  AppColors.correctEmerald.withValues(alpha: 0.14),
                            )
                          else if (canClaim)
                            FilledButton(
                              onPressed: () =>
                                  ref.read(gamificationServiceProvider).claimQuest(q),
                              child: Text('${l10n.claimReward} +${q.gemReward}'),
                            )
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Symbols.diamond_rounded,
                                    size: 16, color: AppColors.gemSky),
                                const SizedBox(width: 4),
                                Text('${q.gemReward}',
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
