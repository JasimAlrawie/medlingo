import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_seeder.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/prefs_service.dart';
import '../../core/theme/app_colors.dart';
import '../gamification/gamification_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final db = ref.read(appDatabaseProvider);
    final prefs = ref.read(prefsServiceProvider);
    final seeder = DatabaseSeeder(db, prefs);
    await seeder.seedIfNeeded();

    await ref.read(gamificationServiceProvider).evaluateStreakAndRefillHearts();
    await ref.read(notificationServiceProvider).init();

    if (!mounted) return;
    if (prefs.onboardingDone) {
      context.go('/learn');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.primaryTeal,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Symbols.medical_services_rounded,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 28),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
