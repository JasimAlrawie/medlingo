import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/database/app_database.dart';
import '../../core/database/term_models.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/audio_icon_button.dart';
import '../../core/widgets/ltr_medical_text.dart';
import '../../core/widgets/root_chip_row.dart';
import '../review/review_providers.dart';

class TermDetailScreen extends ConsumerWidget {
  const TermDetailScreen({super.key, required this.termId});
  final int termId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final db = ref.watch(appDatabaseProvider);
    final progressList = ref.watch(allProgressProvider).valueOrNull ?? const [];
    final isBookmarked =
        progressList.any((p) => p.termId == termId && p.isBookmarked);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              Symbols.bookmark_rounded,
              color: isBookmarked ? AppColors.xpGold : null,
              fill: isBookmarked ? 1 : 0,
            ),
            onPressed: () => db.toggleBookmark(termId),
          ),
        ],
      ),
      body: FutureBuilder<Term?>(
        future: db.getTermById(termId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final term = snap.data;
          if (term == null) {
            return Center(child: Text(l10n.noResults));
          }
          final roots = RootPart.parseList(term.rootsJson);
          final confIds = parseConfusableIds(term.confusableIdsJson);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      LtrMedicalText(
                        term.termEn,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      LtrMedicalText(
                        '${term.ipa}  •  ${term.syllables}',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        term.termAr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppColors.primaryTeal,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AudioIconButton(text: term.termEn, label: l10n.playNormal),
                          const SizedBox(width: 10),
                          AudioIconButton(
                            text: term.termEn,
                            slow: true,
                            label: l10n.playSlow,
                            color: AppColors.gemSky,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.wordBreakdown, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              RootChipRow(roots: roots, isArabic: isAr),
              const SizedBox(height: 20),
              Text(l10n.definition, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(term.definitionAr, style: const TextStyle(fontSize: 15)),
                      const SizedBox(height: 8),
                      LtrMedicalText(
                        term.definitionEn,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(l10n.example, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LtrMedicalText(term.exampleEn,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(term.exampleAr,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          )),
                    ],
                  ),
                ),
              ),
              if (confIds.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(l10n.confusableTerms,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                FutureBuilder<List<Term>>(
                  future: db.getTermsByIds(confIds),
                  builder: (context, confSnap) {
                    final list = confSnap.data ?? const [];
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: list.map((ct) {
                        return ActionChip(
                          onPressed: () => context.push('/term/${ct.id}'),
                          label: LtrMedicalText(ct.termEn),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
