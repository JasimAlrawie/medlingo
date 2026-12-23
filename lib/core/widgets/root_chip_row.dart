import 'package:flutter/material.dart';
import '../database/term_models.dart';
import '../theme/app_colors.dart';
import 'ltr_medical_text.dart';

class RootChipRow extends StatelessWidget {
  const RootChipRow({
    super.key,
    required this.roots,
    required this.isArabic,
    this.compact = false,
  });

  final List<RootPart> roots;
  final bool isArabic;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: roots.map((part) {
          final color = AppColors.rootTypeColor(part.type);
          final meaning = isArabic ? part.meaningAr : part.meaningEn;
          return Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LtrMedicalText(
                  part.part,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 13 : 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meaning,
                  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
