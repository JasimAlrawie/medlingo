import '../../../core/utils/date_utils.dart';

class StreakSnapshot {
  const StreakSnapshot({
    required this.currentStreak,
    required this.longestStreak,
    required this.streakFreezes,
    required this.lastStreakDate,
    this.freezesConsumedNow = 0,
    this.streakBroken = false,
  });

  final int currentStreak;
  final int longestStreak;
  final int streakFreezes;
  final String? lastStreakDate;
  final int freezesConsumedNow;
  final bool streakBroken;
}

class StreakCalculator {
  static const int maxFreezes = 2;

  static StreakSnapshot evaluateOnOpen({
    required StreakSnapshot state,
    required DateTime now,
  }) {
    final todayKey = toLocalDateKey(now);
    final last = state.lastStreakDate;
    if (last == null) return state;

    final gap = calendarDaysBetween(last, todayKey);
    if (gap <= 1) return state;

    final missedDays = gap - 1;
    if (missedDays <= state.streakFreezes) {
      final local = now.toLocal();
      final yesterday =
          DateTime(local.year, local.month, local.day).subtract(const Duration(days: 1));
      return StreakSnapshot(
        currentStreak: state.currentStreak,
        longestStreak: state.longestStreak,
        streakFreezes: state.streakFreezes - missedDays,
        lastStreakDate: toLocalDateKey(yesterday),
        freezesConsumedNow: missedDays,
        streakBroken: false,
      );
    }

    return StreakSnapshot(
      currentStreak: 0,
      longestStreak: state.longestStreak,
      streakFreezes: state.streakFreezes,
      lastStreakDate: last,
      freezesConsumedNow: 0,
      streakBroken: true,
    );
  }

  static StreakSnapshot recordGoalMet({
    required StreakSnapshot state,
    required DateTime now,
  }) {
    final todayKey = toLocalDateKey(now);
    if (state.lastStreakDate == todayKey) {
      return state;
    }

    final evaluated = evaluateOnOpen(state: state, now: now);
    final nextStreak = evaluated.currentStreak + 1;
    final nextLongest =
        nextStreak > evaluated.longestStreak ? nextStreak : evaluated.longestStreak;

    return StreakSnapshot(
      currentStreak: nextStreak,
      longestStreak: nextLongest,
      streakFreezes: evaluated.streakFreezes,
      lastStreakDate: todayKey,
      freezesConsumedNow: evaluated.freezesConsumedNow,
      streakBroken: false,
    );
  }
}
