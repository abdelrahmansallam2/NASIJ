import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_bottom_nav.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app(
  Widget home, {
  Locale locale = const Locale('en'),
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
  home: home,
);

Future<void> _pumpProfile(
  WidgetTester tester, {
  String designerId = 'laila',
  Locale locale = const Locale('en'),
  double width = 393,
  double height = 852,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    _app(
      DesignerDetailScreen(designerId: designerId),
      locale: locale,
      reducedMotion: reducedMotion,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders the complete designer profile in section order', (
    tester,
  ) async {
    await _pumpProfile(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.coverKey), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.avatarKey), findsOneWidget);
    expect(find.text('Laila Ahmed'), findsOneWidget);
    expect(find.text(l10n.customerHomeOpenForRequests), findsOneWidget);
    expect(find.text(l10n.customerHomeStatYears), findsOneWidget);
    expect(find.text(l10n.customerHomeDesignsCount(36)), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.featuredKey), findsOneWidget);
    expect(find.text('Tailored Blazer'), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.previewKey), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.designLanguageKey), findsOneWidget);
    expect(find.text(l10n.customerHomeSignatureMinimal), findsOneWidget);

    final portfolioTop = tester
        .getTopLeft(find.byKey(DesignerDetailScreen.portfolioSectionKey))
        .dy;
    final reviewTop = tester
        .getTopLeft(find.byKey(DesignerDetailScreen.reviewKey))
        .dy;
    expect(portfolioTop, lessThan(reviewTop));

    expect(find.byKey(DesignerDetailScreen.readReviewsKey), findsOneWidget);
    expect(find.text(l10n.customerHomeClientLove), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.atelierKey), findsOneWidget);
    expect(find.text(l10n.customerHomeAtelierHeadline), findsOneWidget);
    expect(
      find.text(l10n.customerHomeAtelierSupport('Laila Ahmed')),
      findsOneWidget,
    );
    expect(find.byKey(DesignerDetailScreen.portfolioButtonKey), findsOneWidget);
  });

  testWidgets('keeps the shared bottom navigation and the fixed CTA', (
    tester,
  ) async {
    await _pumpProfile(tester);

    final nav = find.byKey(CustomerBottomNav.containerKey);
    final cta = find.byKey(DesignerDetailScreen.portfolioButtonKey);
    expect(nav, findsOneWidget);
    expect(find.byKey(CustomerBottomNav.designersPillKey), findsOneWidget);
    expect(find.byKey(CustomerBottomNav.homePillKey), findsNothing);

    final navRect = tester.getRect(nav);
    final ctaRect = tester.getRect(cta);
    expect(navRect.height, CustomerBottomNav.height);
    expect(ctaRect.bottom, lessThanOrEqualTo(navRect.top));

    await tester.tap(find.byKey(CustomerBottomNav.homeTabKey));
    await tester.pumpAndSettle();
    // The profile is the first route here, so Home keeps it in place.
    expect(find.byKey(DesignerDetailScreen.screenKey), findsOneWidget);
  });

  testWidgets('maps the selected designer id rather than Laila for everyone', (
    tester,
  ) async {
    await _pumpProfile(tester, designerId: 'omar');
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(find.text('Omar Salim'), findsOneWidget);
    expect(find.text('Laila Ahmed'), findsNothing);
    expect(find.text('Tailored Trousers'), findsOneWidget);
    expect(find.text(l10n.customerHomeDesignerReviewerSara), findsOneWidget);
    expect(
      find.textContaining(l10n.customerHomeDesignerReviewQuote('Omar Salim')),
      findsOneWidget,
    );
  });

  testWidgets('shows the at-capacity state for a closed designer', (
    tester,
  ) async {
    await _pumpProfile(tester, designerId: 'nour');
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(find.text('Nour Khaled'), findsOneWidget);
    expect(find.text(l10n.customerHomeAtCapacity), findsOneWidget);
    expect(find.text(l10n.customerHomeOpenForRequests), findsNothing);
  });

  testWidgets('the fixed CTA opens the existing quote flow', (tester) async {
    await _pumpProfile(tester);

    await tester.tap(find.byKey(DesignerDetailScreen.portfolioButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(PortfolioQuoteScreen.screenKey), findsOneWidget);
    expect(
      find.text(
        lookupAppLocalizations(
          const Locale('en'),
        ).customerHomePortfolioQuoteTitle,
      ),
      findsWidgets,
    );
  });

  testWidgets('content scrolls clear of the fixed CTA and navigation', (
    tester,
  ) async {
    await _pumpProfile(tester);

    final scrollView = find.byKey(DesignerDetailScreen.scrollViewKey);
    final controller = tester
        .widget<SingleChildScrollView>(scrollView)
        .controller!;
    expect(controller.offset, 0);

    await tester.drag(scrollView, const Offset(0, -2400));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    final ctaTop = tester
        .getRect(find.byKey(DesignerDetailScreen.portfolioButtonKey))
        .top;
    final atelierBottom = tester
        .getRect(find.byKey(DesignerDetailScreen.atelierKey))
        .bottom;
    expect(atelierBottom, lessThanOrEqualTo(ctaTop));
    expect(find.byKey(CustomerBottomNav.containerKey).hitTestable(), findsOne);
  });

  testWidgets('mirrors into Arabic without overflow at narrow widths', (
    tester,
  ) async {
    await _pumpProfile(
      tester,
      locale: const Locale('ar'),
      width: 320,
      height: 852,
    );
    final l10n = lookupAppLocalizations(const Locale('ar'));

    expect(tester.takeException(), isNull);
    expect(find.text('ليلى أحمد'), findsOneWidget);
    expect(find.text(l10n.customerHomeStartADesign), findsWidgets);
    expect(
      Directionality.of(
        tester.element(find.byKey(DesignerDetailScreen.nameKey)),
      ),
      TextDirection.rtl,
    );
  });

  testWidgets('respects reduced motion and remains fully readable', (
    tester,
  ) async {
    await _pumpProfile(tester, reducedMotion: true);

    expect(tester.takeException(), isNull);
    expect(find.byKey(DesignerDetailScreen.nameKey), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.statsKey), findsOneWidget);
    expect(find.byKey(DesignerDetailScreen.portfolioButtonKey), findsOneWidget);
  });
}
