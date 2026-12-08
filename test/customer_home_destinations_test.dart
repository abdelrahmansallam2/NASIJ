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
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/all_designers_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/explore_styles_screen.dart';
import 'package:nasij/features/customer_home/screens/inspiration_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/inspiration_gallery_screen.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/screens/style_category_screen.dart';
import 'package:nasij/features/customer_home/widgets/designer_grid_card.dart';
import 'package:nasij/features/customer_home/widgets/inspiration_grid_card.dart';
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

Widget _app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: AppTheme.light,
  home: home,
);

Future<void> _applyViewport(
  WidgetTester tester, {
  required double width,
  required double height,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  double width = 393,
  double height = 852,
}) async {
  await _applyViewport(tester, width: width, height: height);
  await tester.pumpWidget(_app(home, locale: locale));
  await tester.pumpAndSettle();
}

Future<void> _pumpHome(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double width = 393,
  double height = 852,
}) async {
  await _applyViewport(tester, width: width, height: height);

  final sessionStore = AuthSessionStore()..establish(_session());
  final client = MockClient(
    (request) => Future.value(
      http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: const {'content-type': 'application/json'},
      ),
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
    _app(
      CustomerHomeScreen(
        authSessionStore: sessionStore,
        currentUserStore: profileStore,
        onSignOut: () {},
        onSessionUnavailable: () {},
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapAfterScroll(WidgetTester tester, Finder finder) async {
  final vertical = find
      .byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      )
      .first;
  await tester.scrollUntilVisible(finder, 240, scrollable: vertical);
  await tester.pumpAndSettle();

  // The home header floats above the scroll view, so a widget aligned to the
  // very top after scrolling can still be obscured. Nudge it down first.
  final rect = tester.getRect(finder);
  if (rect.top < 100) {
    await tester.drag(vertical, Offset(0, 120 - rect.top));
    await tester.pumpAndSettle();
  }

  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    customerSavedInspirationNotifier.value = <String>{};
  });

  testWidgets('designers View all opens the discover designers screen', (
    tester,
  ) async {
    await _pumpHome(tester);

    final viewAll = find.byKey(CustomerHomeScreen.designersViewAllKey);
    await Scrollable.ensureVisible(tester.element(viewAll), alignment: 0.3);
    await tester.pumpAndSettle();
    await tester.tap(viewAll);
    await tester.pumpAndSettle();

    expect(find.byKey(AllDesignersScreen.screenKey), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.customerHomeAllDesignersTitle), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
  });

  testWidgets('returning from a destination preserves home scroll position', (
    tester,
  ) async {
    await _pumpHome(tester);
    final vertical = find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first;
    await tester.drag(vertical, const Offset(0, -260));
    await tester.pumpAndSettle();
    final homePosition = tester.state<ScrollableState>(vertical).position;

    await _tapAfterScroll(
      tester,
      find.byKey(CustomerHomeScreen.designersViewAllKey),
    );
    final preservedOffset = homePosition.pixels;
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(homePosition.pixels, preservedOffset);
    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
  });

  testWidgets('styles View all opens the explore styles screen', (
    tester,
  ) async {
    await _pumpHome(tester);

    await _tapAfterScroll(
      tester,
      find.byKey(CustomerHomeScreen.categoriesViewAllKey),
    );

    expect(find.byKey(ExploreStylesScreen.screenKey), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.customerHomeExploreStylesTitle), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
  });

  testWidgets('editorial View all opens the inspiration gallery', (
    tester,
  ) async {
    await _pumpHome(tester);

    await _tapAfterScroll(
      tester,
      find.byKey(CustomerHomeScreen.editorialViewAllKey),
    );

    expect(find.byKey(InspirationGalleryScreen.screenKey), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.customerHomeInspirationTitle), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(CustomerHomeScreen.headerKey), findsOneWidget);
  });

  testWidgets('first editorial card uses the corrected full artwork', (
    tester,
  ) async {
    await _pumpHome(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.customerHomeEditorialOliveTitle), findsOneWidget);

    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    final assetNames = <String>{
      for (final image in images)
        if (image.image is AssetImage) (image.image as AssetImage).assetName,
    };
    expect(
      assetNames.contains('assets/images/customer/editorial_olive_fixed.png'),
      isTrue,
    );
    expect(
      assetNames.contains('assets/images/customer/editorial_olive.png'),
      isFalse,
    );

    final editorial = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/customer/editorial_olive_fixed.png',
    );
    expect(editorial, findsOneWidget);
    expect(tester.widget<Image>(editorial).fit, BoxFit.cover);
  });

  testWidgets('designer search filters cards by name and specialty', (
    tester,
  ) async {
    await _pumpScreen(tester, const AllDesignersScreen());

    expect(
      find.byKey(AllDesignersScreen.designerCardKey('laila')),
      findsOneWidget,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('omar')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(AllDesignersScreen.searchFieldKey),
      'Omar',
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(AllDesignersScreen.designerCardKey('omar')),
      findsOneWidget,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('laila')),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(AllDesignersScreen.searchFieldKey),
      'zzz',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AllDesignersScreen.emptyKey), findsOneWidget);
  });

  testWidgets('designer style chips filter the roster locally', (tester) async {
    await _pumpScreen(tester, const AllDesignersScreen());

    await tester.tap(
      find.byKey(AllDesignersScreen.filterKey(DesignerStyle.menswear)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(AllDesignersScreen.designerCardKey('omar')),
      findsOneWidget,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('laila')),
      findsNothing,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('nour')),
      findsNothing,
    );
  });

  testWidgets('designer profile and portfolio buttons open real screens', (
    tester,
  ) async {
    await _pumpScreen(tester, const AllDesignersScreen());
    final l10n = lookupAppLocalizations(const Locale('en'));

    await _tapAfterScroll(
      tester,
      find.byKey(DesignerGridCard.profileKey('laila')),
    );

    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
    expect(find.text(l10n.customerHomeDesignerLaila), findsOneWidget);

    await _tapAfterScroll(
      tester,
      find.byKey(DesignerDetailScreen.portfolioButtonKey),
    );
    expect(find.byKey(PortfolioQuoteScreen.screenKey), findsOneWidget);

    await _tapAfterScroll(
      tester,
      find.byKey(PortfolioQuoteScreen.requestQuoteKey),
    );
    expect(find.text(l10n.customerHomeQuoteRequestedTitle), findsOneWidget);

    await tester.tap(find.text(l10n.customerHomeDone));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
  });

  testWidgets('style categories open details and Explore Designers filters', (
    tester,
  ) async {
    await _pumpScreen(tester, const ExploreStylesScreen());

    await tester.tap(
      find.byKey(ExploreStylesScreen.categoryKey(StyleCategoryId.shirts)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(StyleCategoryScreen.screenKey), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.customerHomeCategoryShirts), findsOneWidget);
    expect(find.text(l10n.customerHomeGarmentExamples), findsOneWidget);

    await _tapAfterScroll(
      tester,
      find.byKey(StyleCategoryScreen.exploreDesignersKey),
    );

    expect(find.byKey(AllDesignersScreen.screenKey), findsOneWidget);
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('omar')),
      findsOneWidget,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('laila')),
      findsNothing,
    );
    expect(
      find.byKey(AllDesignersScreen.designerCardKey('nour')),
      findsNothing,
    );
  });

  testWidgets('inspiration filters, opens detail, saves and views designer', (
    tester,
  ) async {
    await _pumpScreen(tester, const InspirationGalleryScreen());
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(
      find.byKey(InspirationGalleryScreen.cardKey('olive')),
      findsOneWidget,
    );
    expect(
      find.byKey(InspirationGalleryScreen.cardKey('evening')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(InspirationGalleryScreen.filterKey(InspirationStyle.menswear)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(InspirationGalleryScreen.cardKey('olive')), findsNothing);
    expect(
      find.byKey(InspirationGalleryScreen.cardKey('tailoring')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(InspirationGalleryScreen.filterKey(null)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(InspirationGalleryScreen.cardKey('olive')));
    await tester.pumpAndSettle();

    expect(find.byKey(InspirationDetailScreen.screenKey), findsOneWidget);
    expect(find.text(l10n.customerHomeEditorialOliveTitle), findsWidgets);

    await _tapAfterScroll(tester, find.byKey(InspirationDetailScreen.saveKey));
    expect(isInspirationSaved('olive'), isTrue);
    expect(find.text(l10n.customerHomeInspirationSaved), findsWidgets);

    await _tapAfterScroll(
      tester,
      find.byKey(InspirationDetailScreen.viewDesignerKey),
    );
    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
    expect(find.text(l10n.customerHomeDesignerLaila), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(InspirationDetailScreen.screenKey), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(InspirationGalleryScreen.screenKey), findsOneWidget);
  });

  testWidgets('gallery save button toggles the local favourite', (
    tester,
  ) async {
    await _pumpScreen(tester, const InspirationGalleryScreen());

    final saveButton = find.byKey(InspirationGridCard.saveKey('olive'));
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(isInspirationSaved('olive'), isTrue);

    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(isInspirationSaved('olive'), isFalse);
  });

  final destinations = <String, Widget Function()>{
    'all-designers': () => const AllDesignersScreen(),
    'explore-styles': () => const ExploreStylesScreen(),
    'style-category': () =>
        const StyleCategoryScreen(categoryId: StyleCategoryId.abayas),
    'inspiration-gallery': () => const InspirationGalleryScreen(),
    'inspiration-detail': () => const InspirationDetailScreen(itemId: 'olive'),
    'designer-detail': () => const DesignerDetailScreen(designerId: 'omar'),
    'portfolio-quote': () => const PortfolioQuoteScreen(designerId: 'nour'),
  };

  for (final width in <double>[393, 360, 320]) {
    for (final locale in <Locale>[const Locale('en'), const Locale('ar')]) {
      for (final entry in destinations.entries) {
        testWidgets(
          '${entry.key} fits at ${width.toInt()} ${locale.languageCode}',
          (tester) async {
            await _pumpScreen(
              tester,
              entry.value(),
              width: width,
              locale: locale,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
