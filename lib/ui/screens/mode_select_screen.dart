import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/coach_runtime_controller.dart';
import '../../models/coach_mode.dart';
import '../../theme/app_colors.dart';
import '../widgets/glass_container.dart';

/// اختيار وضع التدريب — يؤثر على عتبات التنبيهات (مدة الشاشة، التمرير…).
class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  static final Map<CoachMode, IconData> _icons = {
    CoachMode.social: Icons.groups_2_outlined,
    CoachMode.focus: Icons.center_focus_strong_outlined,
    CoachMode.health: Icons.spa_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coach = context.watch<CoachRuntimeController>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
      children: [
        Text(
          'اختر الوضع',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          'يُحدد الأولويات للتنبيهات لاحقًا — لا يُحفظ بعد إغلاق التطبيق',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        ...CoachMode.values.map((mode) {
          final icon = _icons[mode]!;
          final selected = mode == coach.mode;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AnimatedScale(
              scale: selected ? 1.02 : 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => coach.setMode(mode),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected
                            ? AppColors.gold.withValues(alpha: 0.85)
                            : AppColors.glassBorder,
                        width: selected ? 1.6 : 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.18),
                                blurRadius: 22,
                                spreadRadius: 0,
                              ),
                            ]
                          : [],
                    ),
                    child: GlassContainer(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(18),
                      blurSigma: 16,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.gold.withValues(alpha: 0.15)
                                  : AppColors.glassHighlight,
                              border: Border.all(
                                color: AppColors.glassBorder,
                              ),
                            ),
                            child: Icon(
                              icon,
                              color: selected
                                  ? AppColors.gold
                                  : AppColors.textSecondary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mode.titleAr,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  mode.subtitleAr,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.gold,
                              size: 26,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
