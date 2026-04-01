import 'package:flutter_test/flutter_test.dart';

import 'package:silent_coach/app/silent_coach_app.dart';

void main() {
  testWidgets('Silent Coach يعرض الشاشة الرئيسية', (WidgetTester tester) async {
    await tester.pumpWidget(const SilentCoachApp());
    await tester.pumpAndSettle();

    expect(find.text('Silent Coach'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
  });
}
