import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/audio_icon_button.dart';

class ListeningExerciseView extends ConsumerStatefulWidget {
  const ListeningExerciseView({
    super.key,
    required this.targetTerm,
    required this.options,
    required this.selectedId,
    required this.locked,
    required this.onSelect,
  });

  final Term targetTerm;
  final List<Term> options;
  final int? selectedId;
  final bool locked;
  final ValueChanged<int> onSelect;

  @override
  ConsumerState<ListeningExerciseView> createState() =>
      _ListeningExerciseViewState();
}

class _ListeningExerciseViewState extends ConsumerState<ListeningExerciseView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ttsServiceProvider).speakEnglish(widget.targetTerm.termEn);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.listeningPrompt,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AudioIconButton(
              text: widget.targetTerm.termEn,
              label: l10n.playNormal,
            ),
            const SizedBox(width: 12),
            AudioIconButton(
              text: widget.targetTerm.termEn,
              slow: true,
              label: l10n.playSlow,
              color: AppColors.gemSky,
            ),
          ],
        ),
        const SizedBox(height: 28),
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
                child: Text(
                  opt.termAr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
