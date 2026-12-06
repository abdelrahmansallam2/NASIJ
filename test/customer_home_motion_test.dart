import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';

void main() {
  test('Customer routes use a consistent reversible transition duration', () {
    final route = NasijPageRoute<void>(builder: (_) => const SizedBox());
    expect(route.transitionDuration, NasijMotion.screen);
    expect(route.reverseTransitionDuration, NasijMotion.screen);
  });

  testWidgets('scroll reveal runs once and remains visible when revisited', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                const SizedBox(height: 620),
                NasijScrollReveal(
                  scrollController: controller,
                  child: const SizedBox(
                    key: Key('revealed-section'),
                    height: 100,
                    child: Text('Section'),
                  ),
                ),
                const SizedBox(height: 500),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    final reveal = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const Key('revealed-section')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(reveal.opacity.value, 0);

    final revealScroll = controller.animateTo(
      560,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    await tester.pumpAndSettle();
    await revealScroll;
    expect(reveal.opacity.value, 1);

    final returnScroll = controller.animateTo(
      0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
    await tester.pumpAndSettle();
    await returnScroll;
    expect(reveal.opacity.value, 1);
  });

  testWidgets('reduced motion skips reveal and skeleton animation', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: [
                  NasijScrollReveal(
                    scrollController: controller,
                    child: const SizedBox(
                      key: Key('reduced-section'),
                      height: 50,
                    ),
                  ),
                  const NasijSkeleton(width: 120, height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(NasijMotion.reduced(tester.element(find.byType(Scaffold))), isTrue);
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const Key('reduced-section')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('press scale responds to touch and returns to rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NasijPressScale(
              child: FilledButton(onPressed: () {}, child: const Text('Tap')),
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(FilledButton)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.scale, lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testWidgets(
    'skeleton shimmer stops when its loading placeholder is removed',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: NasijSkeleton(width: 180, height: 70)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(find.byType(NasijSkeleton), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pumpAndSettle();
      expect(find.byType(NasijSkeleton), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('local image assets retain their layout and resolve', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            height: 160,
            child: NasijImage(
              asset: 'assets/images/customer/hero_linen.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Image)), const Size(120, 160));
    expect(tester.takeException(), isNull);
  });
}
