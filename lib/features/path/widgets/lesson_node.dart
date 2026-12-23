import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';

enum LessonNodeStatus { locked, active, done, gold }

class LessonNode extends StatelessWidget {
  const LessonNode({
    super.key,
    required this.lesson,
    required this.status,
    required this.unitColor,
    required this.onTap,
    this.offsetX = 0,
  });

  final Lesson lesson;
  final LessonNodeStatus status;
  final Color unitColor;
  final VoidCallback onTap;
  final double offsetX;

  @override
  Widget build(BuildContext context) {
    final isLocked = status == LessonNodeStatus.locked;
    final bgColor = switch (status) {
      LessonNodeStatus.locked => Theme.of(context).colorScheme.surfaceContainerHighest,
      LessonNodeStatus.active => unitColor,
      LessonNodeStatus.done => AppColors.correctEmerald,
      LessonNodeStatus.gold => AppColors.xpGold,
    };
    final shadowColor = Color.lerp(bgColor, Colors.black, 0.28)!;
    final iconColor = isLocked ? Colors.grey : Colors.white;
    final iconData = lesson.isBoss
        ? Symbols.trophy_rounded
        : (status == LessonNodeStatus.gold
            ? Symbols.star_rounded
            : (status == LessonNodeStatus.done
                ? Symbols.check_rounded
                : (isLocked ? Symbols.lock_rounded : Symbols.play_arrow_rounded)));

    return Transform.translate(
      offset: Offset(offsetX, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: GestureDetector(
          onTap: isLocked ? null : onTap,
          child: Column(
            children: [
              Container(
                width: lesson.isBoss ? 78 : 68,
                height: lesson.isBoss ? 78 : 68,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  border: status == LessonNodeStatus.active
                      ? Border.all(color: unitColor.withValues(alpha: 0.35), width: 6)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      offset: const Offset(0, 5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(iconData, color: iconColor, size: lesson.isBoss ? 36 : 30, fill: 1),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 140,
                child: Text(
                  Localizations.localeOf(context).languageCode == 'ar'
                      ? lesson.titleAr
                      : lesson.titleEn,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isLocked
                            ? Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
                            : null,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
