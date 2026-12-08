import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

void main() {
  testWidgets('choose role artwork mapping', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale('en'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: Size(390, 844), padding: EdgeInsets.only(top: 47, bottom: 34)),
        child: ChooseRoleScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    String assetFor(Key key) {
      final image = tester.widget<Image>(find.descendant(of: find.byKey(key), matching: find.byType(Image)).last);
      return (image.image as AssetImage).assetName;
    }

    expect(assetFor(ChooseRoleScreen.customerKey), 'assets/images/role_customer_export_dress_form.png');
    expect(assetFor(ChooseRoleScreen.designerKey), 'assets/images/role_designer_pattern.png');
    expect(assetFor(ChooseRoleScreen.factoryKey), 'assets/images/role_factory_tailor_dress_form.png');
  });
}
