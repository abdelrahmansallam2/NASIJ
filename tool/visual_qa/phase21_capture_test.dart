// Local visual QA tool for Phase 2.1. Not part of the regression suite: run it
// explicitly with `flutter test tool/visual_qa/phase21_capture_test.dart`.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
const _outDir = 'references/comparisons/customer-design-journey/phase-02.1';
const _materialIcons =
    'D:/flutter/flutter_pro/flutter_windows_3.13.9-stable/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf';

final GlobalKey _boundaryKey = GlobalKey();

final _session = AuthSession(
  accessToken: 'qa-token',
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

Widget _frame(Widget child, {Locale locale = const Locale('en')}) =>
    RepaintBoundary(
      key: _boundaryKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light,
        builder: (context, appChild) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(top: 44),
            viewPadding: const EdgeInsets.only(top: 44),
          ),
          child: appChild!,
        ),
        home: child,
      ),
    );

Future<void> _capture(WidgetTester tester, String relativePath) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$_outDir/$relativePath');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

/// Lets asset images decode on the real event loop before the capture.
Future<void> _settleImages(WidgetTester tester) async {
  for (var pass = 0; pass < 3; pass++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  final scrollable = find
      .byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      )
      .first;
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(
    offset.clamp(
      state.position.minScrollExtent,
      state.position.maxScrollExtent,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _captureSet(WidgetTester tester, String folder) async {
  await _settleImages(tester);
  await _capture(tester, '$folder/after.png');
  await _capture(tester, '$folder/top.png');
  await _scrollTo(tester, 640);
  await _settleImages(tester);
  await _capture(tester, '$folder/middle.png');
  await _scrollTo(tester, 10000);
  await _settleImages(tester);
  await _capture(tester, '$folder/bottom.png');
}

void _setViewport(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _home() {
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
  addTearDown(sessionStore.dispose);
  addTearDown(profileStore.dispose);
  return CustomerHomeScreen(
    authSessionStore: sessionStore,
    currentUserStore: profileStore,
    onSignOut: () {},
    onSessionUnavailable: () {},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await inter.load();
    final serif = FontLoader('Cormorant Garamond')
      ..addFont(rootBundle.load('assets/fonts/CormorantGaramond-Variable.ttf'));
    await serif.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          File(_materialIcons).readAsBytesSync().buffer.asByteData(),
        ),
      );
    await icons.load();
  });

  testWidgets('capture customer home', (tester) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_frame(_home()));
    await tester.pumpAndSettle();
    await _captureSet(tester, 'home');
  });

  testWidgets('capture laila profile', (tester) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(
      _frame(const DesignerDetailScreen(designerId: 'laila')),
    );
    await tester.pumpAndSettle();
    await _captureSet(tester, 'laila_profile');
  });

  for (final width in <double>[320, 360, 375, 412, 430]) {
    testWidgets('capture home and profile at ${width.toInt()} px', (
      tester,
    ) async {
      _setViewport(tester, width, 852);
      await tester.pumpWidget(_frame(_home()));
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await _capture(tester, 'viewports/home_${width.toInt()}.png');

      await tester.pumpWidget(
        _frame(const DesignerDetailScreen(designerId: 'laila')),
      );
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await _capture(tester, 'viewports/laila_${width.toInt()}.png');
    });
  }
}
