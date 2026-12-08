import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/profile/profile_screen.dart';
import 'package:nasij/shared/widgets/nasij_exact_logo.dart';
import 'package:nasij/shared/widgets/nasij_floating_bottom_bar.dart';

void main() {
  testWidgets('profile page displays its main sections', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Mariam Hassan'), findsNWidgets(2));
    expect(find.text('Personal information'), findsOneWidget);
    expect(find.text('Saved inspiration'), findsOneWidget);
    expect(find.byType(NasijExactLogo), findsOneWidget);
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

  testWidgets('profile settings and sign out are reachable by scrolling', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    final navBar = find.byType(NasijFloatingBottomBar);
    final navBarTop = tester.getTopLeft(navBar).dy;
    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Saved inspiration'), findsOneWidget);
    expect(find.text('Delivery & payments'), findsOneWidget);
    expect(find.text('Account settings'), findsOneWidget);
    expect(find.text('Help & support'), findsOneWidget);
    expect(find.text('Sign out').hitTestable(), findsOneWidget);
    expect(
      tester.getTopLeft(navBar).dy,
      greaterThan(tester.getBottomLeft(find.text('Sign out')).dy),
    );
    expect(tester.getTopLeft(navBar).dy, navBarTop);
  });
}
