import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/services/sfx_service.dart';
import '../../core/utils/levenshtein.dart';
import '../gamification/gamification_service.dart';
import '../review/domain/sm2_scheduler.dart';
import 'domain/exercise.dart';
import 'domain/lesson_generator.dart';
import 'domain/lesson_state.dart';

class LessonController extends StateNotifier<AsyncValue<LessonState>> {
  LessonController(this._ref, this.lessonId)
      : super(const AsyncValue.loading()) {
    _init();
  }

  final Ref _ref;
  final int lessonId;
  final Set<int> _requeuedIndices = {};

  Future<void> _init() async {
    try {
      final db = _ref.read(appDatabaseProvider);
      final lesson = await db.getLessonById(lessonId);
      if (lesson == null) {
        state = AsyncValue.error('Lesson not found', StackTrace.current);
        return;
      }
      final lessonTerms = await db.getTermsForLesson(lessonId);
      final unitPool = await db.getTermsForUnit(lesson.unitId);
      final exercises = LessonGenerator.generate(
        lessonTerms: lessonTerms,
        unitPool: unitPool,
      );
      state = AsyncValue.data(
        LessonState(
          lessonId: lessonId,
          isBoss: lesson.isBoss,
          queue: exercises,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> submitResult({
    required FeedbackStatus status,
    required String correctDisplay,
  }) async {
    final current = state.valueOrNull;
    if (current == null || current.feedbackStatus != FeedbackStatus.none) return;
    final ex = current.currentExercise;
    if (ex == null) return;

    final sfx = _ref.read(sfxServiceProvider);
    final gamification = _ref.read(gamificationServiceProvider);

    final isCorrect =
        status == FeedbackStatus.correct || status == FeedbackStatus.typoAllowed;
    final isListening = ex is ListeningExercise;

    var queue = List<Exercise>.from(current.queue);
    var nextCombo = isCorrect ? current.currentCombo + 1 : 0;
    var nextMaxCombo = max(current.maxCombo, nextCombo);

    if (isCorrect) {
      await sfx.playCorrect();
      await gamification.recordSrsReview(
        termId: ex.targetTerm.id,
        grade: status == FeedbackStatus.typoAllowed
            ? ReviewGrade.hard
            : ReviewGrade.good,
      );
    } else {
      await sfx.playWrong();
      await gamification.decrementHeartIfNeeded();
      await gamification.recordSrsReview(
        termId: ex.targetTerm.id,
        grade: ReviewGrade.again,
      );
      // Re-queue wrong answer once at end of session
      if (!_requeuedIndices.contains(current.currentIndex)) {
        _requeuedIndices.add(current.currentIndex);
        queue.add(ex);
      }
    }

    state = AsyncValue.data(
      current.copyWith(
        queue: queue,
        totalAttempts: current.totalAttempts + 1,
        correctFirstTry: current.correctFirstTry + (isCorrect ? 1 : 0),
        currentCombo: nextCombo,
        maxCombo: nextMaxCombo,
        listeningCompleted:
            current.listeningCompleted + (isCorrect && isListening ? 1 : 0),
        feedbackStatus: status,
        correctAnswerDisplay: correctDisplay,
      ),
    );
  }

  Future<void> checkMcqOption(int selectedTermId) async {
    final ex = state.valueOrNull?.currentExercise;
    if (ex == null) return;
    final ok = selectedTermId == ex.targetTerm.id;
    await submitResult(
      status: ok ? FeedbackStatus.correct : FeedbackStatus.wrong,
      correctDisplay: ex is McqEnToArExercise || ex is ListeningExercise
          ? ex.targetTerm.termAr
          : ex.targetTerm.termEn,
    );
  }

  Future<void> checkTypedSpelling(String input) async {
    final ex = state.valueOrNull?.currentExercise;
    if (ex == null) return;
    final match = evaluateMedicalSpelling(input, ex.targetTerm.termEn);
    final status = switch (match) {
      SpellingMatch.exact => FeedbackStatus.correct,
      SpellingMatch.typoAllowed => FeedbackStatus.typoAllowed,
      SpellingMatch.wrong => FeedbackStatus.wrong,
    };
    await submitResult(status: status, correctDisplay: ex.targetTerm.termEn);
  }

  Future<void> checkRootAssembly(List<String> chosenParts) async {
    final ex = state.valueOrNull?.currentExercise;
    if (ex is! RootBuilderExercise) return;
    final expected = ex.correctParts.map((p) => p.part).toList();
    final ok = chosenParts.length == expected.length &&
        List.generate(expected.length, (i) => chosenParts[i] == expected[i])
            .every((v) => v);
    await submitResult(
      status: ok ? FeedbackStatus.correct : FeedbackStatus.wrong,
      correctDisplay: expected.join(' + '),
    );
  }

  Future<LessonSummaryArgs?> advance() async {
    final current = state.valueOrNull;
    if (current == null) return null;

    final nextIndex = current.currentIndex + 1;
    if (nextIndex >= current.queue.length) {
      final isPerfect = current.correctFirstTry == current.totalAttempts;
      final xp = AppConstants.xpPerLessonBase +
          (current.isBoss ? AppConstants.xpBossBonus : 0) +
          (isPerfect ? AppConstants.xpPerfectBonus : 0) +
          (current.maxCombo >= 5 ? AppConstants.xpComboBonus : 0);

      await _ref.read(gamificationServiceProvider).recordLessonCompleted(
            lessonId: current.lessonId,
            xpEarned: xp,
            accuracyPct: current.accuracyPct,
            isPerfect: isPerfect,
            listeningCompleted: current.listeningCompleted,
          );
      await _ref.read(sfxServiceProvider).playComplete();

      state = AsyncValue.data(
        current.copyWith(isFinished: true, feedbackStatus: FeedbackStatus.none),
      );
      return LessonSummaryArgs(
        xpEarned: xp,
        accuracyPct: current.accuracyPct,
        maxCombo: current.maxCombo,
        isPerfect: isPerfect,
      );
    }

    state = AsyncValue.data(
      current.copyWith(
        currentIndex: nextIndex,
        feedbackStatus: FeedbackStatus.none,
        correctAnswerDisplay: '',
      ),
    );
    return null;
  }
}

final lessonControllerProvider = StateNotifierProvider.autoDispose
    .family<LessonController, AsyncValue<LessonState>, int>(
  (ref, lessonId) => LessonController(ref, lessonId),
);
