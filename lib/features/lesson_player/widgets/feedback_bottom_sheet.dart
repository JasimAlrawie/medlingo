import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ltr_medical_text.dart';
import '../../../core/widgets/primary_3d_button.dart';
import '../domain/lesson_state.dart';

class FeedbackBottomSheet extends StatelessWidget {
  const FeedbackBottomSheet({
    super.key,
    required this.status,
    required this.correctAnswer,
    required this.onContinue,
  });

  final FeedbackStatus status;
  final String correctAnswer;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (Color bg, Color fg, IconData icon, String title) = switch (status) {
      FeedbackStatus.correct => (
          AppColors.correctEmerald.withValues(alpha: 0.14),
          AppColors.correctEmerald,
          Symbols.check_circle_rounded,
          l10n.correctFeedback,
        ),
      FeedbackStatus.typoAllowed => (
          AppColors.almostAmber.withValues(alpha: 0.16),
          AppColors.almostAmber,
          Symbols.warning_rounded,
          l10n.almostFeedback,
        ),
      _ => (
          AppColors.wrongCrimson.withValues(alpha: 0.14),
          AppColors.wrongCrimson,
          Symbols.cancel_rounded,
          l10n.wrongFeedback,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: fg, size: 28, fill: 1),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            if (status != FeedbackStatus.correct && correctAnswer.isNotEmpty) ...[
              const SizedBox(height: 8),
              LtrMedicalText(
                correctAnswer,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
            const SizedBox(height: 16),
            Primary3DButton(
              label: l10n.continueBtn,
              color: fg,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
