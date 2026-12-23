import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/sfx_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ltr_medical_text.dart';
import '../../core/widgets/primary_3d_button.dart';
import '../gamification/gamification_service.dart';

class SpeedBlitzScreen extends ConsumerStatefulWidget {
  const SpeedBlitzScreen({super.key});

  @override
  ConsumerState<SpeedBlitzScreen> createState() => _SpeedBlitzScreenState();
}

class _SpeedBlitzScreenState extends ConsumerState<SpeedBlitzScreen> {
  final _rng = Random();
  List<Term> _pool = [];
  Term? _current;
  List<Term> _options = [];
  Timer? _timer;
  int _secondsLeft = 60;
  int _score = 0;
  bool _finished = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _setup() async {
    final terms = await ref.read(appDatabaseProvider).getAllTerms();
    if (!mounted) return;
    setState(() {
      _pool = terms;
      _loading = false;
      _score = 0;
      _secondsLeft = 60;
      _finished = false;
    });
    _nextQuestion();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        _finishRound();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  void _nextQuestion() {
    if (_pool.isEmpty) return;
    final target = _pool[_rng.nextInt(_pool.length)];
    final chosen = <int, Term>{target.id: target};
    while (chosen.length < 4 && chosen.length < _pool.length) {
      final c = _pool[_rng.nextInt(_pool.length)];
      if (c.unitId == target.unitId) chosen[c.id] = c;
    }
    final opts = chosen.values.toList()..shuffle(_rng);
    setState(() {
      _current = target;
      _options = opts;
    });
  }

  Future<void> _finishRound() async {
    setState(() => _finished = true);
    await ref.read(gamificationServiceProvider).recordBlitzResult(_score);
    await ref.read(sfxServiceProvider).playComplete();
  }

  void _pick(Term term) {
    if (_finished || _current == null) return;
    final sfx = ref.read(sfxServiceProvider);
    if (term.id == _current!.id) {
      sfx.playCorrect();
      setState(() => _score += 1);
    } else {
      sfx.playWrong();
    }
    _nextQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.speedBlitz)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _finished
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.timeUp,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${l10n.scoreLabel}: $_score',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: AppColors.primaryTeal,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text('+${_score * 3} XP',
                          style: const TextStyle(
                              color: AppColors.xpGold,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                      const SizedBox(height: 32),
                      Primary3DButton(label: l10n.playAgain, onPressed: _setup),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text('${_secondsLeft}s',
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                            backgroundColor:
                                AppColors.streakFlame.withValues(alpha: 0.14),
                          ),
                          Chip(
                            label: Text('${l10n.scoreLabel}: $_score',
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                            backgroundColor:
                                AppColors.correctEmerald.withValues(alpha: 0.14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      if (_current != null)
                        Center(
                          child: LtrMedicalText(
                            _current!.termEn,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      const SizedBox(height: 28),
                      ..._options.map((opt) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OutlinedButton(
                            onPressed: () => _pick(opt),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              opt.termAr,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700),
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
