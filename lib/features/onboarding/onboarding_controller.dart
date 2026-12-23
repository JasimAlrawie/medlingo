import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/services/prefs_service.dart';

class OnboardingController {
  OnboardingController(this._db, this._prefs);

  final AppDatabase _db;
  final PrefsService _prefs;

  Future<void> completeOnboarding({
    required String languageCode,
    required int dailyGoalXp,
  }) async {
    await _prefs.setLocale(languageCode);
    await _prefs.setDailyGoalXp(dailyGoalXp);
    await _prefs.setOnboardingDone(true);
  }

  /// Unlocks lessons in Units 1..unitsToUnlock based on placement score.
  Future<void> applyPlacementUnlock(int unitsToUnlock) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      for (var unitId = 1; unitId < unitsToUnlock; unitId++) {
        final lessons = await _db.getLessonsForUnit(unitId);
        for (final lesson in lessons) {
          await _db.into(_db.lessonCompletions).insert(
                LessonCompletionsCompanion.insert(
                  lessonId: Value(lesson.id),
                  completionsCount: const Value(1),
                  bestAccuracyPct: const Value(90),
                  isGold: const Value(false),
                  firstCompletedAt: now,
                  lastCompletedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
  }
}

final onboardingControllerProvider = Provider<OnboardingController>((ref) {
  return OnboardingController(
    ref.watch(appDatabaseProvider),
    ref.watch(prefsServiceProvider),
  );
});
