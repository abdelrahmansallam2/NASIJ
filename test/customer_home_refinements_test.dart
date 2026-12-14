import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _userId = '45bd63bb-9811-4f27-bd48-86749548ad99';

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

Finder get _verticalScrollable => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Future<void> _pumpHome(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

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

  await tester.pumpWidget(
    MaterialApp(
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
        onSignOut: () {},
        onSessionUnavailable: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('header offers notifications and settings placeholders', (
    tester,
  ) async {
    await _pumpHome(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(find.byKey(CustomerHomeScreen.notificationsKey), findsOneWidget);
    expect(find.byKey(CustomerHomeScreen.settingsKey), findsOneWidget);
    // The account entry point stays on the leading edge.
    expect(find.byKey(CustomerHomeScreen.menuKey), findsOneWidget);

    await tester.tap(find.byKey(CustomerHomeScreen.notificationsKey));
    await tester.pumpAndSettle();
    expect(find.text(l10n.customerHomeNotificationsComingSoon), findsOneWidget);

    await tester.tap(find.byKey(CustomerHomeScreen.settingsKey));
    await tester.pumpAndSettle();
    expect(find.text(l10n.customerHomeSettingsComingSoon), findsOneWidget);
  });

  testWidgets('designer card opens the profile and back keeps scroll', (
    tester,
  ) async {
    await _pumpHome(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));

    final viewProfile = find.text(l10n.customerHomeViewProfile).first;
    await Scrollable.ensureVisible(
      tester.element(viewProfile),
      alignment: 0.35,
    );
    await tester.pumpAndSettle();

    final offsetBefore = tester
        .state<ScrollableState>(_verticalScrollable)
        .position
        .pixels;
    expect(offsetBefore, greaterThan(0));

    await tester.tap(viewProfile);
    await tester.pumpAndSettle();
    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
    expect(find.text('Laila Ahmed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
    expect(
      tester.state<ScrollableState>(_verticalScrollable).position.pixels,
      offsetBefore,
    );
  });

  testWidgets('home chrome mirrors in Arabic without overflow', (tester) async {
    await _pumpHome(tester, locale: const Locale('ar'), reducedMotion: true);

    expect(tester.takeException(), isNull);
    final header = tester.getRect(find.byKey(CustomerHomeScreen.headerKey));
    final menu = tester.getRect(find.byKey(CustomerHomeScreen.menuKey));
    final settings = tester.getRect(find.byKey(CustomerHomeScreen.settingsKey));
    // The leading icon sits on the right edge in RTL and the trailing pair on
    // the left edge.
    expect(menu.center.dx, greaterThan(settings.center.dx));
    expect(menu.left, greaterThanOrEqualTo(header.left));
    expect(settings.right, lessThanOrEqualTo(header.right));
  });
}
