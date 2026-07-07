import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:unit_widget_testing/app.dart';

void main() {
  testWidgets('Counter Widget Tests (Increment, Decrement, Reset)', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // 1. Test Increment
    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // trigger UI rebuild

    // Verify that our counter has incremented to 1.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);

    // 2. Test Decrement
    // Tap the '-' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();

    // Verify that our counter has decremented back to 0.
    expect(find.text('1'), findsNothing);
    expect(find.text('0'), findsOneWidget);

    // Test Decrement below 0 (should stay at 0 based on logic)
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('0'), findsOneWidget); // Tetap 0

    // 3. Test Reset
    // Add twice to make it 2
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    // Tap the refresh icon
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();

    // Verify it is back to 0
    expect(find.text('2'), findsNothing);
    expect(find.text('0'), findsOneWidget);
  });
}
