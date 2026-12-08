import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sondos2/profile/profile_screen.dart';

void main() {
  testWidgets('profile page displays its main sections', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Mariam Hassan'), findsNWidgets(2));
    expect(find.text('Personal information'), findsOneWidget);
    expect(find.text('Saved inspiration'), findsOneWidget);
  });

  testWidgets('profile actions show feedback instead of doing nothing', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.tap(find.widgetWithText(TextButton, 'Edit').first);
    await tester.pump();

    expect(find.text('Edit profile is not available yet.'), findsOneWidget);
  });

  testWidgets('unavailable tabs explain why navigation did not happen', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pump();

    expect(find.text('Home screen is not available yet.'), findsOneWidget);
  });

  testWidgets('profile content scrolls vertically', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    final scrollable = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Scrollable),
    );
    await tester.drag(scrollable, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(
      tester.state<ScrollableState>(scrollable).position.pixels,
      greaterThan(0),
    );
  });
}
