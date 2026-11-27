import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/features/onboarding/widgets/animated_nasij_logo.dart';

void main() {
  testWidgets('renders NASIJ splash on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const NasijApp());
    await tester.pump();
    await tester.pump(NasijSplashTiming.totalDuration);

    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
