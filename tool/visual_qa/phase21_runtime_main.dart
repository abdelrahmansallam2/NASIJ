// Phase 2.1 Windows runtime verification entry point. Not shipped and not part
// of the regression suite. Run it on the real Windows engine with:
//
//   flutter run -d windows -t tool/visual_qa/phase21_runtime_main.dart
//
// It mounts the real Customer Home and Laila profile widgets, renders them in a
// 393 x 852 logical frame on the Windows engine, captures PNGs and exits.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _outDir = 'references/comparisons/customer-design-journey/phase-02.1';
const _userId = '45bd63bb-9811-4f27-bd48-86749548ad99';

final GlobalKey _frameKey = GlobalKey();
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey _boundaryKey = GlobalKey();

final _session = AuthSession(
  accessToken: 'runtime-token',
  expiresAtUtc: DateTime.utc(2099),
  userId: _userId,
  name: 'Ada Profile',
  email: 'profile@example.com',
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

Future<void> _capture(String name) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final size = '${image.width}x${image.height}';
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('$_outDir/$name');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
  stdout.writeln('RUNTIME_CAPTURE $name $size');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionStore = AuthSessionStore()..establish(_session);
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

  runApp(
    MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => ColoredBox(
        color: const Color(0xFF1F1F1C),
        child: Center(
          // Lay the app out at the reference size and scale it to fit the OS
          // window, so the capture is always the full 393 x 852 frame.
          child: FittedBox(
            child: SizedBox(
              width: 393,
              height: 852,
              child: RepaintBoundary(key: _boundaryKey, child: child),
            ),
          ),
        ),
      ),
      home: RepaintBoundary(
        key: _frameKey,
        child: CustomerHomeScreen(
          authSessionStore: sessionStore,
          currentUserStore: profileStore,
          onSignOut: () {},
          onSessionUnavailable: () {},
        ),
      ),
    ),
  );

  // Let the engine decode every bundled image and the fonts.
  await Future<void>.delayed(const Duration(milliseconds: 2200));
  await _capture('runtime/windows_home.png');

  _navigatorKey.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => const DesignerDetailScreen(designerId: 'laila'),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 1800));
  await _capture('runtime/windows_laila.png');

  stdout.writeln('RUNTIME_CAPTURE_OK');
  await Future<void>.delayed(const Duration(milliseconds: 300));
  exit(0);
}
