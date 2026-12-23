import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/prefs_service.dart';
import '../../core/widgets/primary_3d_button.dart';
import '../gamification/gamification_providers.dart';
import 'domain/exercise.dart';
import 'domain/lesson_state.dart';
import 'lesson_controller.dart';
import 'widgets/cloze_exercise_view.dart';
import 'widgets/feedback_bottom_sheet.dart';
import 'widgets/lesson_progress_header.dart';
import 'widgets/listening_exercise_view.dart';
import 'widgets/match_pairs_exercise_view.dart';
import 'widgets/mcq_exercise_view.dart';
import 'widgets/root_builder_exercise_view.dart';
import 'widgets/type_term_exercise_view.dart';

class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({super.key, required this.lessonId});
  final int lessonId;

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  int? _selectedOptionId;
  final List<int> _selectedRootIndices = [];
  final TextEditingController _typeController = TextEditingController();
  int _lastExerciseIndex = -1;

  @override
  void dispose() {
    _typeController.dispose();
    super.dispose();
  }

  void _resetLocalInputs(int currentIndex) {
    if (_lastExerciseIndex == currentIndex) return;
    _lastExerciseIndex = currentIndex;
    _selectedOptionId = null;
    _selectedRootIndices.clear();
    _typeController.clear();
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.exitLessonTitle),
        content: Text(l10n.exitLessonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.quit),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(lessonControllerProvider(widget.lessonId));
    final controller = ref.read(lessonControllerProvider(widget.lessonId).notifier);
    final stats = ref.watch(userStatsStreamProvider).valueOrNull;
    final studyMode = ref.watch(appSettingsProvider).studyMode;
    final hearts = stats?.hearts ?? 5;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await _confirmExit(context);
        if (shouldExit && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: stateAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (state) {
              if (!studyMode && hearts <= 0 && state.feedbackStatus == FeedbackStatus.none) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.outOfHeartsTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(l10n.outOfHeartsBody, textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      Primary3DButton(
                        label: l10n.enableStudyMode,
                        onPressed: () =>
                            ref.read(appSettingsProvider.notifier).setStudyMode(true),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: Text(l10n.quit),
                      ),
                    ],
                  ),
                );
              }

              final ex = state.currentExercise;
              if (ex == null) return const SizedBox.shrink();

              _resetLocalInputs(state.currentIndex);
              final locked = state.feedbackStatus != FeedbackStatus.none;

              Widget exerciseView = switch (ex) {
                McqEnToArExercise() => McqExerciseView(
                    targetTerm: ex.targetTerm,
                    options: ex.options,
                    enToAr: true,
                    selectedId: _selectedOptionId,
                    locked: locked,
                    onSelect: (id) => setState(() => _selectedOptionId = id),
                  ),
                McqArToEnExercise() => McqExerciseView(
                    targetTerm: ex.targetTerm,
                    options: ex.options,
                    enToAr: false,
                    selectedId: _selectedOptionId,
                    locked: locked,
                    onSelect: (id) => setState(() => _selectedOptionId = id),
                  ),
                ListeningExercise() => ListeningExerciseView(
                    targetTerm: ex.targetTerm,
                    options: ex.options,
                    selectedId: _selectedOptionId,
                    locked: locked,
                    onSelect: (id) => setState(() => _selectedOptionId = id),
                  ),
                RootBuilderExercise() => RootBuilderExerciseView(
                    targetTerm: ex.targetTerm,
                    bank: ex.shuffledBank,
                    selectedIndices: _selectedRootIndices,
                    locked: locked,
                    onToggleIndex: (idx) {
                      setState(() {
                        if (_selectedRootIndices.contains(idx)) {
                          _selectedRootIndices.remove(idx);
                        } else {
                          _selectedRootIndices.add(idx);
                        }
                      });
                    },
                  ),
                MatchPairsExercise() => MatchPairsExerciseView(
                    pairs: ex.pairs,
                    onAllMatched: () => controller.submitResult(
                      status: FeedbackStatus.correct,
                      correctDisplay: '',
                    ),
                    onMismatch: () {},
                  ),
                ClozeExercise() => ClozeExerciseView(
                    targetTerm: ex.targetTerm,
                    blankedSentence: ex.blankedSentence,
                    options: ex.options,
                    selectedId: _selectedOptionId,
                    locked: locked,
                    onSelect: (id) => setState(() => _selectedOptionId = id),
                  ),
                TypeTermExercise() => TypeTermExerciseView(
                    targetTerm: ex.targetTerm,
                    controller: _typeController,
                    locked: locked,
                  ),
              };

              final canCheck = switch (ex) {
                MatchPairsExercise() => false,
                RootBuilderExercise() => _selectedRootIndices.isNotEmpty,
                TypeTermExercise() => _typeController.text.trim().isNotEmpty,
                _ => _selectedOptionId != null,
              };

              return Column(
                children: [
                  LessonProgressHeader(
                    progress: state.progress,
                    hearts: hearts,
                    unlimitedHearts: studyMode,
                    onClose: () async {
                      final exit = await _confirmExit(context);
                      if (exit && context.mounted) context.pop();
                    },
                  ),
                  Expanded(
                    child: KeyedSubtree(
                      key: ValueKey('ex_${state.currentIndex}_${ex.targetTerm.id}'),
                      child: exerciseView,
                    ),
                  ),
                  if (locked)
                    FeedbackBottomSheet(
                      status: state.feedbackStatus,
                      correctAnswer: state.correctAnswerDisplay,
                      onContinue: () async {
                        final summary = await controller.advance();
                        if (summary != null && context.mounted) {
                          context.pushReplacement('/lesson-summary', extra: summary);
                        }
                      },
                    )
                  else if (ex is! MatchPairsExercise)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _typeController,
                        builder: (context, _, __) {
                          final enabled = ex is TypeTermExercise
                              ? _typeController.text.trim().isNotEmpty
                              : canCheck;
                          return Primary3DButton(
                            label: l10n.checkAnswer,
                            enabled: enabled,
                            onPressed: () {
                              if (ex is RootBuilderExercise) {
                                final parts = _selectedRootIndices
                                    .map((i) => ex.shuffledBank[i].part)
                                    .toList();
                                controller.checkRootAssembly(parts);
                              } else if (ex is TypeTermExercise) {
                                controller.checkTypedSpelling(_typeController.text);
                              } else if (_selectedOptionId != null) {
                                controller.checkMcqOption(_selectedOptionId!);
                              }
                            },
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
