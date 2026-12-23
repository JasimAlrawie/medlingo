import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/prefs_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_3d_button.dart';
import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _selectedLang = 'ar';
  int _selectedGoal = AppConstants.dailyGoalRegular;

  @override
  void initState() {
    super.initState();
    _selectedLang = ref.read(prefsServiceProvider).locale.languageCode;
    _selectedGoal = ref.read(prefsServiceProvider).dailyGoalXp;
  }

  Future<void> _finish({required bool openPlacement}) async {
    await ref.read(onboardingControllerProvider).completeOnboarding(
          languageCode: _selectedLang,
          dailyGoalXp: _selectedGoal,
        );
    await ref.read(appSettingsProvider.notifier).setLocale(_selectedLang);
    await ref.read(appSettingsProvider.notifier).setDailyGoalXp(_selectedGoal);
    if (!mounted) return;
    if (openPlacement) {
      context.go('/placement');
    } else {
      context.go('/learn');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Symbols.medical_services_rounded,
                  size: 56,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.appTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.onboardingSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 28),
            Text(l10n.chooseLanguage, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(l10n.arabic, textAlign: TextAlign.center),
                    ),
                    selected: _selectedLang == 'ar',
                    onSelected: (_) {
                      setState(() => _selectedLang = 'ar');
                      ref.read(appSettingsProvider.notifier).setLocale('ar');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(l10n.english, textAlign: TextAlign.center),
                    ),
                    selected: _selectedLang == 'en',
                    onSelected: (_) {
                      setState(() => _selectedLang = 'en');
                      ref.read(appSettingsProvider.notifier).setLocale('en');
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.chooseDailyGoal, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            _GoalTile(
              title: l10n.goalCasual,
              selected: _selectedGoal == AppConstants.dailyGoalCasual,
              onTap: () => setState(() => _selectedGoal = AppConstants.dailyGoalCasual),
            ),
            const SizedBox(height: 8),
            _GoalTile(
              title: l10n.goalRegular,
              selected: _selectedGoal == AppConstants.dailyGoalRegular,
              onTap: () => setState(() => _selectedGoal = AppConstants.dailyGoalRegular),
            ),
            const SizedBox(height: 8),
            _GoalTile(
              title: l10n.goalIntense,
              selected: _selectedGoal == AppConstants.dailyGoalIntense,
              onTap: () => setState(() => _selectedGoal = AppConstants.dailyGoalIntense),
            ),
            const SizedBox(height: 32),
            Primary3DButton(
              label: l10n.getStarted,
              onPressed: () => _finish(openPlacement: false),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _finish(openPlacement: true),
              icon: const Icon(Symbols.quiz_rounded),
              label: Text(l10n.takePlacementTest),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? AppColors.primaryTeal.withValues(alpha: 0.12)
              : scheme.surface,
          border: Border.all(
            color: selected ? AppColors.primaryTeal : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Symbols.check_circle_rounded : Symbols.radio_button_unchecked_rounded,
              color: selected ? AppColors.primaryTeal : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
