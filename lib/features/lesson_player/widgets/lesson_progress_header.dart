import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/theme/app_colors.dart';

class LessonProgressHeader extends StatelessWidget {
  const LessonProgressHeader({
    super.key,
    required this.progress,
    required this.hearts,
    required this.unlimitedHearts,
    required this.onClose,
  });

  final double progress;
  final int hearts;
  final bool unlimitedHearts;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Symbols.close_rounded, size: 28),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 14,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Symbols.favorite_rounded,
                  color: AppColors.wrongCrimson, size: 22, fill: 1),
              const SizedBox(width: 4),
              Text(
                unlimitedHearts ? '∞' : '$hearts',
                style: const TextStyle(
                  color: AppColors.wrongCrimson,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
