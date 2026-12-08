import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _userId = '45bd63bb-9811-4f27-bd48-86749548ad99';

AuthSession _session({int role = 1}) => AuthSession(
  accessToken: 'test-token',
  expiresAtUtc: DateTime.utc(2099),
  userId: _userId,
  name: 'Ada Lovelace',
  email: 'ada@example.com',
  role: role,
);

Map<String, Object?> _profileJson({
  int role = 1,
  String name = 'Ada Profile',
  String email = 'profile@example.com',
}) => {
  'id': _userId,
  'name': name,
  'email': email,
  'accountStatus': 0,
  'role': role,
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

Finder get _verticalScrollable => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Widget _app({
  required AuthSessionStore sessionStore,
  required CurrentUserStore profileStore,
  Locale locale = const Locale('en'),
  VoidCallback? onSignOut,
  VoidCallback? onSessionUnavailable,
  bool reducedMotion = false,
}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
    child: child!,
  ),
  home: CustomerHomeScreen(
    authSessionStore: sessionStore,
    currentUserStore: profileStore,
    onSignOut: onSignOut ?? () {},
    onSessionUnavailable: onSessionUnavailable ?? () {},
  ),
);

Future<AuthSessionStore> _pumpHome(
  WidgetTester tester, {
  double width = 393,
  double height = 852,
  Locale locale = const Locale('en'),
  int role = 1,
  List<http.Request>? requests,
  Completer<http.Response>? profileResponse,
  VoidCallback? onSignOut,
  VoidCallback? onSessionUnavailable,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final sessionStore = AuthSessionStore()..establish(_session(role: role));
  final client = MockClient((request) {
    requests?.add(request);
    if (profileResponse != null) return profileResponse.future;
    return Future.value(
      http.Response(
        jsonEncode(_profileJson(role: role)),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
  });
  final profileStore = CurrentUserStore(
    authSessionStore: sessionStore,
    apiClient: CurrentUserApiClient(httpClient: client),
  );
  addTearDown(client.close);
  addTearDown(sessionStore.dispose);
  addTearDown(profileStore.dispose);

  await tester.pumpWidget(
    _app(
      sessionStore: sessionStore,
      profileStore: profileStore,
      locale: locale,
      onSignOut: onSignOut,
      onSessionUnavailable: onSessionUnavailable,
      reducedMotion: reducedMotion,
    ),
  );
  await tester.pumpAndSettle();
  return sessionStore;
}

Future<void> _scrollToBottom(WidgetTester tester) async {
  for (var index = 0; index < 10; index++) {
    await tester.drag(_verticalScrollable, const Offset(0, -520));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('customer home shows each section in the reference order', (
    tester,
  ) async {
    await _pumpHome(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
    expect(find.text(l10n.customerHomeEyebrow), findsOneWidget);
    expect(find.text(l10n.customerHomeHeroTitle), findsOneWidget);
    final heroHeadlineFade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text(l10n.customerHomeHeroTitle),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(heroHeadlineFade.opacity.value, 1);
    expect(find.text(l10n.customerHomeHeroSupport), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.startDesignKey), findsOneWidget);
    expect(find.text(l10n.customerHomeContinueTitle), findsOneWidget);
    expect(find.text(l10n.customerHomeDesignersHeading), findsOneWidget);
    expect(find.text(l10n.customerHomeCategoriesHeading), findsOneWidget);
    expect(find.text(l10n.customerHomeEditorialHeading), findsOneWidget);
    expect(find.text(l10n.customerHomeStepsHeading), findsOneWidget);
    expect(find.text(l10n.customerHomeClosingTitle), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.findDesignerKey), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.bottomNavKey), findsOneWidget);
  });

  testWidgets('bottom navigation artwork is bundled', (tester) async {
    const assets = <String>[
      'assets/images/customer/nav_home.png',
      'assets/images/customer/nav_designers.png',
      'assets/images/customer/nav_create.png',
      'assets/images/customer/nav_projects.png',
      'assets/images/customer/nav_inbox.png',
    ];
    for (final asset in assets) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(0), reason: asset);
      final bytes = data.buffer.asUint8List();
      expect(bytes.take(4), <int>[0x89, 0x50, 0x4E, 0x47], reason: asset);
    }
  });

  testWidgets('bottom navigation matches the Figma metrics and artwork', (
    tester,
  ) async {
    await _pumpHome(tester);

    final bar = tester.getRect(find.byKey(CustomerHomeScreen.bottomNavKey));
    expect(bar.left, 10);
    expect(bar.width, 373);
    expect(bar.height, 49);
    expect(bar.bottom, 842);

    final home = tester.getSize(find.byKey(CustomerHomeScreen.homeTabKey));
    final designers = tester.getSize(
      find.byKey(CustomerHomeScreen.designersTabKey),
    );
    final create = tester.getSize(find.byKey(CustomerHomeScreen.createTabKey));
    final projects = tester.getSize(
      find.byKey(CustomerHomeScreen.projectsTabKey),
    );
    final inbox = tester.getSize(find.byKey(CustomerHomeScreen.inboxTabKey));
    for (final size in [home, designers, create, projects, inbox]) {
      expect(size.width, closeTo(70, 0.01));
      expect(size.height, closeTo(46.226, 0.01));
    }

    // Selection sits exactly on Home and uses the reference pill.
    expect(find.byKey(CustomerHomeScreen.homePillKey), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.designersPillKey), findsNothing);
    final pill = tester.getSize(find.byKey(CustomerHomeScreen.homePillKey));
    expect(pill.width, 56);
    expect(pill.height, closeTo(31.434, 0.001));

    final circle = tester.getSize(
      find.byKey(CustomerHomeScreen.createCircleKey),
    );
    expect(circle.width, 32);
    expect(circle.height, 32);

    final expectedIcons = <Key, ({String asset, double size})>{
      CustomerHomeScreen.homeTabKey: (
        asset: 'assets/images/customer/nav_home.png',
        size: 22,
      ),
      CustomerHomeScreen.designersTabKey: (
        asset: 'assets/images/customer/nav_designers.png',
        size: 22,
      ),
      CustomerHomeScreen.createTabKey: (
        asset: 'assets/images/customer/nav_create.png',
        size: 24,
      ),
      CustomerHomeScreen.projectsTabKey: (
        asset: 'assets/images/customer/nav_projects.png',
        size: 22,
      ),
      CustomerHomeScreen.inboxTabKey: (
        asset: 'assets/images/customer/nav_inbox.png',
        size: 22,
      ),
    };
    for (final entry in expectedIcons.entries) {
      final image = find.descendant(
        of: find.byKey(entry.key),
        matching: find.byType(Image),
      );
      expect(image, findsOneWidget);
      expect(tester.widget<Image>(image).image, AssetImage(entry.value.asset));
      expect(tester.getSize(image), Size.square(entry.value.size));
    }
  });

  testWidgets('bottom navigation moves the selection to designers', (
    tester,
  ) async {
    await _pumpHome(tester);
    final headerBottom = tester
        .getRect(find.byKey(CustomerHomeScreen.headerKey))
        .bottom;

    expect(find.byKey(CustomerHomeScreen.homePillKey), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.designersPillKey), findsNothing);
    final homePillCenter = tester
        .getRect(find.byKey(CustomerHomeScreen.homePillKey))
        .center
        .dx;

    await tester.tap(find.byKey(CustomerHomeScreen.designersTabKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    final movingDesignersPillCenter = tester
        .getRect(find.byKey(CustomerHomeScreen.designersPillKey))
        .center
        .dx;
    expect(movingDesignersPillCenter, greaterThan(homePillCenter));
    await tester.pumpAndSettle();

    expect(find.byKey(CustomerHomeScreen.homePillKey), findsNothing);
    expect(find.byKey(CustomerHomeScreen.designersPillKey), findsOneWidget);
    final designersPill = tester.getSize(
      find.byKey(CustomerHomeScreen.designersPillKey),
    );
    expect(designersPill.width, 56);
    expect(designersPill.height, closeTo(31.434, 0.001));
    final heading = tester.getRect(
      find.byKey(CustomerHomeScreen.designersHeadingKey),
    );
    expect(heading.top, greaterThanOrEqualTo(headerBottom));
    expect(heading.top, lessThan(852 * 0.5));
    expect(
      find.byKey(CustomerHomeScreen.designersHeadingKey).hitTestable(),
      findsOneWidget,
    );

    await tester.tap(find.byKey(CustomerHomeScreen.homeTabKey));
    await tester.pumpAndSettle();

    expect(find.byKey(CustomerHomeScreen.homePillKey), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.designersPillKey), findsNothing);
    expect(
      tester.state<ScrollableState>(_verticalScrollable).position.pixels,
      0,
    );
  });

  testWidgets('bottom navigation mirrors in Arabic without changing metrics', (
    tester,
  ) async {
    await _pumpHome(tester, locale: const Locale('ar'));

    final bar = tester.getRect(find.byKey(CustomerHomeScreen.bottomNavKey));
    expect(bar.left, 10);
    expect(bar.width, 373);
    expect(bar.height, 49);

    final homeCenter = tester
        .getRect(find.byKey(CustomerHomeScreen.homeTabKey))
        .center
        .dx;
    final inboxCenter = tester
        .getRect(find.byKey(CustomerHomeScreen.inboxTabKey))
        .center
        .dx;
    expect(homeCenter, greaterThan(inboxCenter));
    expect(find.byKey(CustomerHomeScreen.homePillKey), findsOneWidget);
  });

  testWidgets('selected pill stays centered on its icon at phone widths', (
    tester,
  ) async {
    for (final width in <double>[393, 360, 320]) {
      for (final locale in <Locale>[const Locale('en'), const Locale('ar')]) {
        await _pumpHome(tester, width: width, locale: locale);

        void expectAligned(Key pillKey, Key tabKey) {
          final pillCenter = tester.getRect(find.byKey(pillKey)).center;
          final iconCenter = tester.getRect(find.byKey(tabKey)).center;
          expect(pillCenter.dx, closeTo(iconCenter.dx, 0.5));
          expect(pillCenter.dy, closeTo(iconCenter.dy, 0.5));
        }

        expectAligned(
          CustomerHomeScreen.homePillKey,
          CustomerHomeScreen.homeTabKey,
        );
        for (var cycle = 0; cycle < 2; cycle++) {
          await tester.tap(find.byKey(CustomerHomeScreen.designersTabKey));
          await tester.pump(const Duration(milliseconds: 160));
          await tester.pumpAndSettle();
          expectAligned(
            CustomerHomeScreen.designersPillKey,
            CustomerHomeScreen.designersTabKey,
          );
          await tester.tap(find.byKey(CustomerHomeScreen.homeTabKey));
          await tester.pumpAndSettle();
          expectAligned(
            CustomerHomeScreen.homePillKey,
            CustomerHomeScreen.homeTabKey,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('reduced motion switches the selected pill without drifting', (
    tester,
  ) async {
    await _pumpHome(tester, reducedMotion: true);
    final homeCenter = tester
        .getRect(find.byKey(CustomerHomeScreen.homePillKey))
        .center;

    await tester.tap(find.byKey(CustomerHomeScreen.designersTabKey));
    await tester.pump();

    expect(find.byKey(CustomerHomeScreen.designersPillKey), findsOneWidget);
    final designersPill = tester.getRect(
      find.byKey(CustomerHomeScreen.designersPillKey),
    );
    final designersIcon = tester.getRect(
      find.byKey(CustomerHomeScreen.designersTabKey),
    );
    expect(designersPill.center.dx, closeTo(designersIcon.center.dx, 0.5));
    expect(designersPill.center.dx, greaterThan(homeCenter.dx));
  });

  testWidgets('phone viewport scroll reveals the closing CTA above fixed bar', (
    tester,
  ) async {
    await _pumpHome(tester);

    expect(
      find.byKey(CustomerHomeScreen.findDesignerKey).hitTestable(),
      findsNothing,
    );
    final barBefore = tester.getRect(
      find.byKey(CustomerHomeScreen.bottomNavKey),
    );

    await _scrollToBottom(tester);

    expect(find.byKey(CustomerHomeScreen.closingCtaKey), findsOneWidget);
    expect(
      find.byKey(CustomerHomeScreen.findDesignerKey).hitTestable(),
      findsOneWidget,
    );
    final barAfter = tester.getRect(
      find.byKey(CustomerHomeScreen.bottomNavKey),
    );
    expect(barAfter, barBefore);
    expect(barAfter.bottom, lessThanOrEqualTo(852));
    expect(
      tester.getRect(find.byKey(CustomerHomeScreen.findDesignerKey)).bottom,
      lessThan(barAfter.top),
    );
  });

  testWidgets('both calls to action bring designers heading below the header', (
    tester,
  ) async {
    await _pumpHome(tester);
    final headerBottom = tester
        .getRect(find.byKey(CustomerHomeScreen.headerKey))
        .bottom;

    await tester.tap(find.byKey(CustomerHomeScreen.startDesignKey));
    await tester.pumpAndSettle();

    final firstReveal = tester.getRect(
      find.byKey(CustomerHomeScreen.designersHeadingKey),
    );
    expect(firstReveal.top, greaterThanOrEqualTo(headerBottom));
    expect(firstReveal.top, lessThan(852 * 0.5));
    expect(
      find.byKey(CustomerHomeScreen.designersHeadingKey).hitTestable(),
      findsOneWidget,
    );

    await _scrollToBottom(tester);
    await tester.tap(find.byKey(CustomerHomeScreen.findDesignerKey));
    await tester.pumpAndSettle();

    final secondReveal = tester.getRect(
      find.byKey(CustomerHomeScreen.designersHeadingKey),
    );
    expect(secondReveal.top, greaterThanOrEqualTo(headerBottom));
    expect(secondReveal.top, lessThan(852 * 0.5));
  });

  testWidgets('swiping hero garments keeps the pagination dots in sync', (
    tester,
  ) async {
    await _pumpHome(tester);

    // Dots carry a 6 px horizontal margin, so the selected (18 px) and idle
    // (6 px) pills measure 24 px and 12 px respectively.
    expect(
      tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(1))).width,
      24,
    );
    expect(
      tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(0))).width,
      12,
    );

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

    await tester.drag(
      find.byKey(CustomerHomeScreen.heroPagesKey),
      const Offset(260, 0),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(CustomerHomeScreen.heroDotKey(1))).width,
      24,
    );
  });

  testWidgets('horizontal rails scroll independently from the page', (
    tester,
  ) async {
    await _pumpHome(tester);

    final startOffset = tester
        .state<ScrollableState>(_verticalScrollable)
        .position
        .pixels;
    await tester.drag(_verticalScrollable, const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(_verticalScrollable).position.pixels,
      greaterThan(startOffset),
    );

    Future<void> verifyRail(Key railKey) async {
      await tester.ensureVisible(find.byKey(railKey));
      await tester.pumpAndSettle();
      final pageOffset = tester
          .state<ScrollableState>(_verticalScrollable)
          .position
          .pixels;
      final railScrollable = find.descendant(
        of: find.byKey(railKey),
        matching: find.byType(Scrollable),
      );
      final railBefore = tester
          .state<ScrollableState>(railScrollable)
          .position
          .pixels;

      await tester.drag(find.byKey(railKey), const Offset(-180, 0));
      await tester.pumpAndSettle();

      final railAfter = tester
          .state<ScrollableState>(railScrollable)
          .position
          .pixels;
      expect(railAfter, greaterThan(railBefore));
      expect(
        tester.state<ScrollableState>(_verticalScrollable).position.pixels,
        pageOffset,
      );
    }

    await verifyRail(CustomerHomeScreen.designersRailKey);
    await verifyRail(CustomerHomeScreen.categoriesRailKey);
    await verifyRail(CustomerHomeScreen.editorialRailKey);
  });

  testWidgets('home rebuilds and scrolling never start new profile requests', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await _pumpHome(tester, requests: requests);

    expect(requests, hasLength(1));
    expect(requests.single.url.path, '/api/v1/auth/me');
    final home = tester.widget<CustomerHomeScreen>(
      find.byType(CustomerHomeScreen),
    );

    await _scrollToBottom(tester);
    await tester.pumpWidget(
      _app(
        sessionStore: home.authSessionStore,
        profileStore: home.currentUserStore,
      ),
    );
    await tester.pumpAndSettle();

    // The original request count is untouched by scrolling or rebuilds of the
    // home screen itself.
    expect(requests, hasLength(1));
  });

  testWidgets('menu shows account details and signs out through the callback', (
    tester,
  ) async {
    var signOutCount = 0;
    await _pumpHome(tester, onSignOut: () => signOutCount++);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.tap(find.byKey(CustomerHomeScreen.menuKey));
    await tester.pumpAndSettle();

    expect(find.byKey(CustomerHomeScreen.accountSheetKey), findsOneWidget);
    expect(find.text('Ada Profile'), findsOneWidget);
    expect(find.text('profile@example.com'), findsOneWidget);
    expect(find.text(l10n.customerHomeMenu), findsOneWidget);

    await tester.tap(find.byKey(CustomerHomeScreen.signOutKey));
    await tester.pumpAndSettle();

    expect(signOutCount, 1);
    expect(find.byKey(CustomerHomeScreen.accountSheetKey), findsNothing);
  });

  testWidgets('profile loading state is preserved inside the menu', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    await _pumpHome(tester, profileResponse: response);

    await tester.tap(find.byKey(CustomerHomeScreen.menuKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(CustomerHomeScreen.profileLoadingKey), findsOneWidget);

    response.complete(
      http.Response(
        jsonEncode(_profileJson(name: 'Loaded Profile')),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(CustomerHomeScreen.profileLoadingKey), findsNothing);
    expect(find.text('Loaded Profile'), findsOneWidget);
  });

  testWidgets('losing the session redirects through onSessionUnavailable', (
    tester,
  ) async {
    var unavailableCount = 0;
    final sessionStore = await _pumpHome(
      tester,
      onSessionUnavailable: () => unavailableCount++,
    );

    sessionStore.clear();
    await tester.pumpAndSettle();

    expect(unavailableCount, 1);
    expect(find.byKey(CustomerHomeScreen.bottomNavKey), findsNothing);
  });

  for (final width in [393.0, 360.0, 320.0]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'no overflow at ${width.toInt()} px in ${locale.languageCode}',
        (tester) async {
          await _pumpHome(tester, width: width, locale: locale);
          expect(tester.takeException(), isNull);

          for (var index = 0; index < 10; index++) {
            await tester.drag(_verticalScrollable, const Offset(0, -420));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }

          expect(
            Directionality.of(tester.element(find.byType(CustomerHomeScreen))),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(find.byKey(CustomerHomeScreen.bottomNavKey), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
