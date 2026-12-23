import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/date_utils.dart';

final userStatsStreamProvider = StreamProvider<UserStat>((ref) {
  return ref.watch(appDatabaseProvider).watchUserStats();
});

final todayActivityProvider = StreamProvider<DailyActivityData?>((ref) {
  return ref.watch(appDatabaseProvider).watchTodayActivity();
});

final recentActivityProvider = StreamProvider<List<DailyActivityData>>((ref) {
  return ref.watch(appDatabaseProvider).watchRecentActivity(days: 84);
});

final todayQuestsProvider = StreamProvider<List<DailyQuest>>((ref) {
  final today = toLocalDateKey(DateTime.now());
  return ref.watch(appDatabaseProvider).watchQuestsForDate(today);
});

final unlockedBadgesProvider = StreamProvider<List<UnlockedBadge>>((ref) {
  return ref.watch(appDatabaseProvider).watchUnlockedBadges();
});
