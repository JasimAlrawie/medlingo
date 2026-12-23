import 'package:flutter_test/flutter_test.dart';
import 'package:medlingo_ar/features/review/domain/sm2_scheduler.dart';

void main() {
  group('Sm2Scheduler', () {
    final now = DateTime(2026, 12, 23, 10, 0);

    test('Good progression advances 1d -> 6d -> interval*EF', () {
      var s = Sm2State.initial(now);
      s = Sm2Scheduler.review(current: s, grade: ReviewGrade.good, now: now);
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);

      s = Sm2Scheduler.review(current: s, grade: ReviewGrade.good, now: now);
      expect(s.repetitions, 2);
      expect(s.intervalDays, 6);

      s = Sm2Scheduler.review(current: s, grade: ReviewGrade.good, now: now);
      expect(s.repetitions, 3);
      expect(s.intervalDays, greaterThanOrEqualTo(12));
    });

    test('Again resets repetitions and sets 1 day interval', () {
      final mature = Sm2State(
        repetitions: 4,
        easeFactor: 2.5,
        intervalDays: 30,
        dueDateKey: '2026-12-23',
      );
      final reset =
          Sm2Scheduler.review(current: mature, grade: ReviewGrade.again, now: now);
      expect(reset.repetitions, 0);
      expect(reset.intervalDays, 1);
    });

    test('Ease factor never drops below 1.3', () {
      var s = Sm2State.initial(now);
      for (var i = 0; i < 10; i++) {
        s = Sm2Scheduler.review(current: s, grade: ReviewGrade.again, now: now);
      }
      expect(s.easeFactor, greaterThanOrEqualTo(Sm2Scheduler.minEaseFactor));
    });
  });
}
