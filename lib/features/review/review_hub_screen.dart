import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import 'review_providers.dart';

class ReviewHubScreen extends ConsumerWidget {
  const ReviewHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dueCount = ref.watch(dueTermsCountProvider);
    final weakCount = ref.watch(weakTermsCountProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navReview)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HubCard(
            icon: Symbols.style_rounded,
            color: AppColors.primaryTeal,
            title: l10n.flashcards,
            subtitle: l10n.dueForReview(dueCount),
            onTap: () => context.push('/flashcards'),
          ),
          const SizedBox(height: 12),
          _HubCard(
            icon: Symbols.bolt_rounded,
            color: AppColors.xpGold,
            title: l10n.speedBlitz,
            subtitle: '60s • +3 XP / correct',
            onTap: () => context.push('/blitz'),
          ),
          const SizedBox(height: 12),
          _HubCard(
            icon: Symbols.healing_rounded,
            color: AppColors.wrongCrimson,
            title: l10n.weakTerms,
            subtitle: '$weakCount terms',
            onTap: () => context.push('/weak-terms'),
          ),
          const SizedBox(height: 12),
          _HubCard(
            icon: Symbols.account_tree_rounded,
            color: AppColors.prefixIndigo,
            title: l10n.rootExplorer,
            subtitle: 'prefix- / root / -suffix',
            onTap: () => context.push('/roots'),
          ),
        ],
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Symbols.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
