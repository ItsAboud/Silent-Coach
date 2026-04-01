import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'glass_container.dart';

/// بطاقة تنبيه صغيرة مع دخول/خروج ناعم — للمعاينة البصرية في المرحلة 1.
class FadeAlertChip extends StatelessWidget {
  const FadeAlertChip({
    super.key,
    required this.message,
    required this.visible,
    this.icon = Icons.info_outline_rounded,
  });

  final String message;
  final bool visible;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        child: IgnorePointer(
          ignoring: !visible,
          child: GlassContainer(
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            blurSigma: 14,
            child: Row(
              children: [
                Icon(icon, color: AppColors.gold, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
