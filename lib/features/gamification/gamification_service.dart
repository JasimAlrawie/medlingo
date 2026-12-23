import 'dart:math';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/prefs_service.dart';
import '../../core/services/widget_service.dart';
import '../../core/utils/date_utils.dart';
import '../review/domain/sm2_scheduler.dart';
import 'domain/quest_definitions.dart';
import 'domain/streak_calculator.dart';

class GamificationService {
  GamificationService(this._db, this._prefs, this._notifications, this._widget);

  final AppDatabase _db;
  final PrefsService _prefs;
  final NotificationService _notifications;
  final WidgetService _widget;

  Future<StreakSnapshot> evaluateStreakAndRefillHearts({DateTime? nowOverride}) async {
    final now = nowOverride ?? DateTime.now();
    final stats = await _db.ensureUserStats();

    final evaluated = StreakCalculator.evaluateOnOpen(
      state: StreakSnapshot(
        currentStreak: stats.currentStreak,
        longestStreak: stats.longestStreak,
        streakFreezes: stats.streakFreezes,
        lastStreakDate: stats.lastStreakDate,
      ),
      now: now,
    );

    // Passive heart refill every 30 min
    int newHearts = stats.hearts;
    DateTime? newRefillAt = stats.lastHeartRefillAt;
    if (stats.hearts < AppConstants.maxHearts && stats.lastHeartRefillAt != null) {
      final elapsed = now.difference(stats.lastHeartRefillAt!).inMinutes;
      final gained = elapsed ~/ AppConstants.heartRefillMinutes;
      if (gained > 0) {
        newHearts = min(AppConstants.maxHearts, stats.hearts + gained);
        newRefillAt = newHearts >= AppConstants.maxHearts
            ? null
            : stats.lastHeartRefillAt!.add(
                Duration(minutes: gained * AppConstants.heartRefillMinutes),
              );
      }
    }

    await (_db.update(_db.userStats)..where((t) => t.id.equals(1))).write(
      UserStatsCompanion(
        currentStreak: Value(evaluated.currentStreak),
        longestStreak: Value(evaluated.longestStreak),
        streakFreezes: Value(evaluated.streakFreezes),
        lastStreakDate: Value(evaluated.lastStreakDate),
        hearts: Value(newHearts),
        lastHeartRefillAt: Value(newRefillAt),
      ),
    );

    await ensureTodayQuests(now);
    await _syncWidgetAndNotifications(now);
    return evaluated;
  }

  Future<void> ensureTodayQuests(DateTime now) async {
    final today = toLocalDateKey(now);
    final existing = await (_db.select(_db.dailyQuests)
          ..where((t) => t.dateKey.equals(today)))
        .get();
    if (existing.isNotEmpty) return;

    await _db.batch((batch) {
      batch.insertAll(
        _db.dailyQuests,
        QuestDefinition.dailyTemplates.map((q) {
          return DailyQuestsCompanion.insert(
            id: '${today}_${q.type}',
            dateKey: today,
            type: q.type,
            targetValue: q.targetValue,
            gemReward: q.gemReward,
          );
        }).toList(),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<void> decrementHeartIfNeeded() async {
    if (_prefs.studyModeUnlimitedHearts) return;
    final stats = await _db.ensureUserStats();
    if (stats.hearts <= 0) return;
    final next = max(0, stats.hearts - 1);
    await (_db.update(_db.userStats)..where((t) => t.id.equals(1))).write(
      UserStatsCompanion(
        hearts: Value(next),
        lastHeartRefillAt: Value(stats.lastHeartRefillAt ?? DateTime.now()),
      ),
    );
  }

  Future<bool> buyStreakFreeze() async {
    final stats = await _db.ensureUserStats();
    if (stats.streakFreezes >= AppConstants.maxStreakFreezes ||
        stats.gems < AppConstants.streakFreezeCostGems) {
      return false;
    }
    await (_db.update(_db.userStats)..where((t) => t.id.equals(1))).write(
      UserStatsCompanion(
        gems: Value(stats.gems - AppConstants.streakFreezeCostGems),
        streakFreezes: Value(stats.streakFreezes + 1),
      ),
    );
    return true;
  }

  Future<void> recordLessonCompleted({
    required int lessonId,
    required int xpEarned,
    required int accuracyPct,
    required bool isPerfect,
    required int listeningCompleted,
  }) async {
    final now = DateTime.now();
    final today = toLocalDateKey(now);
    final goal = _prefs.dailyGoalXp;

    await _db.transaction(() async {
      final existingComp = await (_db.select(_db.lessonCompletions)
            ..where((t) => t.lessonId.equals(lessonId)))
          .getSingleOrNull();
      if (existingComp == null) {
        await _db.into(_db.lessonCompletions).insert(
              LessonCompletionsCompanion.insert(
                lessonId: Value(lessonId),
                completionsCount: const Value(1),
                bestAccuracyPct: Value(accuracyPct),
                isGold: Value(accuracyPct >= 95),
                firstCompletedAt: now,
                lastCompletedAt: now,
              ),
            );
      } else {
        await (_db.update(_db.lessonCompletions)
              ..where((t) => t.lessonId.equals(lessonId)))
            .write(
          LessonCompletionsCompanion(
            completionsCount: Value(existingComp.completionsCount + 1),
            bestAccuracyPct: Value(max(existingComp.bestAccuracyPct, accuracyPct)),
            isGold: Value(existingComp.isGold || accuracyPct >= 95),
            lastCompletedAt: Value(now),
          ),
        );
      }

      await _addXpAndUpdateActivity(
        now: now,
        today: today,
        xpDelta: xpEarned,
        lessonsDelta: 1,
        reviewsDelta: 0,
        dailyGoal: goal,
      );

      await _incrementQuest(today, 'xp', xpEarned);
      if (listeningCompleted > 0) {
        await _incrementQuest(today, 'listening', listeningCompleted);
      }

      await _unlockBadge('first_lesson', now);
      if (isPerfect) {
        await _unlockBadge('perfect_lesson', now);
      }
      await _checkMilestoneBadges(now);
    });

    await _syncWidgetAndNotifications(now);
  }

  Future<void> recordSrsReview({
    required int termId,
    required ReviewGrade grade,
  }) async {
    final now = DateTime.now();
    final today = toLocalDateKey(now);

    await _db.transaction(() async {
      final existing = await _db.getProgressForTerm(termId);
      final currentSm2 = existing == null
          ? Sm2State.initial(now)
          : Sm2State(
              repetitions: existing.repetitions,
              easeFactor: existing.easeFactor,
              intervalDays: existing.intervalDays,
              dueDateKey: existing.dueDate,
            );

      final next = Sm2Scheduler.review(current: currentSm2, grade: grade, now: now);
      final isCorrect = grade.quality >= 3;

      if (existing == null) {
        await _db.into(_db.userTermProgress).insert(
              UserTermProgressCompanion.insert(
                termId: Value(termId),
                repetitions: Value(next.repetitions),
                easeFactor: Value(next.easeFactor),
                intervalDays: Value(next.intervalDays),
                dueDate: next.dueDateKey,
                totalCorrect: Value(isCorrect ? 1 : 0),
                totalWrong: Value(isCorrect ? 0 : 1),
                consecutiveCorrect: Value(isCorrect ? 1 : 0),
                isWeak: Value(!isCorrect),
                lastReviewedAt: Value(now),
              ),
            );
      } else {
        final nextConsec = isCorrect ? existing.consecutiveCorrect + 1 : 0;
        final nextWeak = !isCorrect || (existing.isWeak && nextConsec < 2);
        await (_db.update(_db.userTermProgress)
              ..where((t) => t.termId.equals(termId)))
            .write(
          UserTermProgressCompanion(
            repetitions: Value(next.repetitions),
            easeFactor: Value(next.easeFactor),
            intervalDays: Value(next.intervalDays),
            dueDate: Value(next.dueDateKey),
            totalCorrect: Value(existing.totalCorrect + (isCorrect ? 1 : 0)),
            totalWrong: Value(existing.totalWrong + (isCorrect ? 0 : 1)),
            consecutiveCorrect: Value(nextConsec),
            isWeak: Value(nextWeak),
            lastReviewedAt: Value(now),
          ),
        );
      }

      final xpGain = isCorrect ? AppConstants.xpPerSrsReview : 0;
      await _addXpAndUpdateActivity(
        now: now,
        today: today,
        xpDelta: xpGain,
        lessonsDelta: 0,
        reviewsDelta: 1,
        dailyGoal: _prefs.dailyGoalXp,
      );
      await _incrementQuest(today, 'srs_review', 1);
      if (xpGain > 0) await _incrementQuest(today, 'xp', xpGain);
      await _checkMilestoneBadges(now);
    });

    await _syncWidgetAndNotifications(now);
  }

  Future<void> recordBlitzResult(int correctCount) async {
    final xp = correctCount * AppConstants.xpPerBlitzCorrect;
    if (xp <= 0) return;
    final now = DateTime.now();
    final today = toLocalDateKey(now);
    await _db.transaction(() async {
      await _addXpAndUpdateActivity(
        now: now,
        today: today,
        xpDelta: xp,
        lessonsDelta: 0,
        reviewsDelta: correctCount,
        dailyGoal: _prefs.dailyGoalXp,
      );
      await _incrementQuest(today, 'xp', xp);
      await _checkMilestoneBadges(now);
    });
    await _syncWidgetAndNotifications(now);
  }

  Future<void> claimQuest(DailyQuest quest) async {
    if (quest.isClaimed || quest.currentValue < quest.targetValue) return;
    await _db.transaction(() async {
      final stats = await _db.ensureUserStats();
      await (_db.update(_db.dailyQuests)..where((t) => t.id.equals(quest.id)))
          .write(const DailyQuestsCompanion(isClaimed: Value(true)));
      await (_db.update(_db.userStats)..where((t) => t.id.equals(1))).write(
        UserStatsCompanion(gems: Value(stats.gems + quest.gemReward)),
      );
    });
  }

  Future<void> _addXpAndUpdateActivity({
    required DateTime now,
    required String today,
    required int xpDelta,
    required int lessonsDelta,
    required int reviewsDelta,
    required int dailyGoal,
  }) async {
    final stats = await _db.ensureUserStats();
    final act = await _db.getActivityForDate(today);
    final nextXpToday = (act?.xpEarned ?? 0) + xpDelta;
    final goalMet = nextXpToday >= dailyGoal;

    if (act == null) {
      await _db.into(_db.dailyActivity).insert(
            DailyActivityCompanion.insert(
              dateKey: today,
              xpEarned: Value(nextXpToday),
              lessonsCompleted: Value(lessonsDelta),
              termsReviewed: Value(reviewsDelta),
              goalMet: Value(goalMet),
            ),
          );
    } else {
      await (_db.update(_db.dailyActivity)..where((t) => t.dateKey.equals(today)))
          .write(
        DailyActivityCompanion(
          xpEarned: Value(nextXpToday),
          lessonsCompleted: Value(act.lessonsCompleted + lessonsDelta),
          termsReviewed: Value(act.termsReviewed + reviewsDelta),
          goalMet: Value(act.goalMet || goalMet),
        ),
      );
    }

    var streakSnap = StreakSnapshot(
      currentStreak: stats.currentStreak,
      longestStreak: stats.longestStreak,
      streakFreezes: stats.streakFreezes,
      lastStreakDate: stats.lastStreakDate,
    );
    if (goalMet) {
      streakSnap = StreakCalculator.recordGoalMet(state: streakSnap, now: now);
    }

    await (_db.update(_db.userStats)..where((t) => t.id.equals(1))).write(
      UserStatsCompanion(
        totalXp: Value(stats.totalXp + xpDelta),
        gems: Value(stats.gems + (lessonsDelta > 0 ? 10 : 0)),
        currentStreak: Value(streakSnap.currentStreak),
        longestStreak: Value(streakSnap.longestStreak),
        streakFreezes: Value(streakSnap.streakFreezes),
        lastStreakDate: Value(streakSnap.lastStreakDate),
      ),
    );
  }

  Future<void> _incrementQuest(String today, String type, int delta) async {
    final id = '${today}_$type';
    final q = await (_db.select(_db.dailyQuests)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (q == null || q.isClaimed) return;
    await (_db.update(_db.dailyQuests)..where((t) => t.id.equals(id))).write(
      DailyQuestsCompanion(currentValue: Value(q.currentValue + delta)),
    );
  }

  Future<void> _unlockBadge(String badgeId, DateTime now) async {
    await _db.into(_db.unlockedBadges).insert(
          UnlockedBadgesCompanion.insert(badgeId: badgeId, unlockedAt: now),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> _checkMilestoneBadges(DateTime now) async {
    final stats = await _db.ensureUserStats();
    if (stats.currentStreak >= 7) await _unlockBadge('streak_7', now);
    if (stats.currentStreak >= 30) await _unlockBadge('streak_30', now);
    if (stats.totalXp >= 500) await _unlockBadge('xp_500', now);

    final allProg = await _db.select(_db.userTermProgress).get();
    final masteredCount = allProg.where((p) {
      return Sm2Scheduler.isMastered(
        Sm2State(
          repetitions: p.repetitions,
          easeFactor: p.easeFactor,
          intervalDays: p.intervalDays,
          dueDateKey: p.dueDate,
        ),
      );
    }).length;
    if (masteredCount >= 100) await _unlockBadge('master_100', now);
  }

  Future<void> _syncWidgetAndNotifications(DateTime now) async {
    final stats = await _db.ensureUserStats();
    final today = toLocalDateKey(now);
    final act = await _db.getActivityForDate(today);
    final dayIndex = (now.difference(DateTime(now.year, 1, 1)).inDays % 1000) + 1;
    final term = await _db.getTermById(dayIndex);

    await _widget.updateStreakWidget(
      streakCount: stats.currentStreak,
      xpToday: act?.xpEarned ?? 0,
      dailyGoal: _prefs.dailyGoalXp,
      termEn: term?.termEn ?? 'Bradycardia',
      termAr: term?.termAr ?? 'بطء القلب',
    );

    if (_prefs.remindersEnabled) {
      await _notifications.scheduleStreakRiskIfNeeded(
        goalMetToday: act?.goalMet ?? false,
        currentStreak: stats.currentStreak,
        isArabic: _prefs.locale.languageCode == 'ar',
      );
    }
  }
}

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService(
    ref.watch(appDatabaseProvider),
    ref.watch(prefsServiceProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(widgetServiceProvider),
  );
});
