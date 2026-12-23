import 'exercise.dart';

enum FeedbackStatus { none, correct, typoAllowed, wrong }

class LessonState {
  const LessonState({
    required this.lessonId,
    required this.isBoss,
    required this.queue,
    this.currentIndex = 0,
    this.correctFirstTry = 0,
    this.totalAttempts = 0,
    this.currentCombo = 0,
    this.maxCombo = 0,
    this.listeningCompleted = 0,
    this.feedbackStatus = FeedbackStatus.none,
    this.correctAnswerDisplay = '',
    this.isFinished = false,
  });

  final int lessonId;
  final bool isBoss;
  final List<Exercise> queue;
  final int currentIndex;
  final int correctFirstTry;
  final int totalAttempts;
  final int currentCombo;
  final int maxCombo;
  final int listeningCompleted;
  final FeedbackStatus feedbackStatus;
  final String correctAnswerDisplay;
  final bool isFinished;

  Exercise? get currentExercise =>
      currentIndex < queue.length ? queue[currentIndex] : null;

  double get progress =>
      queue.isEmpty ? 0.0 : (currentIndex / queue.length).clamp(0.0, 1.0);

  int get accuracyPct =>
      totalAttempts == 0 ? 100 : ((correctFirstTry / totalAttempts) * 100).round();

  LessonState copyWith({
    List<Exercise>? queue,
    int? currentIndex,
    int? correctFirstTry,
    int? totalAttempts,
    int? currentCombo,
    int? maxCombo,
    int? listeningCompleted,
    FeedbackStatus? feedbackStatus,
    String? correctAnswerDisplay,
    bool? isFinished,
  }) {
    return LessonState(
      lessonId: lessonId,
      isBoss: isBoss,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      correctFirstTry: correctFirstTry ?? this.correctFirstTry,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      currentCombo: currentCombo ?? this.currentCombo,
      maxCombo: maxCombo ?? this.maxCombo,
      listeningCompleted: listeningCompleted ?? this.listeningCompleted,
      feedbackStatus: feedbackStatus ?? this.feedbackStatus,
      correctAnswerDisplay: correctAnswerDisplay ?? this.correctAnswerDisplay,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

class LessonSummaryArgs {
  const LessonSummaryArgs({
    required this.xpEarned,
    required this.accuracyPct,
    required this.maxCombo,
    required this.isPerfect,
  });

  final int xpEarned;
  final int accuracyPct;
  final int maxCombo;
  final bool isPerfect;
}
