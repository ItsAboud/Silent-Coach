import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../controllers/coach_runtime_controller.dart';
import '../theme/app_theme.dart';
import '../ui/shell/main_shell.dart';

/// جذر التطبيق — اتجاه RTL وعربية افتراضية للواجهة.
class SilentCoachApp extends StatelessWidget {
  const SilentCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Silent Coach',
      theme: buildAppTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: ChangeNotifierProvider(
        create: (_) => CoachRuntimeController(),
        child: const MainShell(),
      ),
    );
  }
}
