import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/coach_runtime_controller.dart';
import '../../theme/app_colors.dart';
import '../widgets/coach_pulse_button.dart';

/// الشاشة الرئيسية — تشغيل/إيقاف الجلسة وربط فعلي مع محرك التحليل.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<CoachRuntimeController>(
      builder: (context, coach, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Text(
                'Silent Coach',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'مدربك الصامت — لحظي بالكامل على جهازك',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Column(
                  key: ValueKey(coach.sessionActive),
                  children: [
                    Text(
                      coach.sessionActive ? 'يستمع…' : 'متوقف',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      coach.sessionActive
                          ? 'يحلل الصوت والحركة محليًا — لا يُرسل شيء للإنترنت'
                          : 'اضغط الزر لبدء الجلسة (يطلب إذن الميكروفون)',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (coach.sessionError != null) ...[
                const SizedBox(height: 16),
                Text(
                  coach.sessionError!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.goldMuted,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Center(
                child: CoachPulseButton(
                  isActive: coach.sessionActive,
                  onToggle: () => coach.toggleSession(),
                ),
              ),
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}
