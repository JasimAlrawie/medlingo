import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/prefs_service.dart';
import '../../core/theme/app_colors.dart';
import '../gamification/gamification_providers.dart';
import '../gamification/gamification_service.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final stats = ref.watch(userStatsStreamProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryTeal,
                    child: Icon(Symbols.person_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.appTitle,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${stats?.totalXp ?? 0} XP  •  ${stats?.gems ?? 0} Gems  •  ${stats?.streakFreezes ?? 0} Freezes',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Symbols.all_inclusive_rounded,
                      color: AppColors.primaryTeal),
                  title: Text(l10n.studyModeTitle),
                  subtitle: Text(l10n.studyModeSubtitle),
                  value: settings.studyMode,
                  onChanged: notifier.setStudyMode,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Symbols.ac_unit_rounded,
                      color: AppColors.gemSky),
                  title: Text(l10n.streakFreeze),
                  subtitle: Text(
                      '${stats?.streakFreezes ?? 0} / ${AppConstants.maxStreakFreezes}'),
                  trailing: FilledButton.tonal(
                    onPressed: (stats != null &&
                            stats.streakFreezes < AppConstants.maxStreakFreezes &&
                            stats.gems >= AppConstants.streakFreezeCostGems)
                        ? () async {
                            final ok = await ref
                                .read(gamificationServiceProvider)
                                .buyStreakFreeze();
                            if (context.mounted && ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.streakFreeze)),
                              );
                            }
                          }
                        : null,
                    child: Text(l10n.buyFreeze(AppConstants.streakFreezeCostGems)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.translate_rounded),
                  title: Text(l10n.language),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('AR')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {settings.locale.languageCode},
                    onSelectionChanged: (val) => notifier.setLocale(val.first),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.dark_mode_rounded),
                  title: Text(l10n.darkMode),
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (dark) =>
                      notifier.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.volume_up_rounded),
                  title: Text(l10n.soundEffects),
                  value: settings.soundEnabled,
                  onChanged: notifier.setSoundEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.vibration_rounded),
                  title: Text(l10n.hapticFeedback),
                  value: settings.hapticsEnabled,
                  onChanged: notifier.setHapticsEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.notifications_rounded),
                  title: Text(l10n.notifications),
                  value: settings.remindersEnabled,
                  onChanged: (enabled) async {
                    await notifier.setRemindersEnabled(enabled);
                    final notif = ref.read(notificationServiceProvider);
                    if (enabled) {
                      await notif.requestPermissions();
                      await notif.scheduleDailyReminder(
                        hour: settings.reminderHour,
                        minute: settings.reminderMinute,
                        isArabic: settings.locale.languageCode == 'ar',
                      );
                    } else {
                      await notif.cancelAll();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.upload_file_rounded),
                  title: Text(l10n.exportBackup),
                  onTap: () => ref.read(backupServiceProvider).exportProgressJson(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Symbols.download_rounded),
                  title: Text(l10n.importBackup),
                  onTap: () async {
                    final ok = await ref
                        .read(backupServiceProvider)
                        .importProgressJson();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.done)),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
