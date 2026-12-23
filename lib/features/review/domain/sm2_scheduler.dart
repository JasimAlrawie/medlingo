import 'dart:math';
import '../../../core/utils/date_utils.dart';

enum ReviewGrade {
  again(1),
  hard(3),
  good(4),
  easy(5);

  const ReviewGrade(this.quality);
  final int quality;
}

class Sm2State {
  const Sm2State({
    required this.repetitions,
    required this.easeFactor,
    required this.intervalDays,
    required this.dueDateKey,
  });

  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final String dueDateKey;

  factory Sm2State.initial(DateTime now) => Sm2State(
        repetitions: 0,
        easeFactor: 2.5,
        intervalDays: 0,
        dueDateKey: toLocalDateKey(now),
      );
}

class Sm2Scheduler {
  static const double minEaseFactor = 1.3;

  static Sm2State review({
    required Sm2State current,
    required ReviewGrade grade,
    required DateTime now,
  }) {
    final q = grade.quality;
    int reps = current.repetitions;
    int interval = current.intervalDays;
    double ef = current.easeFactor;

    if (q < 3) {
      reps = 0;
      interval = 1;
    } else {
      if (reps == 0) {
        interval = 1;
      } else if (reps == 1) {
        interval = 6;
      } else {
        interval = (interval * ef).round();
      }
      if (grade == ReviewGrade.hard) {
        interval = max(1, (interval * 0.8).round());
      } else if (grade == ReviewGrade.easy) {
        interval = (interval * 1.3).round();
      }
      reps += 1;
    }

    ef = ef + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    ef = max(minEaseFactor, double.parse(ef.toStringAsFixed(2)));

    final localNow = now.toLocal();
    final due = DateTime(localNow.year, localNow.month, localNow.day)
        .add(Duration(days: interval));

    return Sm2State(
      repetitions: reps,
      easeFactor: ef,
      intervalDays: interval,
      dueDateKey: toLocalDateKey(due),
    );
  }

  static bool isMastered(Sm2State s) =>
      s.repetitions >= 3 && s.intervalDays >= 21;
}
