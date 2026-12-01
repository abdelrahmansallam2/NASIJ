import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/registration/controllers/verify_email_controller.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _draft = RegistrationDraft(
  role: ChooseRoleOption.customer,
  email: 'alex@example.com',
);

Widget _app(Widget child, {double topInset = 0}) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        padding: EdgeInsets.only(top: topInset),
      ),
      child: child,
    ),
  );
}

void main() {
  testWidgets('NasijBackgroundGlows uses pre-blurred assets once per glow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: Size(390, 844)),
          child: SizedBox(
            width: 390,
            height: 844,
            child: NasijBackgroundGlows(),
          ),
        ),
      ),
    );

    final upper = tester.widget<Positioned>(
      find.byKey(NasijBackgroundGlows.upperKey),
    );
    final lower = tester.widget<Positioned>(
      find.byKey(NasijBackgroundGlows.lowerKey),
    );

    expect(
      upper.left,
      closeTo(NasijBackgroundGlows.defaultUpperBounds.left, 0.01),
    );
    expect(
      upper.top,
      closeTo(NasijBackgroundGlows.defaultUpperBounds.top, 0.01),
    );
    expect(
      upper.width,
      closeTo(NasijBackgroundGlows.defaultUpperBounds.width, 0.01),
    );
    expect(
      upper.height,
      closeTo(NasijBackgroundGlows.defaultUpperBounds.height, 0.01),
    );
    expect(
      lower.left,
      closeTo(NasijBackgroundGlows.defaultLowerBounds.left, 0.01),
    );
    expect(
      lower.top,
      closeTo(NasijBackgroundGlows.defaultLowerBounds.top, 0.01),
    );
    expect(
      lower.width,
      closeTo(NasijBackgroundGlows.defaultLowerBounds.width, 0.01),
    );
    expect(
      lower.height,
      closeTo(NasijBackgroundGlows.defaultLowerBounds.height, 0.01),
    );

    final images = find.byType(Image);
    expect(images, findsNWidgets(2));
    expect(
      tester.widget<Image>(images.at(0)).image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        NasijBackgroundGlows.upperAsset,
      ),
    );
    expect(
      tester.widget<Image>(images.at(1)).image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        NasijBackgroundGlows.lowerAsset,
      ),
    );

    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.byType(DecoratedBox), findsNothing);
    expect(
      tester.widget<IgnorePointer>(find.byType(IgnorePointer)).ignoring,
      isTrue,
    );
    expect(
      tester.widget<ExcludeSemantics>(find.byType(ExcludeSemantics)).excluding,
      isTrue,
    );
  });

  testWidgets('all light screens use one fixed shared glow pair', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final verifyController = VerifyEmailController();
    addTearDown(verifyController.dispose);

    final screens = <Widget>[
      const CreateScreen(),
      const PreviewScreen(),
      const TogetherScreen(),
      const WelcomeScreen(),
      const ChooseRoleScreen(),
      const RegistrationNameScreen(initialDraft: _draft),
      const RegistrationContactScreen(initialDraft: _draft),
      const RegistrationPasswordScreen(initialDraft: _draft),
      VerifyEmailScreen(initialDraft: _draft, controller: verifyController),
      const AccountReadyScreen(),
      const SignInScreen(),
      const ForgotPasswordScreen(),
      const RecoveryVerifyCodeScreen(initialEmail: 'alex@example.com'),
      const NewPasswordScreen(),
      const PasswordUpdatedScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(_app(screen, topInset: 48));
      final reason = screen.runtimeType.toString();
      expect(find.byType(NasijBackgroundGlows), findsOneWidget, reason: reason);
      expect(
        find.byKey(NasijBackgroundGlows.upperKey),
        findsOneWidget,
        reason: reason,
      );
      expect(
        find.byKey(NasijBackgroundGlows.lowerKey),
        findsOneWidget,
        reason: reason,
      );
      expect(
        find.ancestor(
          of: find.byType(NasijBackgroundGlows),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
        reason: '$reason glow must stay fixed outside scrollable content',
      );
    }

    verifyController.dispose();
  });
}
