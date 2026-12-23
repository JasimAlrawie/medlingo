import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferences _prefs;

  Locale get locale {
    final code = _prefs.getString(AppConstants.prefLocale) ?? 'ar';
    return Locale(code);
  }

  Future<void> setLocale(String code) =>
      _prefs.setString(AppConstants.prefLocale, code);

  ThemeMode get themeMode {
    final raw = _prefs.getString(AppConstants.prefThemeMode) ?? 'system';
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(AppConstants.prefThemeMode, mode.name);

  bool get studyModeUnlimitedHearts =>
      _prefs.getBool(AppConstants.prefStudyMode) ?? false;

  Future<void> setStudyMode(bool enabled) =>
      _prefs.setBool(AppConstants.prefStudyMode, enabled);

  int get dailyGoalXp =>
      _prefs.getInt(AppConstants.prefDailyGoal) ?? AppConstants.dailyGoalRegular;

  Future<void> setDailyGoalXp(int xp) =>
      _prefs.setInt(AppConstants.prefDailyGoal, xp);

  bool get onboardingDone =>
      _prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool done) =>
      _prefs.setBool(AppConstants.prefOnboardingDone, done);

  int get seededSchemaVersion =>
      _prefs.getInt(AppConstants.prefSeededVersion) ?? 0;

  Future<void> setSeededSchemaVersion(int version) =>
      _prefs.setInt(AppConstants.prefSeededVersion, version);

  bool get soundEnabled => _prefs.getBool(AppConstants.prefSoundEnabled) ?? true;
  Future<void> setSoundEnabled(bool enabled) =>
      _prefs.setBool(AppConstants.prefSoundEnabled, enabled);

  bool get hapticsEnabled =>
      _prefs.getBool(AppConstants.prefHapticsEnabled) ?? true;
  Future<void> setHapticsEnabled(bool enabled) =>
      _prefs.setBool(AppConstants.prefHapticsEnabled, enabled);

  bool get remindersEnabled =>
      _prefs.getBool(AppConstants.prefRemindersEnabled) ?? true;
  Future<void> setRemindersEnabled(bool enabled) =>
      _prefs.setBool(AppConstants.prefRemindersEnabled, enabled);

  int get reminderHour => _prefs.getInt(AppConstants.prefReminderHour) ?? 20;
  int get reminderMinute => _prefs.getInt(AppConstants.prefReminderMinute) ?? 0;
  Future<void> setReminderTime(int hour, int minute) async {
    await _prefs.setInt(AppConstants.prefReminderHour, hour);
    await _prefs.setInt(AppConstants.prefReminderMinute, minute);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in main()');
});

final prefsServiceProvider = Provider<PrefsService>((ref) {
  return PrefsService(ref.watch(sharedPreferencesProvider));
});

class AppSettingsState {
  const AppSettingsState({
    required this.locale,
    required this.themeMode,
    required this.studyMode,
    required this.dailyGoalXp,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.remindersEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool studyMode;
  final int dailyGoalXp;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  AppSettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? studyMode,
    int? dailyGoalXp,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      studyMode: studyMode ?? this.studyMode,
      dailyGoalXp: dailyGoalXp ?? this.dailyGoalXp,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  AppSettingsNotifier(this._prefs)
      : super(
          AppSettingsState(
            locale: _prefs.locale,
            themeMode: _prefs.themeMode,
            studyMode: _prefs.studyModeUnlimitedHearts,
            dailyGoalXp: _prefs.dailyGoalXp,
            soundEnabled: _prefs.soundEnabled,
            hapticsEnabled: _prefs.hapticsEnabled,
            remindersEnabled: _prefs.remindersEnabled,
            reminderHour: _prefs.reminderHour,
            reminderMinute: _prefs.reminderMinute,
          ),
        );

  final PrefsService _prefs;

  Future<void> setLocale(String code) async {
    await _prefs.setLocale(code);
    state = state.copyWith(locale: Locale(code));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setStudyMode(bool enabled) async {
    await _prefs.setStudyMode(enabled);
    state = state.copyWith(studyMode: enabled);
  }

  Future<void> setDailyGoalXp(int xp) async {
    await _prefs.setDailyGoalXp(xp);
    state = state.copyWith(dailyGoalXp: xp);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    await _prefs.setSoundEnabled(enabled);
    state = state.copyWith(soundEnabled: enabled);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    await _prefs.setHapticsEnabled(enabled);
    state = state.copyWith(hapticsEnabled: enabled);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    await _prefs.setRemindersEnabled(enabled);
    state = state.copyWith(remindersEnabled: enabled);
  }

  Future<void> setReminderTime(int hour, int minute) async {
    await _prefs.setReminderTime(hour, minute);
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettingsState>((ref) {
  return AppSettingsNotifier(ref.watch(prefsServiceProvider));
});
