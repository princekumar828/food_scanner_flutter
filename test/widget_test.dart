// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:food_scanner_flutter_app/main.dart';

void main() {
  testWidgets('Food Scanner smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FoodScannerApp());

    // Verify that our app starts up without crashing.
    expect(find.text('Food Scanner'), findsOneWidget);
  });
}
