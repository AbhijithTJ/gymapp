// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:arnold/main.dart';

void main() {
  testWidgets('Arnold app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ArnoldApp());

    // Verify that splash screen shows Arnold text
    expect(find.text('Arnold'), findsOneWidget);
    
    // Wait for splash screen timer to complete
    await tester.pumpAndSettle(const Duration(seconds: 4));
    
    // Verify we're now on the login screen
    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
