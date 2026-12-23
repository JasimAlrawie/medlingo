import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/services/prefs_service.dart';
import 'core/theme/app_theme.dart';

class MedLingoApp extends ConsumerWidget {
  const MedLingoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(appRouterProvider);
    final langCode = settings.locale.languageCode;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: langCode == 'ar' ? 'مسار الطب' : 'MedLingo AR',
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(langCode),
      darkTheme: AppTheme.dark(langCode),
      themeMode: settings.themeMode,
      routerConfig: router,
    );
  }
}
