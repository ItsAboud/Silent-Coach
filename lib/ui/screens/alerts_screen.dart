import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/coach_runtime_controller.dart';
import '../../theme/app_colors.dart';
import '../widgets/fade_alert_chip.dart';

/// التنبيهات الحية — تُمسَح من الذاكرة تلقائيًا بعد نحو ٢٠ ثانية.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<CoachRuntimeController>(
      builder: (context, coach, _) {
        final items = coach.alerts;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
          children: [
            Text(
              'التنبيهات',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              coach.sessionActive
                  ? 'رسائل لحظية من التحليل المحلي — تختفي تلقائيًا دون حفظ'
                  : 'شغّل الجلسة من الرئيسية لتتلقّى ملاحظات أثناء الاستخدام',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'لا تنبيهات حاليًا',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ...items.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FadeAlertChip(
                    message: a.message,
                    icon: a.icon,
                    visible: true,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
