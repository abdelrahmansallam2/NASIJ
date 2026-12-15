import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/auth/controllers/otp_code_controller.dart';
import 'package:nasij/features/auth/widgets/auth_password_visibility_toggle.dart';
import 'package:nasij/features/auth/widgets/otp_code_input.dart';
import 'package:nasij/features/auth/registration/widgets/registration_progress_segment.dart';

void main() {
  testWidgets('auth route slides and fades forward, then reverses on back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-auth-route'),
              onPressed: () => Navigator.of(context).push<void>(
                NasijPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: Center(
                      child: TextButton(
                        key: const Key('close-auth-route'),
                        onPressed: Navigator.of(context).pop,
                        child: const Text('Back'),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-auth-route')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.byKey(const Key('close-auth-route')), findsOneWidget);
    final slide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.byKey(const Key('close-auth-route')),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(slide.position.value.dx, greaterThan(0));
    expect(slide.position.value.dx, lessThan(0.045));

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('close-auth-route')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.byKey(const Key('open-auth-route')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('registration progress fills smoothly and clears on backward', (
    tester,
  ) async {
    var step = 2;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                RegistrationProgressSegment(active: step >= 1, scale: 1),
                RegistrationProgressSegment(
                  active: step >= 2,
                  scale: 1,
                  animateOnFirstFrame: true,
                ),
                RegistrationProgressSegment(active: step >= 3, scale: 1),
                TextButton(
                  key: const Key('back-step'),
                  onPressed: () => setState(() => step = 1),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final segments = find.byType(RegistrationProgressSegment);
    expect(segments, findsNWidgets(3));
    await tester.pump(const Duration(milliseconds: 120));
    final inFlightFill = find.descendant(
      of: segments.at(1),
      matching: find.byType(DecoratedBox),
    );
    final fill =
        (tester.widget<DecoratedBox>(inFlightFill).decoration as BoxDecoration)
            .color!;
    expect(fill, isNot(const Color(0x1A164B3F)));
    expect(fill, isNot(const Color(0xFF164B3F)));

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('back-step')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      (tester.widget<DecoratedBox>(inFlightFill).decoration as BoxDecoration)
          .color,
      isNot(const Color(0x1A164B3F)),
    );
    await tester.pumpAndSettle();
    expect(
      (tester.widget<DecoratedBox>(inFlightFill).decoration as BoxDecoration)
          .color,
      const Color(0x1A164B3F),
    );
  });

  testWidgets('validation message fades and moves without changing its text', (
    tester,
  ) async {
    var visible = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                NasijAnimatedMessage(
                  child: visible
                      ? const Text('Check your email', key: Key('auth-error'))
                      : null,
                ),
                TextButton(
                  key: const Key('show-error'),
                  onPressed: () => setState(() => visible = true),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('show-error')));
    await tester.pump();
    final message = find.byKey(const Key('auth-error'));
    expect(message, findsOneWidget);
    final opacity = tester.widget<FadeTransition>(
      find.ancestor(of: message, matching: find.byType(FadeTransition)).first,
    );
    expect(opacity.opacity.value, 0);
    await tester.pump(const Duration(milliseconds: 120));
    expect(opacity.opacity.value, greaterThan(0));
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
  });

  testWidgets('reduced motion avoids route translation', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-reduced-route'),
              onPressed: () => Navigator.of(context).push<void>(
                NasijPageRoute<void>(
                  builder: (_) => const Scaffold(
                    body: Text('Reduced route', key: Key('reduced-route')),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-reduced-route')));
    await tester.pump();
    await tester.pump();
    expect(
      NasijMotion.reduced(tester.element(find.text('Reduced route'))),
      isTrue,
    );
    expect(
      find.ancestor(
        of: find.text('Reduced route'),
        matching: find.byType(SlideTransition),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('password visibility icon crossfades without changing behavior', (
    tester,
  ) async {
    var obscure = true;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: AuthPasswordVisibilityToggle(
              scale: 1,
              obscure: obscure,
              tooltip: 'Show password',
              onPressed: () => setState(() => obscure = !obscure),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(obscure, isFalse);
    expect(find.byKey(const ValueKey(false)), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('OTP digit entry feedback follows focus and returns to rest', (
    tester,
  ) async {
    final controller = OtpCodeController(resendRequest: () async => true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 342,
              child: OtpCodeInput(
                controller: controller,
                scale: 1,
                fieldKey: (index) => ValueKey('otp-$index'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('otp-0')));
    await tester.enterText(find.byKey(const ValueKey('otp-0')), '1');
    await tester.pump();

    final input = find.byKey(const ValueKey('otp-0'));
    final feedback = tester.widget<AnimatedScale>(
      find.ancestor(of: input, matching: find.byType(AnimatedScale)).first,
    );
    expect(feedback.scale, greaterThan(1));
    expect(controller.code, '1');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedScale>(
            find
                .ancestor(of: input, matching: find.byType(AnimatedScale))
                .first,
          )
          .scale,
      1,
    );
    expect(tester.takeException(), isNull);
    controller.dispose();
  });
}
