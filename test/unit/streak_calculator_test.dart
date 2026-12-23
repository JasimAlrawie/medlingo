import 'package:flutter_test/flutter_test.dart';
import 'package:medlingo_ar/features/gamification/domain/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    test('Same-day goal met does not double increment', () {
      final now = DateTime(2026, 12, 23, 18, 0);
      const snap = StreakSnapshot(
        currentStreak: 5,
        longestStreak: 5,
        streakFreezes: 1,
        lastStreakDate: '2026-12-23',
      );
      final res = StreakCalculator.recordGoalMet(state: snap, now: now);
      expect(res.currentStreak, 5);
    });

    test('Next-day goal met increments streak', () {
      final now = DateTime(2026, 12, 24, 9, 0);
      const snap = StreakSnapshot(
        currentStreak: 5,
        longestStreak: 5,
        streakFreezes: 1,
        lastStreakDate: '2026-12-23',
      );
      final res = StreakCalculator.recordGoalMet(state: snap, now: now);
      expect(res.currentStreak, 6);
      expect(res.longestStreak, 6);
    });

    test('Single missed day consumes freeze and preserves streak', () {
      final now = DateTime(2026, 12, 25, 9, 0);
      const snap = StreakSnapshot(
        currentStreak: 10,
        longestStreak: 10,
        streakFreezes: 1,
        lastStreakDate: '2026-12-23',
      );
      final res = StreakCalculator.evaluateOnOpen(state: snap, now: now);
      expect(res.currentStreak, 10);
      expect(res.streakFreezes, 0);
      expect(res.freezesConsumedNow, 1);
      expect(res.streakBroken, isFalse);
    });

    test('Exceeding available freezes breaks streak', () {
      final now = DateTime(2026, 12, 27, 9, 0);
      const snap = StreakSnapshot(
        currentStreak: 10,
        longestStreak: 12,
        streakFreezes: 1,
        lastStreakDate: '2026-12-23',
      );
      final res = StreakCalculator.evaluateOnOpen(state: snap, now: now);
      expect(res.currentStreak, 0);
      expect(res.longestStreak, 12);
      expect(res.streakBroken, isTrue);
    });
  });
}
