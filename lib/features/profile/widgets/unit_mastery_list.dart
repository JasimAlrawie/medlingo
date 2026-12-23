import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';

class UnitMasteryList extends StatelessWidget {
  const UnitMasteryList({
    super.key,
    required this.units,
    required this.lessons,
    required this.completions,
  });

  final List<Unit> units;
  final List<Lesson> lessons;
  final List<LessonCompletion> completions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final doneIds = completions.map((c) => c.lessonId).toSet();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.unitMastery, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...units.map((u) {
              final unitLessons = lessons.where((l) => l.unitId == u.id).toList();
              final done = unitLessons.where((l) => doneIds.contains(l.id)).length;
              final total = unitLessons.isEmpty ? 1 : unitLessons.length;
              final color = AppColors.fromHex(u.colorHex);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isAr ? u.titleAr : u.titleEn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text('$done / $total',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: done / total,
                        minHeight: 8,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
