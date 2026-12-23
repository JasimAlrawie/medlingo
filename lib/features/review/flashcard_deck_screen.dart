import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/database/app_database.dart';
import '../../core/database/term_models.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/audio_icon_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/ltr_medical_text.dart';
import '../../core/widgets/root_chip_row.dart';
import '../gamification/gamification_service.dart';
import 'domain/sm2_scheduler.dart';

class FlashcardDeckScreen extends ConsumerStatefulWidget {
  const FlashcardDeckScreen({super.key});

  @override
  ConsumerState<FlashcardDeckScreen> createState() => _FlashcardDeckScreenState();
}

class _FlashcardDeckScreenState extends ConsumerState<FlashcardDeckScreen> {
  List<Term> _deck = [];
  int _index = 0;
  bool _flipped = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDue();
  }

  Future<void> _loadDue() async {
    final db = ref.read(appDatabaseProvider);
    final due = await db.getDueProgress(DateTime.now());
    List<Term> terms;
    if (due.isNotEmpty) {
      terms = await db.getTermsByIds(due.map((e) => e.termId).toList());
    } else {
      final all = await db.getAllTerms();
      terms = all.take(15).toList();
    }
    if (mounted) {
      setState(() {
        _deck = terms;
        _index = 0;
        _flipped = false;
        _loading = false;
      });
    }
  }

  Future<void> _grade(ReviewGrade grade) async {
    final term = _deck[_index];
    await ref
        .read(gamificationServiceProvider)
        .recordSrsReview(termId: term.id, grade: grade);
    if (!mounted) return;
    setState(() {
      _index += 1;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcards)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _index >= _deck.length
              ? EmptyStateView(
                  icon: Symbols.check_circle_rounded,
                  message: l10n.noDueTerms,
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('${_index + 1} / ${_deck.length}',
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _flipped = !_flipped),
                          child: Card(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: _buildCardBody(
                                  context,
                                  _deck[_index],
                                  isAr,
                                  l10n,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_flipped)
                        Row(
                          children: [
                            Expanded(
                              child: _GradeButton(
                                label: l10n.again,
                                color: AppColors.wrongCrimson,
                                onTap: () => _grade(ReviewGrade.again),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _GradeButton(
                                label: l10n.hard,
                                color: AppColors.almostAmber,
                                onTap: () => _grade(ReviewGrade.hard),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _GradeButton(
                                label: l10n.good,
                                color: AppColors.primaryTeal,
                                onTap: () => _grade(ReviewGrade.good),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _GradeButton(
                                label: l10n.easy,
                                color: AppColors.correctEmerald,
                                onTap: () => _grade(ReviewGrade.easy),
                              ),
                            ),
                          ],
                        )
                      else
                        FilledButton(
                          onPressed: () => setState(() => _flipped = true),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: Text(l10n.tapToFlip),
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCardBody(
    BuildContext context,
    Term term,
    bool isAr,
    AppLocalizations l10n,
  ) {
    final roots = RootPart.parseList(term.rootsJson);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LtrMedicalText(
          term.termEn,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        LtrMedicalText(
          term.ipa,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AudioIconButton(text: term.termEn),
            const SizedBox(width: 8),
            AudioIconButton(text: term.termEn, slow: true),
          ],
        ),
        if (_flipped) ...[
          const SizedBox(height: 24),
          Text(
            term.termAr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            isAr ? term.definitionAr : term.definitionEn,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          RootChipRow(roots: roots, isArabic: isAr, compact: true),
        ],
      ],
    );
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
