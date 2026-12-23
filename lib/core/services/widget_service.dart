import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

class WidgetService {
  static const String androidWidgetName = 'StreakWidgetProvider';

  Future<void> updateStreakWidget({
    required int streakCount,
    required int xpToday,
    required int dailyGoal,
    required String termEn,
    required String termAr,
  }) async {
    try {
      await HomeWidget.saveWidgetData<int>('streak_count', streakCount);
      await HomeWidget.saveWidgetData<int>('xp_today', xpToday);
      await HomeWidget.saveWidgetData<int>('daily_goal', dailyGoal);
      await HomeWidget.saveWidgetData<String>('term_of_day_en', termEn);
      await HomeWidget.saveWidgetData<String>('term_of_day_ar', termAr);
      await HomeWidget.updateWidget(androidName: androidWidgetName);
    } catch (e) {
      debugPrint('Widget sync error: $e');
    }
  }
}

final widgetServiceProvider = Provider<WidgetService>((ref) => WidgetService());
