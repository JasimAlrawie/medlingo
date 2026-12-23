import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/term_models.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ltr_medical_text.dart';

class RootBuilderExerciseView extends StatelessWidget {
  const RootBuilderExerciseView({
    super.key,
    required this.targetTerm,
    required this.bank,
    required this.selectedIndices,
    required this.locked,
    required this.onToggleIndex,
  });

  final Term targetTerm;
  final List<RootPart> bank;
  final List<int> selectedIndices;
  final bool locked;
  final ValueChanged<int> onToggleIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.rootBuilderPrompt,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              targetTerm.termAr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Selected assembly slot (strictly LTR)
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: selectedIndices.map((idx) {
                final part = bank[idx];
                final color = AppColors.rootTypeColor(part.type);
                return ActionChip(
                  onPressed: locked ? null : () => onToggleIndex(idx),
                  backgroundColor: color.withValues(alpha: 0.16),
                  side: BorderSide(color: color),
                  label: LtrMedicalText(
                    part.part,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Bank of choices (strictly LTR)
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: List.generate(bank.length, (idx) {
              final isUsed = selectedIndices.contains(idx);
              final part = bank[idx];
              final color = AppColors.rootTypeColor(part.type);
              return ActionChip(
                onPressed: (locked || isUsed) ? null : () => onToggleIndex(idx),
                backgroundColor: isUsed ? scheme.surfaceContainerHighest : scheme.surface,
                side: BorderSide(
                  color: isUsed ? Colors.transparent : color.withValues(alpha: 0.6),
                ),
                label: LtrMedicalText(
                  part.part,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isUsed ? Colors.transparent : color,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
