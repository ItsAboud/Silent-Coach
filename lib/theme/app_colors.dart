import 'package:flutter/material.dart';

/// ألوان التطبيق الثابتة — لوحة داكنة مع ذهبي (#C9A14A).
abstract final class AppColors {
  /// خلفية رئيسية شبه سوداء.
  static const Color background = Color(0xFF0A0A0B);

  /// طبقة علوية رمادية غامقة للتدرجات.
  static const Color backgroundElevated = Color(0xFF121214);

  /// لون أساسي (ذهبي).
  static const Color gold = Color(0xFFC9A14A);

  /// ذهبي باهت للحدود والتلميحات.
  static const Color goldMuted = Color(0xFF9A7E3E);

  /// نص أبيض ناعم.
  static const Color textPrimary = Color(0xFFF5F3EF);

  /// نص ثانوي.
  static const Color textSecondary = Color(0xFFB8B5AE);

  /// زجاج — طبقة بيضاء شفافة منخفضة الألفا.
  static const Color glassFill = Color(0x12FFFFFF);

  /// حدود الزجاج.
  static const Color glassBorder = Color(0x22FFFFFF);

  /// لون ظل داخلي للبطاقات.
  static const Color glassHighlight = Color(0x0AFFFFFF);
}
