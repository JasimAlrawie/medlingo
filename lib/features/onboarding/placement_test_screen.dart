import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ltr_medical_text.dart';
import 'onboarding_controller.dart';

class PlacementTestScreen extends ConsumerStatefulWidget {
  const PlacementTestScreen({super.key});

  @override
  ConsumerState<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends ConsumerState<PlacementTestScreen> {
  List<_PlacementQuestion> _questions = [];
  int _index = 0;
  int _correct = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final db = ref.read(appDatabaseProvider);
    final terms = await db.getAllTerms();
    final rng = Random();
    final samplePool = List<Term>.from(terms.take(400))..shuffle(rng);
    final selected = samplePool.take(12).toList();

    final built = selected.map((target) {
      final distractors = terms
          .where((t) => t.unitId == target.unitId && t.id != target.id)
          .toList()
        ..shuffle(rng);
      final opts = [target, ...distractors.take(3)]..shuffle(rng);
      return _PlacementQuestion(target: target, options: opts);
    }).toList();

    if (mounted) {
      setState(() {
        _questions = built;
        _loading = false;
      });
    }
  }

  Future<void> _answer(Term chosen) async {
    final q = _questions[_index];
    if (chosen.id == q.target.id) {
      _correct += 1;
    }

    if (_index + 1 >= _questions.length) {
      int unlockUnit = 1;
      if (_correct >= 10) {
        unlockUnit = 4;
      } else if (_correct >= 7) {
        unlockUnit = 3;
      } else if (_correct >= 4) {
        unlockUnit = 2;
      }
      await ref.read(onboardingControllerProvider).applyPlacementUnlock(unlockUnit);
      if (!mounted) return;
      context.go('/learn');
      return;
    }

    setState(() => _index += 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final q = _questions[_index];
    final progress = (_index + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.takePlacementTest),
        actions: [
          TextButton(
            onPressed: () => context.go('/learn'),
            child: Text(l10n.skipForNow),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: AppColors.primaryTeal,
              ),
            ),
            const SizedBox(height: 8),
            Text('${_index + 1} / ${_questions.length}', textAlign: TextAlign.end),
            const SizedBox(height: 28),
            Center(
              child: LtrMedicalText(
                q.target.termEn,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(height: 32),
            ...q.options.map((opt) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton(
                  onPressed: () => _answer(opt),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    opt.termAr,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PlacementQuestion {
  const _PlacementQuestion({required this.target, required this.options});
  final Term target;
  final List<Term> options;
}
