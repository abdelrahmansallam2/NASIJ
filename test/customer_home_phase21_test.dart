import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

const _userId = '45bd63bb-9811-4f27-bd48-86749548ad99';
const _topInset = 44.0;

AuthSession _session() => AuthSession(
  accessToken: 'test-token',
  expiresAtUtc: DateTime.utc(2099),
  userId: _userId,
  name: 'Ada Lovelace',
  email: 'ada@example.com',
  role: 1,
);

Map<String, Object?> _profileJson() => {
  'id': _userId,
  'name': 'Ada Profile',
  'email': 'profile@example.com',
  'accountStatus': 0,
  'role': 1,
  'createdAtUtc': '2024-03-01T12:30:00Z',
  'lastLoginAtUtc': null,
  'customerType': null,
  'phoneNumber': null,
  'preferences': null,
  'specialization': null,
  'bio': null,
  'experienceYears': null,
  'factoryName': null,
  'country': null,
  'city': null,
  'address': null,
  'productionCapacityPerMonth': null,
};

Widget _app(
  Widget home, {
  Locale locale = const Locale('en'),
  bool reducedMotion = false,
  double topInset = _topInset,
}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: EdgeInsets.only(top: topInset),
      viewPadding: EdgeInsets.only(top: topInset),
      disableAnimations: reducedMotion,
    ),
    child: child!,
  ),
  home: home,
);

Future<CustomerHomeScreen> _pumpHome(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool reducedMotion = false,
  bool resize = true,
  double width = 393,
}) async {
  if (resize) {
    tester.view.physicalSize = Size(width * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  final sessionStore = AuthSessionStore()..establish(_session());
  final client = MockClient(
    (request) async => http.Response(
      jsonEncode(_profileJson()),
      200,
      headers: const {'content-type': 'application/json'},
    ),
  );
  final profileStore = CurrentUserStore(
    authSessionStore: sessionStore,
    apiClient: CurrentUserApiClient(httpClient: client),
  );
  addTearDown(client.close);
  addTearDown(sessionStore.dispose);
  addTearDown(profileStore.dispose);

  final screen = CustomerHomeScreen(
    authSessionStore: sessionStore,
    currentUserStore: profileStore,
    onSignOut: () {},
    onSessionUnavailable: () {},
  );
  await tester.pumpWidget(
    _app(screen, locale: locale, reducedMotion: reducedMotion),
  );
  await tester.pumpAndSettle();
  return screen;
}

Future<void> _pumpProfile(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double width = 393,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = Size(width * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    _app(
      const DesignerDetailScreen(designerId: 'laila'),
      locale: locale,
      reducedMotion: reducedMotion,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _systemUiRegion() => find.byWidgetPredicate(
  (widget) => widget is AnnotatedRegion<SystemUiOverlayStyle>,
);

void main() {
  group('home hero uses the four original garment cut-outs', () {
    testWidgets('renders four pages and four synchronised dots', (
      tester,
    ) async {
      await _pumpHome(tester);

      final pageView = tester.widget<PageView>(
        find.byKey(CustomerHomeScreen.heroPagesKey),
      );
      expect(pageView.childrenDelegate.estimatedChildCount, 4);

      for (var index = 0; index < 4; index++) {
        expect(
          find.byKey(CustomerHomeScreen.heroDotKey(index)),
          findsOneWidget,
        );
      }
      expect(find.byKey(CustomerHomeScreen.heroDotKey(4)), findsNothing);

      // Dots carry a 6 px horizontal margin: 24 px active, 12 px idle. The
      // blazer is the centred reference page, so dot 1 starts active.
      expect(
        tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(1))).width,
        24,
      );
      expect(
        tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(0))).width,
        12,
      );

      // Swiping forwards moves the active dot with the page.
      await tester.drag(
        find.byKey(CustomerHomeScreen.heroPagesKey),
        const Offset(-260, 0),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(2))).width,
        24,
      );
      expect(
        tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(1))).width,
        12,
      );

      // And the fourth original garment is reachable.
      await tester.drag(
        find.byKey(CustomerHomeScreen.heroPagesKey),
        const Offset(-260, 0),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(3))).width,
        24,
      );
    });

    testWidgets('keeps four pages with reduced motion enabled', (tester) async {
      await _pumpHome(tester, reducedMotion: true);

      expect(
        tester
            .widget<PageView>(find.byKey(CustomerHomeScreen.heroPagesKey))
            .childrenDelegate
            .estimatedChildCount,
        4,
      );
      expect(find.byKey(CustomerHomeScreen.heroDotKey(3)), findsOneWidget);
    });
  });

  testWidgets('continue project keeps the original linen garment image', (
    tester,
  ) async {
    await _pumpHome(tester);

    final image = tester.widget<NasijImage>(
      find.byKey(CustomerHomeScreen.continueImageKey),
    );
    expect(image.asset, 'assets/images/customer/hero_linen.png');
    expect(image.fit, BoxFit.cover);
    expect(tester.takeException(), isNull);
  });

  group('designer profile typography matches the export', () {
    testWidgets('identity and section headings use Inter', (tester) async {
      await _pumpProfile(tester);
      final l10n = lookupAppLocalizations(const Locale('en'));

      final name = tester.widget<Text>(
        find.byKey(DesignerDetailScreen.nameKey),
      );
      expect(name.style?.fontFamily, NasijTextStyles.fontFamily);
      expect(name.style?.fontWeight, FontWeight.w600);

      for (final heading in <String>[
        l10n.customerHomeDesignLanguage,
        l10n.customerHomePortfolio,
        l10n.customerHomeClientLove,
      ]) {
        final text = tester.widget<Text>(find.text(heading).first);
        expect(
          text.style?.fontFamily,
          NasijTextStyles.fontFamily,
          reason: heading,
        );
      }
    });

    testWidgets('the featured piece title keeps the editorial serif', (
      tester,
    ) async {
      await _pumpProfile(tester);

      final featuredTitle = tester.widget<Text>(find.text('Tailored Blazer'));
      expect(featuredTitle.style?.fontFamily, NasijTextStyles.serifFamily);
    });

    testWidgets('keeps Inter on Omar and Nour profiles', (tester) async {
      for (final id in <String>['omar', 'nour']) {
        await tester.pumpWidget(_app(DesignerDetailScreen(designerId: id)));
        await tester.pumpAndSettle();
        final name = tester.widget<Text>(
          find.byKey(DesignerDetailScreen.nameKey),
        );
        expect(name.style?.fontFamily, NasijTextStyles.fontFamily);
      }
    });
  });

  group('designer profile edge-to-edge status bar', () {
    testWidgets('header fills the status inset without a second gap', (
      tester,
    ) async {
      await _pumpProfile(tester);

      final header = tester.getRect(find.byKey(DesignerDetailScreen.headerKey));
      final cover = tester.getRect(find.byKey(DesignerDetailScreen.coverKey));

      // The ivory header starts at the physical top and covers the inset.
      expect(header.top, 0);
      expect(header.height, greaterThan(_topInset));
      // Content starts below the inset plus the compact header row only.
      expect(cover.top, header.height);
      expect(cover.top, _topInset + 44);
    });

    testWidgets('uses a transparent status bar with dark system icons', (
      tester,
    ) async {
      await _pumpProfile(tester);

      expect(_systemUiRegion(), findsWidgets);
      SystemUiOverlayStyle? style;
      for (final element in _systemUiRegion().evaluate()) {
        final widget = element.widget as AnnotatedRegion<SystemUiOverlayStyle>;
        if (widget.value.statusBarColor == Colors.transparent) {
          style = widget.value;
          break;
        }
      }
      expect(style, isNotNull);
      expect(style!.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.dark);
    });

    testWidgets('respects different top insets', (tester) async {
      for (final inset in <double>[0, 24, 44, 59]) {
        await tester.pumpWidget(
          _app(
            const DesignerDetailScreen(designerId: 'laila'),
            topInset: inset,
          ),
        );
        await tester.pumpAndSettle();

        final header = tester.getRect(
          find.byKey(DesignerDetailScreen.headerKey),
        );
        final cover = tester.getRect(find.byKey(DesignerDetailScreen.coverKey));
        expect(header.top, 0);
        expect(header.height, inset + 44);
        expect(cover.top, inset + 44);
      }
    });
  });

  testWidgets('home and profile fit 320 to 430 px without overflow', (
    tester,
  ) async {
    for (final width in <double>[320, 360, 375, 393, 412, 430]) {
      tester.view.physicalSize = Size(width * 3, 852 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _app(const DesignerDetailScreen(designerId: 'laila')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'laila at $width');

      await _pumpHome(tester, resize: false, width: width);
      expect(tester.takeException(), isNull, reason: 'home at $width');
    }
  });

  testWidgets('Arabic profile mirrors without overflow', (tester) async {
    await _pumpProfile(tester, locale: const Locale('ar'), width: 320);

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(
        tester.element(find.byKey(DesignerDetailScreen.nameKey)),
      ),
      TextDirection.rtl,
    );
  });
}
