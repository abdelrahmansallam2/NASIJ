import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/app/settings/app_settings_controller.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('English locale resolves to LTR', (WidgetTester tester) async {
    final controller = AppSettingsController(
      preferences: await SharedPreferences.getInstance(),
    );
    await controller.load();
    await controller.setLocale(const Locale('en'));

    await tester.pumpWidget(NasijApp(settingsController: controller));
    await tester.pump(const Duration(milliseconds: 2200));

    final direction = Directionality.of(
      tester.element(find.byType(SplashScreen)),
    );
    expect(direction, TextDirection.ltr);
  });

  testWidgets('Arabic locale resolves to RTL', (WidgetTester tester) async {
    final controller = AppSettingsController(
      preferences: await SharedPreferences.getInstance(),
    );
    await controller.load();
    await controller.setLocale(const Locale('ar'));

    await tester.pumpWidget(NasijApp(settingsController: controller));
    await tester.pump(const Duration(milliseconds: 2200));

    final direction = Directionality.of(
      tester.element(find.byType(SplashScreen)),
    );
    expect(direction, TextDirection.rtl);
  });

  testWidgets('theme overrides reach MaterialApp', (WidgetTester tester) async {
    final controller = AppSettingsController(
      preferences: await SharedPreferences.getInstance(),
    );
    await controller.load();

    await tester.pumpWidget(NasijApp(settingsController: controller));
    await tester.pump(const Duration(milliseconds: 2200));
    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);

    await controller.setThemeMode(ThemeMode.light);
    await tester.pump();
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    await controller.setThemeMode(ThemeMode.dark);
    await tester.pump();
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('saved settings are restored on load', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'settings.localeCode': 'ar',
      'settings.themeMode': 'dark',
    });
    final controller = AppSettingsController(
      preferences: await SharedPreferences.getInstance(),
    );
    await controller.load();

    expect(controller.locale, const Locale('ar'));
    expect(controller.themeMode, ThemeMode.dark);

    await tester.pumpWidget(NasijApp(settingsController: controller));
    await tester.pump(const Duration(milliseconds: 2200));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('ar'));
    expect(app.themeMode, ThemeMode.dark);
  });
}
