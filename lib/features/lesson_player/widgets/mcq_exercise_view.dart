import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/audio_icon_button.dart';
import '../../../core/widgets/ltr_medical_text.dart';

class McqExerciseView extends StatelessWidget {
  const McqExerciseView({
    super.key,
    required this.targetTerm,
    required this.options,
    required this.enToAr,
    required this.selectedId,
    required this.locked,
    required this.onSelect,
  });

  final Term targetTerm;
  final List<Term> options;
  final bool enToAr;
  final int? selectedId;
  final bool locked;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (enToAr) ...[
                  LtrMedicalText(
                    targetTerm.termEn,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  LtrMedicalText(
                    targetTerm.ipa,
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AudioIconButton(text: targetTerm.termEn),
                      const SizedBox(width: 8),
                      AudioIconButton(text: targetTerm.termEn, slow: true),
                    ],
                  ),
                ] else ...[
                  Text(
                    targetTerm.termAr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...options.map((opt) {
          final isSelected = selectedId == opt.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: locked ? null : () => onSelect(opt.id),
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
                child: enToAr
                    ? Text(
                        opt.termAr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      )
                    : Center(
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
