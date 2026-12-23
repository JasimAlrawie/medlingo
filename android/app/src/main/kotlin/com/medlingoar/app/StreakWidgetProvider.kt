package com.medlingoar.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class StreakWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.streak_widget).apply {
                val streak = widgetData.getInt("streak_count", 0)
                val xpToday = widgetData.getInt("xp_today", 0)
                val dailyGoal = widgetData.getInt("daily_goal", 50)
                val termEn = widgetData.getString("term_of_day_en", "Bradycardia") ?: "Bradycardia"
                val termAr = widgetData.getString("term_of_day_ar", "بطء القلب") ?: "بطء القلب"

                setTextViewText(R.id.tv_streak_count, "$streak")
                setTextViewText(R.id.tv_xp_progress, "$xpToday / $dailyGoal XP")
                setTextViewText(R.id.tv_term_en, termEn)
                setTextViewText(R.id.tv_term_ar, termAr)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
