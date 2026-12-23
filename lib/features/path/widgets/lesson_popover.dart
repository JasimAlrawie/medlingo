import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/primary_3d_button.dart';

class LessonPopover extends StatelessWidget {
  const LessonPopover({
    super.key,
    required this.lesson,
    required this.color,
    required this.isCompleted,
    this.bestAccuracyPct,
  });

  final Lesson lesson;
  final Color color;
  final bool isCompleted;
  final int? bestAccuracyPct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isAr ? lesson.titleAr : lesson.titleEn,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              lesson.isBoss
                  ? '${l10n.bossReview} • 10 terms'
                  : (bestAccuracyPct != null
                      ? '${l10n.accuracy}: $bestAccuracyPct%'
                      : '10 medical terms • ~4 min'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            Primary3DButton(
              label: isCompleted ? l10n.reviewAgain : l10n.start,
              color: color,
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/lesson/${lesson.id}');
              },
            ),
          ],
        ),
      ),
    );
  }
}
