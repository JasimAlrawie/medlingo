import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/prefs_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../gamification/gamification_providers.dart';

class PathTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const PathTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(userStatsStreamProvider);
    final studyMode = ref.watch(appSettingsProvider).studyMode;

    return AppBar(
      titleSpacing: 16,
      title: statsAsync.when(
        loading: () => Text(l10n.appTitle),
        error: (_, __) => Text(l10n.appTitle),
        data: (stats) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _StatPill(
              icon: Symbols.local_fire_department_rounded,
              color: AppColors.streakFlame,
              label: '${stats.currentStreak}',
            ),
            _StatPill(
              icon: Symbols.diamond_rounded,
              color: AppColors.gemSky,
              label: '${stats.gems}',
            ),
            _StatPill(
              icon: Symbols.favorite_rounded,
              color: AppColors.wrongCrimson,
              label: studyMode ? '∞' : '${stats.hearts}',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20, fill: 1),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
