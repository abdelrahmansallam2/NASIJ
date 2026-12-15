import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/profile/current_user.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/design_request/controllers/design_journey_controller.dart';
import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

void main() => runApp(
  DemoApp(
    arabic: Uri.base.queryParameters['lang'] == 'ar',
    dark: Uri.base.queryParameters['theme'] == 'dark',
  ),
);

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, this.arabic = false, this.dark = false});
  final bool arabic, dark;
  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  final store = AuthSessionStore()
    ..establish(
      AuthSession(
        accessToken: '',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(days: 1)),
        userId: 'demo',
        name: 'Mariam',
        email: 'demo@example.invalid',
        role: 1,
      ),
    );
  final api = _LocalProfile();
  late final profile = CurrentUserStore(
    authSessionStore: store,
    apiClient: api,
  );
  late final controller = DesignJourneyController(authSessionStore: store);
  @override
  void dispose() {
    profile.dispose();
    api.close();
    controller.dispose();
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: widget.dark ? ThemeMode.dark : ThemeMode.light,
    locale: Locale(widget.arabic ? 'ar' : 'en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (_, child) => ColoredBox(
      color: const Color(0xff102e26),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: JourneyScope(controller: controller, child: child!),
        ),
      ),
    ),
    initialRoute: '/laila',
    routes: {'/laila': (_) => const DesignerDetailScreen(designerId: 'laila')},
    home: Builder(
      builder: (context) => CustomerHomeScreen(
        authSessionStore: store,
        currentUserStore: profile,
        onSessionUnavailable: () =>
            Navigator.popUntil(context, (r) => r.isFirst),
        onSignOut: () {
          controller.resetRequest();
          Navigator.pushNamed(context, '/laila');
        },
      ),
    ),
  );
}

/// Fixture used only by the presentation entry point.
class _LocalProfile extends CurrentUserApiClient {
  @override
  Future<CurrentUser> getCurrentUser(AuthSession session) async => CurrentUser(
    id: session.userId,
    name: session.name,
    email: session.email,
    accountStatus: 1,
    role: 1,
    createdAtUtc: DateTime.utc(2026),
    lastLoginAtUtc: null,
    customerType: 0,
    phoneNumber: null,
    preferences: null,
    specialization: null,
    bio: null,
    experienceYears: null,
    factoryName: null,
    country: null,
    city: null,
    address: null,
    productionCapacityPerMonth: null,
  );
}
