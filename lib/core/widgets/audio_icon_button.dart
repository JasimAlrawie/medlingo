import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../services/tts_service.dart';
import '../theme/app_colors.dart';

class AudioIconButton extends ConsumerWidget {
  const AudioIconButton({
    super.key,
    required this.text,
    this.slow = false,
    this.label,
    this.color = AppColors.primaryTeal,
    this.size = 24,
  });

  final String text;
  final bool slow;
  final String? label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tts = ref.read(ttsServiceProvider);
    final icon = slow ? Symbols.slow_motion_video_rounded : Symbols.volume_up_rounded;

    if (label != null) {
      return OutlinedButton.icon(
        onPressed: () => tts.speakEnglish(text, slow: slow),
        icon: Icon(icon, color: color, size: 20),
        label: Text(
          label!,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      );
    }

    return IconButton.filledTonal(
      onPressed: () => tts.speakEnglish(text, slow: slow),
      icon: Icon(icon, color: color, size: size),
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.12),
      ),
    );
  }
}
