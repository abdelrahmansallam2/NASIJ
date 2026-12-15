import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';

void main() {
  testWidgets('renders NASIJ splash on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const NasijApp());
    await tester.pump();
    await tester.pump(SplashScreen.totalDuration);

    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
