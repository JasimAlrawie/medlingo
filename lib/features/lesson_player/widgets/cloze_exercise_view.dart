import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ltr_medical_text.dart';

class ClozeExerciseView extends StatefulWidget {
  const ClozeExerciseView({
    super.key,
    required this.targetTerm,
    required this.blankedSentence,
    required this.options,
    required this.selectedId,
    required this.locked,
    required this.onSelect,
  });

  final Term targetTerm;
  final String blankedSentence;
  final List<Term> options;
  final int? selectedId;
  final bool locked;
  final ValueChanged<int> onSelect;

  @override
  State<ClozeExerciseView> createState() => _ClozeExerciseViewState();
}

class _ClozeExerciseViewState extends State<ClozeExerciseView> {
  bool _showHint = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.clozePrompt,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                LtrMedicalText(
                  widget.blankedSentence,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 10),
                if (_showHint)
                  Text(
                    widget.targetTerm.exampleAr,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  )
                else
                  TextButton(
                    onPressed: () => setState(() => _showHint = true),
                    child: Text(l10n.showHint),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...widget.options.map((opt) {
          final isSelected = widget.selectedId == opt.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: widget.locked ? null : () => widget.onSelect(opt.id),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryTeal.withValues(alpha: 0.14)
                      : scheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryTeal : scheme.outlineVariant,
                    width: isSelected ? 2.2 : 1.2,
                  ),
                ),
                child: Center(
                  child: LtrMedicalText(
                    opt.termEn,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
