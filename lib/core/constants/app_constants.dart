class AppConstants {
  AppConstants._();

  // XP economy
  static const int xpPerLessonBase = 20;
  static const int xpPerfectBonus = 10;
  static const int xpComboBonus = 5;
  static const int xpBossBonus = 30;
  static const int xpPerSrsReview = 2;
  static const int xpPerSrsReviewDailyCap = 40;
  static const int xpPerBlitzCorrect = 3;

  // Daily goals
  static const int dailyGoalCasual = 30;
  static const int dailyGoalRegular = 50;
  static const int dailyGoalIntense = 100;

  // Hearts & energy
  static const int maxHearts = 5;
  static const int heartRefillMinutes = 30;

  // Streak freeze economy
  static const int streakFreezeCostGems = 150;
  static const int maxStreakFreezes = 2;

  // Dataset
  static const int totalExpectedTerms = 1000;
  static const String datasetAssetPath = 'assets/data/medical_terms_1000.json';

  // TTS rates
  static const double ttsNormalRate = 0.50;
  static const double ttsSlowRate = 0.32;

  // Prefs keys
  static const String prefLocale = 'app_locale';
  static const String prefThemeMode = 'theme_mode';
  static const String prefStudyMode = 'study_mode_unlimited_hearts';
  static const String prefDailyGoal = 'daily_goal_xp';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefSeededVersion = 'seeded_schema_version';
  static const String prefSoundEnabled = 'sound_enabled';
  static const String prefHapticsEnabled = 'haptics_enabled';
  static const String prefReminderHour = 'reminder_hour';
  static const String prefReminderMinute = 'reminder_minute';
  static const String prefRemindersEnabled = 'reminders_enabled';
}
