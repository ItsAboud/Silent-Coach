/// أوضاع التدريب — تؤثر على أولويات التنبيهات لاحقًا.
enum CoachMode {
  social,
  focus,
  health,
}

extension CoachModeX on CoachMode {
  String get titleAr => switch (this) {
        CoachMode.social => 'وضع اجتماعي',
        CoachMode.focus => 'وضع تركيز',
        CoachMode.health => 'وضع صحة',
      };

  String get subtitleAr => switch (this) {
        CoachMode.social =>
          'نبرة هادئة وإيقاع متوازن أثناء التواصل',
        CoachMode.focus => 'تقليل تشتت الشاشة والجلوس الطويل',
        CoachMode.health => 'تذكير بالحركة والراحة من الهاتف',
      };
}
