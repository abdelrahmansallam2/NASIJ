import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/dashboard/dashboard_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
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
}) => {
  'id': _userId,
  'name': name,
  'email': 'profile@example.com',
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

Widget _dashboard({
  required AuthSessionStore sessionStore,
  required CurrentUserStore profileStore,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  VoidCallback? onSignOut,
}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: theme ?? AppTheme.light,
  home: DashboardScreen(
    authSessionStore: sessionStore,
    currentUserStore: profileStore,
    onSignOut: onSignOut ?? () {},
    onSessionUnavailable: () {},
  ),
);

void main() {
  testWidgets('Dashboard renders Arabic copy with RTL direction', (
    tester,
  ) async {
    final sessionStore = AuthSessionStore();
    final httpClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'id': '45bd63bb-9811-4f27-bd48-86749548ad99',
          'name': 'Ada Lovelace',
          'email': 'ada@example.com',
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
        }),
        200,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final profileStore = CurrentUserStore(
      authSessionStore: sessionStore,
      apiClient: CurrentUserApiClient(httpClient: httpClient),
    );
    sessionStore.establish(
      AuthSession(
        accessToken: 'test-token',
        expiresAtUtc: DateTime.utc(2099),
        userId: '45bd63bb-9811-4f27-bd48-86749548ad99',
        name: 'Ada Lovelace',
        email: 'ada@example.com',
        role: 1,
      ),
    );
    addTearDown(profileStore.dispose);
    addTearDown(sessionStore.dispose);
    addTearDown(httpClient.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light,
        home: DashboardScreen(
          authSessionStore: sessionStore,
          currentUserStore: profileStore,
          onSignOut: () {},
          onSessionUnavailable: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مرحبًا، Ada Lovelace'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(DashboardScreen))),
      TextDirection.rtl,
    );
  });

  for (final (role, roleLabel) in [
    (0, 'Administrator'),
    (1, 'Customer'),
    (2, 'Designer'),
    (3, 'Factory / Tailor'),
  ]) {
    testWidgets('Dashboard displays role $role as $roleLabel from /me', (
      tester,
    ) async {
      final sessionStore = AuthSessionStore()..establish(_session(role: role));
      final httpClient = MockClient(
        (_) async => http.Response(
          jsonEncode(_profileJson(role: role)),
          200,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      final profileStore = CurrentUserStore(
        authSessionStore: sessionStore,
        apiClient: CurrentUserApiClient(httpClient: httpClient),
      );
      addTearDown(profileStore.dispose);
      addTearDown(sessionStore.dispose);
      addTearDown(httpClient.close);

      await tester.pumpWidget(
        _dashboard(sessionStore: sessionStore, profileStore: profileStore),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome, Ada Profile'), findsOneWidget);
      expect(find.text('profile@example.com'), findsOneWidget);
      expect(find.text(roleLabel), findsOneWidget);
    });
  }

  testWidgets('Dashboard shows loading until /me resolves', (tester) async {
    final sessionStore = AuthSessionStore()..establish(_session());
    final response = Completer<http.Response>();
    final httpClient = MockClient((_) => response.future);
    final profileStore = CurrentUserStore(
      authSessionStore: sessionStore,
      apiClient: CurrentUserApiClient(httpClient: httpClient),
    );
    addTearDown(profileStore.dispose);
    addTearDown(sessionStore.dispose);
    addTearDown(httpClient.close);

    await tester.pumpWidget(
      _dashboard(sessionStore: sessionStore, profileStore: profileStore),
    );
    await tester.pump();

    expect(find.byKey(DashboardScreen.profileLoadingKey), findsOneWidget);
    expect(find.text('Loading your profile…'), findsOneWidget);
    // Session data is shown while the profile is still pending.
    expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);

    response.complete(
      http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(DashboardScreen.profileLoadingKey), findsNothing);
    expect(find.text('Welcome, Ada Profile'), findsOneWidget);
  });

  testWidgets(
    'Dashboard temporary failure keeps session details and refreshes once',
    (tester) async {
      final sessionStore = AuthSessionStore()..establish(_session(role: 2));
      var requestCount = 0;
      final retryResponse = Completer<http.Response>();
      final httpClient = MockClient((_) {
        requestCount++;
        if (requestCount == 1) {
          return Future.value(http.Response('server error', 500));
        }
        return retryResponse.future;
      });
      final profileStore = CurrentUserStore(
        authSessionStore: sessionStore,
        apiClient: CurrentUserApiClient(httpClient: httpClient),
      );
      addTearDown(profileStore.dispose);
      addTearDown(sessionStore.dispose);
      addTearDown(httpClient.close);
      final l10n = lookupAppLocalizations(const Locale('en'));

      await tester.pumpWidget(
        _dashboard(sessionStore: sessionStore, profileStore: profileStore),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);

      final refresh = find.byKey(DashboardScreen.profileRetryKey);
      expect(refresh, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(DashboardScreen.accountCardKey),
          matching: refresh,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.dashboardRefreshProfile), findsOneWidget);

      // A second tap before the rebuild must not start another request.
      await tester.tap(refresh);
      await tester.tap(refresh);
      await tester.pump();

      expect(requestCount, 2);
      expect(find.byKey(DashboardScreen.profileLoadingKey), findsOneWidget);
      expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);

      retryResponse.complete(
        http.Response(
          jsonEncode(_profileJson(role: 2)),
          200,
          headers: const {'content-type': 'application/json'},
        ),
      );
      await tester.pumpAndSettle();

      expect(requestCount, 2);
      expect(refresh, findsNothing);
      expect(find.text('Welcome, Ada Profile'), findsOneWidget);
      expect(find.text('profile@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard loads a complete 200 profile with explicit null optional fields',
    (tester) async {
      final sessionStore = AuthSessionStore()..establish(_session(role: 1));
      final httpClient = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'id': _userId,
            'name': 'Ada Profile',
            'email': 'profile@example.com',
            'accountStatus': 0,
            'role': 2,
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
          }),
          200,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      final profileStore = CurrentUserStore(
        authSessionStore: sessionStore,
        apiClient: CurrentUserApiClient(httpClient: httpClient),
      );
      addTearDown(profileStore.dispose);
      addTearDown(sessionStore.dispose);
      addTearDown(httpClient.close);

      await tester.pumpWidget(
        _dashboard(sessionStore: sessionStore, profileStore: profileStore),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(DashboardScreen.profileRetryKey), findsNothing);
      expect(profileStore.status, CurrentUserLoadStatus.loaded);
      expect(find.text('Welcome, Ada Profile'), findsOneWidget);
      expect(find.text('profile@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);
    },
  );

  testWidgets('Dashboard sign out uses the provided callback', (tester) async {
    final sessionStore = AuthSessionStore()..establish(_session());
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    final profileStore = CurrentUserStore(
      authSessionStore: sessionStore,
      apiClient: CurrentUserApiClient(httpClient: httpClient),
    );
    addTearDown(profileStore.dispose);
    addTearDown(sessionStore.dispose);
    addTearDown(httpClient.close);
    var signedOut = 0;

    await tester.pumpWidget(
      _dashboard(
        sessionStore: sessionStore,
        profileStore: profileStore,
        onSignOut: () => signedOut++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(DashboardScreen.signOutKey));
    await tester.pump();

    expect(signedOut, 1);
  });

  testWidgets('Dashboard keeps the NASIJ light palette in a dark app theme', (
    tester,
  ) async {
    final sessionStore = AuthSessionStore()..establish(_session());
    final httpClient = MockClient(
      (_) async => http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    final profileStore = CurrentUserStore(
      authSessionStore: sessionStore,
      apiClient: CurrentUserApiClient(httpClient: httpClient),
    );
    addTearDown(profileStore.dispose);
    addTearDown(sessionStore.dispose);
    addTearDown(httpClient.close);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      _dashboard(
        sessionStore: sessionStore,
        profileStore: profileStore,
        theme: AppTheme.dark,
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, DashboardScreen.backgroundColor);

    final greeting = tester.widget<Text>(
      find.byKey(DashboardScreen.greetingKey),
    );
    expect(greeting.style?.color, DashboardScreen.titleColor);

    final logo = tester.widget<NasijHeaderLogo>(find.byType(NasijHeaderLogo));
    expect(logo.darkColor, DashboardScreen.logoDarkColor);
    expect(logo.greenColor, DashboardScreen.greenColor);

    final card = tester.widget<Card>(
      find.byKey(DashboardScreen.accountCardKey),
    );
    expect(card.color, DashboardScreen.cardColor.withValues(alpha: 0.88));
    final cardBorder = card.shape! as RoundedRectangleBorder;
    expect(
      cardBorder.side.color,
      DashboardScreen.cardBorderColor.withValues(alpha: 0.45),
    );

    final accountTitle = tester.widget<Text>(find.text(l10n.dashboardAccount));
    expect(accountTitle.style?.color, DashboardScreen.titleColor);
    final emailLabel = tester.widget<Text>(find.text(l10n.emailAddress));
    expect(emailLabel.style?.color, DashboardScreen.secondaryTextColor);
    final emailValue = tester.widget<Text>(
      find.byKey(DashboardScreen.emailKey),
    );
    expect(emailValue.style?.color, DashboardScreen.titleColor);

    final signOut = tester.widget<FilledButton>(
      find.byKey(DashboardScreen.signOutKey),
    );
    expect(
      signOut.style?.backgroundColor?.resolve(const <WidgetState>{}),
      DashboardScreen.greenColor,
    );
    expect(
      signOut.style?.foregroundColor?.resolve(const <WidgetState>{}),
      DashboardScreen.buttonForegroundColor,
    );
  });

  testWidgets('Dashboard loading and refresh stay readable in a dark theme', (
    tester,
  ) async {
    final sessionStore = AuthSessionStore()..establish(_session());
    final response = Completer<http.Response>();
    final httpClient = MockClient((_) => response.future);
    final profileStore = CurrentUserStore(
      authSessionStore: sessionStore,
      apiClient: CurrentUserApiClient(httpClient: httpClient),
    );
    addTearDown(profileStore.dispose);
    addTearDown(sessionStore.dispose);
    addTearDown(httpClient.close);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      _dashboard(
        sessionStore: sessionStore,
        profileStore: profileStore,
        theme: AppTheme.dark,
      ),
    );
    await tester.pump();

    final loading = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(loading.valueColor!.value, DashboardScreen.greenColor);
    final loadingText = tester.widget<Text>(
      find.text(l10n.dashboardProfileLoading),
    );
    expect(loadingText.style?.color, DashboardScreen.secondaryTextColor);

    response.complete(http.Response('server error', 500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    final refresh = find.byKey(DashboardScreen.profileRetryKey);
    expect(refresh, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(DashboardScreen.accountCardKey),
        matching: refresh,
      ),
      findsOneWidget,
    );
    final refreshButton = tester.widget<TextButton>(refresh);
    expect(
      refreshButton.style?.foregroundColor?.resolve(const <WidgetState>{}),
      DashboardScreen.greenColor,
    );
  });
}
