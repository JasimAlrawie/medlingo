import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ltr_medical_text.dart';

class MatchPairsExerciseView extends StatefulWidget {
  const MatchPairsExerciseView({
    super.key,
    required this.pairs,
    required this.onAllMatched,
    required this.onMismatch,
  });

  final List<Term> pairs;
  final VoidCallback onAllMatched;
  final VoidCallback onMismatch;

  @override
  State<MatchPairsExerciseView> createState() => _MatchPairsExerciseViewState();
}

class _MatchPairsExerciseViewState extends State<MatchPairsExerciseView> {
  late List<Term> _enItems;
  late List<Term> _arItems;
  final Set<int> _matchedIds = {};
  int? _selectedEnId;
  int? _selectedArId;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _enItems = List<Term>.from(widget.pairs)..shuffle(rng);
    _arItems = List<Term>.from(widget.pairs)..shuffle(rng);
  }

  void _checkMatch() {
    if (_selectedEnId == null || _selectedArId == null) return;
    if (_selectedEnId == _selectedArId) {
      setState(() {
        _matchedIds.add(_selectedEnId!);
        _selectedEnId = null;
        _selectedArId = null;
      });
      if (_matchedIds.length == widget.pairs.length) {
        widget.onAllMatched();
      }
    } else {
      widget.onMismatch();
      setState(() {
        _selectedEnId = null;
        _selectedArId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.matchPairsPrompt,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: _enItems.map((t) {
                  final matched = _matchedIds.contains(t.id);
                  final selected = _selectedEnId == t.id;
                  return _MatchCard(
                    matched: matched,
                    selected: selected,
                    onTap: matched
                        ? null
                        : () {
                            setState(() => _selectedEnId = t.id);
                            _checkMatch();
                          },
                    child: LtrMedicalText(
                      t.termEn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: _arItems.map((t) {
                  final matched = _matchedIds.contains(t.id);
                  final selected = _selectedArId == t.id;
                  return _MatchCard(
                    matched: matched,
                    selected: selected,
                    onTap: matched
                        ? null
                        : () {
                            setState(() => _selectedArId = t.id);
                            _checkMatch();
                          },
                    child: Text(
                      t.termAr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.matched,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool matched;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: matched
                ? AppColors.correctEmerald.withValues(alpha: 0.14)
                : (selected
                    ? AppColors.primaryTeal.withValues(alpha: 0.16)
                    : scheme.surface),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: matched
                  ? AppColors.correctEmerald
                  : (selected ? AppColors.primaryTeal : scheme.outlineVariant),
              width: (matched || selected) ? 2 : 1,
            ),
          ),
          child: Opacity(opacity: matched ? 0.5 : 1.0, child: child),
        ),
      ),
    );
  }
}
