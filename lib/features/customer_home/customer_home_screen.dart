import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/customer_home/screens/all_designers_screen.dart';
import 'package:nasij/features/customer_home/screens/explore_styles_screen.dart';
import 'package:nasij/features/customer_home/screens/inspiration_gallery_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/inspiration_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/screens/style_category_screen.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

/// Static, local-only customer home experience.
///
/// The screen is intentionally data-driven from bundled assets only: it never
/// starts a network request on its own. Session and profile data are observed
/// from the stores that the authenticated flow already owns.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.authSessionStore,
    required this.currentUserStore,
    required this.onSignOut,
    required this.onSessionUnavailable,
  });

  final AuthSessionStore authSessionStore;
  final CurrentUserStore currentUserStore;
  final VoidCallback onSignOut;
  final VoidCallback onSessionUnavailable;

  static const Key scrollViewKey = Key('customer-home-scroll-view');
  static const Key headerKey = Key('customer-home-header');
  static const Key menuKey = Key('customer-home-menu');
  static const Key accountSheetKey = Key('customer-home-account-sheet');
  static const Key profileLoadingKey = Key('customer-home-profile-loading');
  static const Key profileRetryKey = Key('customer-home-profile-retry');
  static const Key signOutKey = Key('customer-home-sign-out');
  static const Key heroPagesKey = Key('customer-home-hero-pages');
  static const Key heroDotsKey = Key('customer-home-hero-dots');
  static const Key startDesignKey = Key('customer-home-start-design');
  static const Key designersHeadingKey = Key('customer-home-designers-heading');
  static const Key designersRailKey = Key('customer-home-designers-rail');
  static const Key designersViewAllKey = Key(
    'customer-home-designers-view-all',
  );
  static const Key categoriesRailKey = Key('customer-home-categories-rail');
  static const Key categoriesViewAllKey = Key(
    'customer-home-categories-view-all',
  );
  static const Key editorialRailKey = Key('customer-home-editorial-rail');
  static const Key editorialViewAllKey = Key(
    'customer-home-editorial-view-all',
  );
  static const Key findDesignerKey = Key('customer-home-find-designer');
  static const Key closingCtaKey = Key('customer-home-closing-cta');
  static const Key bottomNavKey = Key('customer-home-bottom-nav');
  static const Key homeTabKey = Key('customer-home-tab-home');
  static const Key designersTabKey = Key('customer-home-tab-designers');
  static const Key createTabKey = Key('customer-home-tab-create');
  static const Key projectsTabKey = Key('customer-home-tab-projects');
  static const Key inboxTabKey = Key('customer-home-tab-inbox');
  static const Key homePillKey = Key('customer-home-nav-home-pill');
  static const Key designersPillKey = Key('customer-home-nav-designers-pill');
  static const Key projectsPillKey = Key('customer-home-nav-projects-pill');
  static const Key inboxPillKey = Key('customer-home-nav-inbox-pill');
  static const Key createCircleKey = Key('customer-home-nav-create-circle');

  /// Kept for callers written against the previous "Profile" tab.
  static const Key profileTabKey = designersTabKey;

  static const int homeTabIndex = 0;
  static const int designersTabIndex = 1;
  static const int createTabIndex = 2;
  static const int projectsTabIndex = 3;
  static const int inboxTabIndex = 4;

  // Figma navigation component metrics (393 px reference width).
  static const double bottomNavHeight = 49;
  static const double bottomNavItemHeight = 46.226;
  static const double bottomNavItemGap = 2.75;
  static const double bottomNavHorizontalMargin = 10;
  static const double bottomNavInnerPadding = 6;
  static const double navIconSize = 22;
  static const double navCreateIconSize = 24;
  static const double homePillWidth = 56;
  static const double homePillHeight = 31.434;
  static const double createCircleSize = 32;

  static Key heroDotKey(int index) => ValueKey('customer-home-hero-dot-$index');

  // The authenticated area keeps the NASIJ light palette even when the
  // surrounding app is in dark mode.
  static const Color backgroundColor = Color(0xFFF7F5F0);
  static const Color greenColor = Color(0xFF164B3F);
  static const Color inkColor = Color(0xFF1F1F1C);
  static const Color secondaryTextColor = Color(0xFF6B6B62);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color lineColor = Color(0xFFE4DFD5);
  static const Color softColor = Color(0xFFEDE8DE);
  static const Color starColor = Color(0xFFB98A3C);

  static const double _headerHeight = 56;
  // Height of the floating bar plus its 10 px bottom gap, with a little air so
  // the last section can scroll clear of the bar instead of underneath it.
  static const double _bottomBarClearance =
      bottomNavHeight + bottomNavHorizontalMargin + 16;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final PageController _heroController = PageController(
    viewportFraction: 0.6,
    initialPage: 1,
  );
  final GlobalKey _designersHeadingAnchor = GlobalKey();
  late final AnimationController _heroEntrance;

  int _heroPage = 1;
  int _selectedNavIndex = CustomerHomeScreen.homeTabIndex;
  bool _redirecting = false;

  @override
  void initState() {
    super.initState();
    _heroEntrance = AnimationController(
      vsync: this,
      duration: NasijMotion.heroEntrance,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (NasijMotion.reduced(context)) {
        _heroEntrance.value = 1;
      } else {
        _heroEntrance.forward();
      }
    });
  }

  static const List<String> _heroGarments = <String>[
    'assets/images/customer/hero_trousers.png',
    'assets/images/customer/category_jackets.png',
    'assets/images/customer/hero_linen.png',
  ];

  @override
  void dispose() {
    _heroEntrance.dispose();
    _scrollController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  void _redirectIfSignedOut() {
    if (_redirecting || !mounted) return;
    _redirecting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSessionUnavailable();
    });
  }

  void _scrollToDesigners() {
    final context = _designersHeadingAnchor.currentContext;
    if (context == null || !_scrollController.hasClients) return;
    final renderObject = context.findRenderObject();
    if (renderObject == null) return;
    final viewport = RenderAbstractViewport.of(renderObject);
    final revealOffset = viewport.getOffsetToReveal(renderObject, 0).offset;
    final position = _scrollController.position;
    final target = (revealOffset - CustomerHomeScreen._headerHeight - 20).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: NasijMotion.scrollToSection,
      curve: NasijMotion.standard,
    );
  }

  void _scrollHomeToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: NasijMotion.scrollToTop,
      curve: NasijMotion.standard,
    );
  }

  Widget _reveal(Widget child, {int stagger = 0}) => NasijScrollReveal(
    scrollController: _scrollController,
    delay: Duration(
      milliseconds: NasijMotion.staggerInterval.inMilliseconds * stagger,
    ),
    duration: stagger == 0
        ? NasijMotion.sectionReveal
        : NasijMotion.cardEntrance,
    child: child,
  );

  Widget _heroEntrancePart(
    Widget child, {
    required double start,
    required double end,
  }) {
    final animation = CurvedAnimation(
      parent: _heroEntrance,
      curve: Interval(start, end, curve: NasijMotion.enter),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: NasijMotion.reduced(context)
              ? Offset.zero
              : const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  void _onHomeTab() {
    setState(() => _selectedNavIndex = CustomerHomeScreen.homeTabIndex);
    _scrollHomeToTop();
  }

  void _onDesignersTab() {
    setState(() => _selectedNavIndex = CustomerHomeScreen.designersTabIndex);
    _scrollToDesigners();
  }

  Future<void> _openAccountSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.28),
      sheetAnimationStyle: AnimationStyle(
        duration: NasijMotion.reduced(context)
            ? Duration.zero
            : NasijMotion.sheetEntrance,
        reverseDuration: NasijMotion.reduced(context)
            ? Duration.zero
            : NasijMotion.sheetExit,
      ),
      builder: (sheetContext) => _AccountSheet(
        authSessionStore: widget.authSessionStore,
        currentUserStore: widget.currentUserStore,
        onSignOut: () {
          Navigator.of(sheetContext).pop();
          widget.onSignOut();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: CustomerHomeScreen.backgroundColor,
        body: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              widget.authSessionStore,
              widget.currentUserStore,
            ]),
            builder: (context, _) {
              final session = widget.authSessionStore.currentSession;
              if (session == null) {
                _redirectIfSignedOut();
                return const SizedBox.expand();
              }
              _redirecting = false;
              final l10n = AppLocalizations.of(context)!;
              final bottomInset = MediaQuery.paddingOf(context).bottom;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: SingleChildScrollView(
                          key: CustomerHomeScreen.scrollViewKey,
                          controller: _scrollController,
                          padding: EdgeInsets.only(
                            bottom:
                                CustomerHomeScreen._bottomBarClearance +
                                bottomInset,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(
                                height: CustomerHomeScreen._headerHeight,
                              ),
                              _buildHero(context, l10n),
                              const SizedBox(height: 30),
                              _reveal(_buildContinueProject(context, l10n)),
                              const SizedBox(height: 34),
                              _reveal(_buildDesigners(context, l10n)),
                              const SizedBox(height: 34),
                              _reveal(_buildCategories(context, l10n)),
                              const SizedBox(height: 34),
                              _reveal(_buildEditorial(context, l10n)),
                              const SizedBox(height: 34),
                              _reveal(_buildSteps(context, l10n)),
                              const SizedBox(height: 34),
                              _reveal(_buildClosingCta(context, l10n)),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: _buildHeader(context, l10n, session),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.only(bottom: 10),
                          child: _buildBottomBar(context, l10n),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    AuthSession session,
  ) {
    final profile = widget.currentUserStore.currentUser;
    final name = profile?.name ?? session.name;
    final trimmedName = name.trim();
    final initial = trimmedName.isEmpty ? null : trimmedName.substring(0, 1);

    return Container(
      key: CustomerHomeScreen.headerKey,
      height: CustomerHomeScreen._headerHeight,
      color: CustomerHomeScreen.backgroundColor,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                key: CustomerHomeScreen.menuKey,
                onPressed: _openAccountSheet,
                tooltip: l10n.customerHomeOpenMenu,
                icon: const Icon(Icons.menu_rounded, size: 22),
                style: IconButton.styleFrom(
                  foregroundColor: CustomerHomeScreen.inkColor,
                  backgroundColor: Colors.white.withValues(alpha: 0.72),
                  fixedSize: const Size(40, 40),
                ),
              ),
            ),
          ),
          Center(
            child: ExcludeSemantics(
              child: NasijHeaderLogo(
                width: 84,
                darkColor: CustomerHomeScreen.inkColor,
                greenColor: CustomerHomeScreen.greenColor,
              ),
            ),
          ),
          PositionedDirectional(
            end: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: Semantics(
                button: true,
                label: l10n.customerHomeOpenAccount,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.72),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _openAccountSheet,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Center(
                        child: initial == null
                            ? const Icon(
                                Icons.person_outline_rounded,
                                size: 20,
                                color: CustomerHomeScreen.inkColor,
                              )
                            : Text(
                                initial.toUpperCase(),
                                style: NasijTextStyles.inter(
                                  fontSize: 14,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  color: CustomerHomeScreen.greenColor,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            children: [
              _heroEntrancePart(
                Text(
                  l10n.customerHomeEyebrow,
                  textAlign: TextAlign.center,
                  style: NasijTextStyles.inter(
                    fontSize: 10.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: CustomerHomeScreen.greenColor,
                  ).copyWith(letterSpacing: 1.9),
                ),
                start: 0,
                end: 0.3,
              ),
              const SizedBox(height: 10),
              _heroEntrancePart(
                Text(
                  l10n.customerHomeHeroTitle,
                  textAlign: TextAlign.center,
                  style: NasijTextStyles.inter(
                    fontSize: width < 360 ? 29 : 34,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: CustomerHomeScreen.inkColor,
                  ),
                ),
                start: 0.12,
                end: 0.55,
              ),
              const SizedBox(height: 10),
              _heroEntrancePart(
                Text(
                  l10n.customerHomeHeroSupport,
                  textAlign: TextAlign.center,
                  style: NasijTextStyles.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: CustomerHomeScreen.secondaryTextColor,
                  ),
                ),
                start: 0.28,
                end: 0.68,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 272,
          child: Stack(
            children: [
              _heroEntrancePart(
                PageView.builder(
                  key: CustomerHomeScreen.heroPagesKey,
                  controller: _heroController,
                  itemCount: _heroGarments.length,
                  onPageChanged: (index) => setState(() => _heroPage = index),
                  itemBuilder: (context, index) {
                    return AnimatedBuilder(
                      animation: _heroController,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: NasijImage(
                          asset: _heroGarments[index],
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      builder: (context, child) {
                        final page = _heroController.hasClients
                            ? (_heroController.page ?? _heroPage.toDouble())
                            : _heroPage.toDouble();
                        final proximity =
                            (1 - (page - index).abs().clamp(0.0, 1.0));
                        return Opacity(
                          opacity: 0.72 + proximity * 0.28,
                          child: Transform.scale(
                            scale: 0.94 + proximity * 0.06,
                            child: child,
                          ),
                        );
                      },
                    );
                  },
                ),
                start: 0.18,
                end: 0.68,
              ),
              PositionedDirectional(
                top: 10,
                end: gutter,
                child: Semantics(
                  label: l10n.customerHomeHero360,
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CustomerHomeScreen.backgroundColor.withValues(
                        alpha: 0.82,
                      ),
                      border: Border.all(color: CustomerHomeScreen.lineColor),
                    ),
                    child: _heroEntrancePart(
                      Text(
                        l10n.customerHomeHero360,
                        style: NasijTextStyles.inter(
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          color: CustomerHomeScreen.greenColor,
                        ),
                      ),
                      start: 0.48,
                      end: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _heroEntrancePart(_buildHeroDots(l10n), start: 0.72, end: 1),
        const SizedBox(height: 18),
        _heroEntrancePart(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: _PrimaryButton(
              key: CustomerHomeScreen.startDesignKey,
              label: l10n.customerHomeStartDesign,
              onPressed: _scrollToDesigners,
              trailingIcon: Icons.arrow_forward_rounded,
            ),
          ),
          start: 0.78,
          end: 1,
        ),
      ],
    );
  }

  Widget _buildHeroDots(AppLocalizations l10n) {
    return Semantics(
      label: '${_heroPage + 1} / ${_heroGarments.length}',
      child: Row(
        key: CustomerHomeScreen.heroDotsKey,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < _heroGarments.length; index++)
            AnimatedContainer(
              key: CustomerHomeScreen.heroDotKey(index),
              duration: NasijMotion.micro,
              curve: NasijMotion.enter,
              width: index == _heroPage ? 18 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: index == _heroPage
                    ? CustomerHomeScreen.greenColor
                    : CustomerHomeScreen.lineColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContinueProject(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CustomerHomeScreen.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CustomerHomeScreen.lineColor),
          boxShadow: [
            BoxShadow(
              color: CustomerHomeScreen.inkColor.withValues(alpha: 0.05),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 86,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: CustomerHomeScreen.softColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: NasijImage(
                asset: 'assets/images/customer/hero_linen.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.customerHomeContinueTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: CustomerHomeScreen.greenColor,
                    ).copyWith(letterSpacing: 0.3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.customerHomeContinueProjectName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: CustomerHomeScreen.inkColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.customerHomeContinueSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 12,
                      height: 1.3,
                      color: CustomerHomeScreen.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: CustomerHomeScreen.greenColor,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: CustomerHomeScreen.backgroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesigners(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);
    final cardWidth = (width * 0.72).clamp(252.0, 292.0);
    final designers = _designers(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          key: CustomerHomeScreen.designersHeadingKey,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: _SectionHeader(
            title: l10n.customerHomeDesignersHeading,
            titleKey: _designersHeadingAnchor,
            actionLabel: l10n.customerHomeViewAll,
            actionKey: CustomerHomeScreen.designersViewAllKey,
            onAction: () => Navigator.of(context).push<void>(
              NasijPageRoute(builder: (context) => const AllDesignersScreen()),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 302,
          child: ListView.separated(
            key: CustomerHomeScreen.designersRailKey,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: designers.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: _reveal(
                _DesignerCard(
                  designer: designers[index],
                  l10n: l10n,
                  onPortfolio: () => Navigator.of(context).push<void>(
                    NasijPageRoute(
                      builder: (_) =>
                          PortfolioQuoteScreen(designerId: designers[index].id),
                    ),
                  ),
                  onProfile: () => Navigator.of(context).push<void>(
                    NasijPageRoute(
                      builder: (_) =>
                          DesignerDetailScreen(designerId: designers[index].id),
                    ),
                  ),
                ),
                stagger: index,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);
    final categories = _categories(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: _SectionHeader(
            title: l10n.customerHomeCategoriesHeading,
            actionLabel: l10n.customerHomeViewAll,
            actionKey: CustomerHomeScreen.categoriesViewAllKey,
            onAction: () => Navigator.of(context).push<void>(
              NasijPageRoute(builder: (context) => const ExploreStylesScreen()),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 134,
          child: ListView.separated(
            key: CustomerHomeScreen.categoriesRailKey,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _reveal(
              _CategoryTile(
                category: categories[index],
                onTap: () => Navigator.of(context).push<void>(
                  NasijPageRoute(
                    builder: (_) =>
                        StyleCategoryScreen(categoryId: categories[index].id),
                  ),
                ),
              ),
              stagger: index,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditorial(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);
    final cardWidth = (width * 0.78).clamp(262.0, 330.0);
    final editorials = _editorials(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: _SectionHeader(
            title: l10n.customerHomeEditorialHeading,
            actionLabel: l10n.customerHomeViewAll,
            actionKey: CustomerHomeScreen.editorialViewAllKey,
            onAction: () => Navigator.of(context).push<void>(
              NasijPageRoute(
                builder: (context) => const InspirationGalleryScreen(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 238,
          child: ListView.separated(
            key: CustomerHomeScreen.editorialRailKey,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: editorials.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: _reveal(
                _EditorialCard(
                  editorial: editorials[index],
                  onTap: () => Navigator.of(context).push<void>(
                    NasijPageRoute(
                      builder: (_) =>
                          InspirationDetailScreen(itemId: editorials[index].id),
                    ),
                  ),
                ),
                stagger: index,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSteps(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);
    final steps = _steps(l10n);
    const spacing = 12.0;
    final available = (width - gutter * 2).clamp(0.0, double.infinity);
    final columns = available >= 340 ? 4 : (available >= 250 ? 2 : 1);
    final itemWidth = (available - spacing * (columns - 1)) / columns;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.customerHomeStepsHeading, style: _sectionTitleStyle),
          const SizedBox(height: 16),
          Wrap(
            spacing: spacing,
            runSpacing: 18,
            children: [
              for (final step in steps)
                SizedBox(
                  width: itemWidth,
                  child: _reveal(
                    _StepTile(step: step),
                    stagger: steps.indexOf(step),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClosingCta(BuildContext context, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = _gutter(width);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Container(
        key: CustomerHomeScreen.closingCtaKey,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D5A4A), CustomerHomeScreen.greenColor],
          ),
        ),
        child: Column(
          children: [
            Text(
              l10n.customerHomeClosingTitle,
              textAlign: TextAlign.center,
              style: NasijTextStyles.inter(
                fontSize: 24,
                height: 1.16,
                fontWeight: FontWeight.w600,
                color: CustomerHomeScreen.backgroundColor,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: NasijPressScale(
                scale: 0.985,
                child: FilledButton(
                  key: CustomerHomeScreen.findDesignerKey,
                  onPressed: _scrollToDesigners,
                  style: FilledButton.styleFrom(
                    backgroundColor: CustomerHomeScreen.backgroundColor,
                    foregroundColor: CustomerHomeScreen.greenColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.customerHomeFindDesigner,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NasijTextStyles.inter(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: CustomerHomeScreen.greenColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CustomerHomeScreen.bottomNavHorizontalMargin,
      ),
      child: _CustomerBottomNav(
        selectedIndex: _selectedNavIndex,
        homeLabel: l10n.customerHomeNavHome,
        designersLabel: l10n.customerHomeNavDesigners,
        createLabel: l10n.customerHomeNavCreate,
        projectsLabel: l10n.customerHomeNavProjects,
        inboxLabel: l10n.customerHomeNavInbox,
        onHome: _onHomeTab,
        onDesigners: _onDesignersTab,
        // Integration points for destinations that do not exist yet.
        onCreate: null,
        onProjects: null,
        onInbox: null,
      ),
    );
  }

  List<_DesignerData> _designers(AppLocalizations l10n) => [
    _DesignerData(
      id: 'laila',
      name: l10n.customerHomeDesignerLaila,
      specialty: l10n.customerHomeDesignerLailaSpecialty,
      image: 'assets/images/customer/laila_portrait.png',
      rating: '4.9',
      reviews: 218,
    ),
    _DesignerData(
      id: 'omar',
      name: l10n.customerHomeDesignerOmar,
      specialty: l10n.customerHomeDesignerOmarSpecialty,
      image: 'assets/images/customer/omar_portrait.png',
      rating: '4.8',
      reviews: 164,
    ),
    _DesignerData(
      id: 'nour',
      name: l10n.customerHomeDesignerNour,
      specialty: l10n.customerHomeDesignerNourSpecialty,
      image: 'assets/images/customer/nour_portrait.png',
      rating: '5.0',
      reviews: 97,
    ),
  ];

  List<_CategoryData> _categories(AppLocalizations l10n) => [
    _CategoryData(
      id: StyleCategoryId.shirts,
      label: l10n.customerHomeCategoryShirts,
      image: 'assets/images/customer/category_shirts.png',
    ),
    _CategoryData(
      id: StyleCategoryId.dresses,
      label: l10n.customerHomeCategoryDresses,
      image: 'assets/images/customer/category_dresses.png',
    ),
    _CategoryData(
      id: StyleCategoryId.jackets,
      label: l10n.customerHomeCategoryJackets,
      image: 'assets/images/customer/category_jackets.png',
    ),
    _CategoryData(
      id: StyleCategoryId.abayas,
      label: l10n.customerHomeCategoryAbayas,
      image: 'assets/images/customer/category_abayas.png',
    ),
    _CategoryData(
      id: StyleCategoryId.trousers,
      label: l10n.customerHomeCategoryTrousers,
      image: 'assets/images/customer/category_trousers.png',
    ),
  ];

  List<_EditorialData> _editorials(AppLocalizations l10n) => [
    _EditorialData(
      id: 'olive',
      title: l10n.customerHomeEditorialOliveTitle,
      credit: l10n.customerHomeByDesigner(l10n.customerHomeDesignerLaila),
      image: 'assets/images/customer/editorial_olive_fixed.png',
    ),
    _EditorialData(
      id: 'tailoring',
      title: l10n.customerHomeEditorialTailoringTitle,
      credit: l10n.customerHomeByDesigner(l10n.customerHomeDesignerOmar),
      image: 'assets/images/customer/omar_portrait.png',
    ),
  ];

  List<_StepData> _steps(AppLocalizations l10n) => [
    _StepData(
      label: l10n.customerHomeStepDesigner,
      image: 'assets/images/customer/step_designer.png',
    ),
    _StepData(
      label: l10n.customerHomeStepVision,
      image: 'assets/images/customer/step_vision.png',
    ),
    _StepData(
      label: l10n.customerHomeStepReview,
      image: 'assets/images/customer/step_review.png',
    ),
    _StepData(
      label: l10n.customerHomeStepLife,
      image: 'assets/images/customer/step_life.png',
    ),
  ];

  static double _gutter(double width) => width < 360 ? 16 : 24;
}

class _AccountSheet extends StatelessWidget {
  const _AccountSheet({
    required this.authSessionStore,
    required this.currentUserStore,
    required this.onSignOut,
  });

  final AuthSessionStore authSessionStore;
  final CurrentUserStore currentUserStore;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnimatedBuilder(
      animation: Listenable.merge([authSessionStore, currentUserStore]),
      builder: (context, _) {
        final session = authSessionStore.currentSession;
        final profile = currentUserStore.currentUser;
        final name = profile?.name ?? session?.name ?? '';
        final email = profile?.email ?? session?.email ?? '';
        final status = currentUserStore.status;
        final trimmedName = name.trim();
        final initial = trimmedName.isEmpty
            ? null
            : trimmedName.substring(0, 1);

        return Container(
          key: CustomerHomeScreen.accountSheetKey,
          padding: EdgeInsets.fromLTRB(24, 12, 24, 20 + bottomInset),
          decoration: const BoxDecoration(
            color: CustomerHomeScreen.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: CustomerHomeScreen.lineColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.customerHomeMenu,
                      style: NasijTextStyles.inter(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: CustomerHomeScreen.inkColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: l10n.customerHomeClose,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: CustomerHomeScreen.inkColor,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.customerHomeMenuSubtitle,
                style: NasijTextStyles.inter(
                  fontSize: 12,
                  height: 1.3,
                  color: CustomerHomeScreen.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CustomerHomeScreen.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: CustomerHomeScreen.lineColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CustomerHomeScreen.softColor,
                      ),
                      child: initial == null
                          ? const Icon(
                              Icons.person_outline_rounded,
                              color: CustomerHomeScreen.greenColor,
                            )
                          : Text(
                              initial.toUpperCase(),
                              style: NasijTextStyles.inter(
                                fontSize: 17,
                                height: 1,
                                fontWeight: FontWeight.w600,
                                color: CustomerHomeScreen.greenColor,
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NasijTextStyles.inter(
                              fontSize: 15,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: CustomerHomeScreen.inkColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: NasijTextStyles.inter(
                              fontSize: 12,
                              height: 1.3,
                              color: CustomerHomeScreen.secondaryTextColor,
                            ),
                          ),
                          if (status == CurrentUserLoadStatus.loading) ...[
                            const SizedBox(height: 8),
                            Row(
                              key: CustomerHomeScreen.profileLoadingKey,
                              children: [
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                      CustomerHomeScreen.greenColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.dashboardProfileLoading,
                                    style: NasijTextStyles.inter(
                                      fontSize: 11,
                                      height: 1.2,
                                      color:
                                          CustomerHomeScreen.secondaryTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (status == CurrentUserLoadStatus.failed) ...[
                            const SizedBox(height: 4),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton(
                                key: CustomerHomeScreen.profileRetryKey,
                                onPressed: currentUserStore.retry,
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      CustomerHomeScreen.greenColor,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  l10n.dashboardRefreshProfile,
                                  style: NasijTextStyles.inter(
                                    fontSize: 12,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: CustomerHomeScreen.greenColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: FilledButton(
                  key: CustomerHomeScreen.signOutKey,
                  onPressed: onSignOut,
                  style: FilledButton.styleFrom(
                    backgroundColor: CustomerHomeScreen.greenColor,
                    foregroundColor: CustomerHomeScreen.backgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    l10n.signOut,
                    style: NasijTextStyles.inter(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: CustomerHomeScreen.backgroundColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.titleKey,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final String title;
  final Key? titleKey;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            key: titleKey,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _sectionTitleStyle,
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(width: 12),
          TextButton(
            key: actionKey,
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: CustomerHomeScreen.greenColor,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: NasijTextStyles.inter(
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: CustomerHomeScreen.greenColor,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward_rounded, size: 14),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: NasijPressScale(
        scale: 0.985,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: CustomerHomeScreen.greenColor,
            foregroundColor: CustomerHomeScreen.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NasijTextStyles.inter(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: CustomerHomeScreen.backgroundColor,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DesignerCard extends StatelessWidget {
  const _DesignerCard({
    required this.designer,
    required this.l10n,
    required this.onPortfolio,
    required this.onProfile,
  });

  final _DesignerData designer;
  final AppLocalizations l10n;
  final VoidCallback onPortfolio;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return NasijPressScale(
      scale: 0.994,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: CustomerHomeScreen.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CustomerHomeScreen.lineColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 126,
              child: NasijImage(
                asset: designer.image,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      designer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: CustomerHomeScreen.inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      designer.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 11.5,
                        height: 1.3,
                        color: CustomerHomeScreen.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: CustomerHomeScreen.starColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          designer.rating,
                          style: NasijTextStyles.inter(
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: CustomerHomeScreen.inkColor,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            l10n.customerHomeReviews(designer.reviews),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NasijTextStyles.inter(
                              fontSize: 11,
                              height: 1.2,
                              color: CustomerHomeScreen.secondaryTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: FilledButton(
                              onPressed: onPortfolio,
                              style: FilledButton.styleFrom(
                                backgroundColor: CustomerHomeScreen.greenColor,
                                foregroundColor:
                                    CustomerHomeScreen.backgroundColor,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                l10n.customerHomePortfolioQuote,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NasijTextStyles.inter(
                                  fontSize: 10.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: CustomerHomeScreen.backgroundColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: OutlinedButton(
                              onPressed: onProfile,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: CustomerHomeScreen.greenColor,
                                padding: EdgeInsets.zero,
                                side: const BorderSide(
                                  color: CustomerHomeScreen.lineColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                l10n.customerHomeViewProfile,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NasijTextStyles.inter(
                                  fontSize: 10.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: CustomerHomeScreen.greenColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final _CategoryData category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = NasijImage(
      asset: category.image,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
    );

    return SizedBox(
      width: 92,
      child: NasijPressable(
        onPressed: onTap,
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: image,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: NasijTextStyles.inter(
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: CustomerHomeScreen.inkColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({required this.editorial, required this.onTap});

  final _EditorialData editorial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: NasijPressable(
        onPressed: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NasijImage(
              asset: editorial.image,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC101512)],
                  stops: [0.42, 1],
                ),
              ),
            ),
            PositionedDirectional(
              top: 12,
              end: 12,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CustomerHomeScreen.backgroundColor.withValues(
                    alpha: 0.9,
                  ),
                ),
                child: const Icon(
                  Icons.arrow_outward_rounded,
                  size: 17,
                  color: CustomerHomeScreen.greenColor,
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              end: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editorial.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: CustomerHomeScreen.backgroundColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    editorial.credit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 11,
                      height: 1.2,
                      color: CustomerHomeScreen.backgroundColor.withValues(
                        alpha: 0.78,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step});

  final _StepData step;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 66,
          height: 66,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: CustomerHomeScreen.softColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: NasijImage(asset: step.image, fit: BoxFit.contain),
        ),
        const SizedBox(height: 9),
        Text(
          step.label,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: NasijTextStyles.inter(
            fontSize: 11.5,
            height: 1.3,
            fontWeight: FontWeight.w500,
            color: CustomerHomeScreen.inkColor,
          ),
        ),
      ],
    );
  }
}

/// Figma bottom navigation: a floating 373 x 49 ivory bar with five icon-only
/// destinations. All artwork is the original NASIJ export; the selected pill
/// and Create circle are the only shapes redrawn from the component metrics.
class _CustomerBottomNav extends StatelessWidget {
  const _CustomerBottomNav({
    required this.selectedIndex,
    required this.homeLabel,
    required this.designersLabel,
    required this.createLabel,
    required this.projectsLabel,
    required this.inboxLabel,
    this.onHome,
    this.onDesigners,
    this.onCreate,
    this.onProjects,
    this.onInbox,
  });

  final int selectedIndex;
  final String homeLabel;
  final String designersLabel;
  final String createLabel;
  final String projectsLabel;
  final String inboxLabel;
  final VoidCallback? onHome;
  final VoidCallback? onDesigners;
  final VoidCallback? onCreate;
  final VoidCallback? onProjects;
  final VoidCallback? onInbox;

  static const String _homeIcon = 'assets/images/customer/nav_home.png';
  static const String _designersIcon =
      'assets/images/customer/nav_designers.png';
  static const String _createIcon = 'assets/images/customer/nav_create.png';
  static const String _projectsIcon = 'assets/images/customer/nav_projects.png';
  static const String _inboxIcon = 'assets/images/customer/nav_inbox.png';

  // Colours sampled from the exported component: the selected home glyph is
  // warm ivory and the unselected glyphs are a very dark green.
  static const Color _selectedIconColor = Color(0xFFF5EDE2);
  static const Color _unselectedIconColor = Color(0xFF102D20);

  @override
  Widget build(BuildContext context) {
    return Container(
      key: CustomerHomeScreen.bottomNavKey,
      height: CustomerHomeScreen.bottomNavHeight,
      decoration: BoxDecoration(
        color: CustomerHomeScreen.backgroundColor,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CustomerHomeScreen.bottomNavInnerPadding,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth =
                (constraints.maxWidth -
                    CustomerHomeScreen.bottomNavItemGap * 4) /
                5;
            final selectedKey = switch (selectedIndex) {
              CustomerHomeScreen.homeTabIndex => CustomerHomeScreen.homePillKey,
              CustomerHomeScreen.designersTabIndex =>
                CustomerHomeScreen.designersPillKey,
              CustomerHomeScreen.projectsTabIndex =>
                CustomerHomeScreen.projectsPillKey,
              CustomerHomeScreen.inboxTabIndex =>
                CustomerHomeScreen.inboxPillKey,
              _ => null,
            };
            final logicalIndex = selectedIndex.clamp(0, 4);
            final indicatorStart =
                logicalIndex *
                    (slotWidth + CustomerHomeScreen.bottomNavItemGap) +
                (slotWidth - CustomerHomeScreen.homePillWidth) / 2;
            return Stack(
              children: [
                if (selectedKey != null)
                  AnimatedPositionedDirectional(
                    key: const ValueKey('customer-home-selected-indicator'),
                    duration: NasijMotion.reduced(context)
                        ? Duration.zero
                        : NasijMotion.element,
                    curve: NasijMotion.standard,
                    start: indicatorStart,
                    top:
                        (CustomerHomeScreen.bottomNavItemHeight -
                            CustomerHomeScreen.homePillHeight) /
                        2,
                    width: CustomerHomeScreen.homePillWidth,
                    height: CustomerHomeScreen.homePillHeight,
                    child: SizedBox(
                      key: selectedKey,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: CustomerHomeScreen.greenColor,
                          borderRadius: BorderRadius.all(Radius.circular(18)),
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: _NavDestinationButton(
                        key: CustomerHomeScreen.homeTabKey,
                        label: homeLabel,
                        iconAsset: _homeIcon,
                        iconSize: CustomerHomeScreen.navIconSize,
                        selected:
                            selectedIndex == CustomerHomeScreen.homeTabIndex,
                        pillKey: CustomerHomeScreen.homePillKey,
                        onTap: onHome,
                      ),
                    ),
                    const SizedBox(width: CustomerHomeScreen.bottomNavItemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: CustomerHomeScreen.designersTabKey,
                        label: designersLabel,
                        iconAsset: _designersIcon,
                        iconSize: CustomerHomeScreen.navIconSize,
                        selected:
                            selectedIndex ==
                            CustomerHomeScreen.designersTabIndex,
                        pillKey: CustomerHomeScreen.designersPillKey,
                        onTap: onDesigners,
                      ),
                    ),
                    const SizedBox(width: CustomerHomeScreen.bottomNavItemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: CustomerHomeScreen.createTabKey,
                        label: createLabel,
                        iconAsset: _createIcon,
                        iconSize: CustomerHomeScreen.navCreateIconSize,
                        emphasized: true,
                        selected:
                            selectedIndex == CustomerHomeScreen.createTabIndex,
                        circleKey: CustomerHomeScreen.createCircleKey,
                        onTap: onCreate,
                      ),
                    ),
                    const SizedBox(width: CustomerHomeScreen.bottomNavItemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: CustomerHomeScreen.projectsTabKey,
                        label: projectsLabel,
                        iconAsset: _projectsIcon,
                        iconSize: CustomerHomeScreen.navIconSize,
                        selected:
                            selectedIndex ==
                            CustomerHomeScreen.projectsTabIndex,
                        pillKey: CustomerHomeScreen.projectsPillKey,
                        onTap: onProjects,
                      ),
                    ),
                    const SizedBox(width: CustomerHomeScreen.bottomNavItemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: CustomerHomeScreen.inboxTabKey,
                        label: inboxLabel,
                        iconAsset: _inboxIcon,
                        iconSize: CustomerHomeScreen.navIconSize,
                        selected:
                            selectedIndex == CustomerHomeScreen.inboxTabIndex,
                        pillKey: CustomerHomeScreen.inboxPillKey,
                        onTap: onInbox,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavDestinationButton extends StatefulWidget {
  const _NavDestinationButton({
    super.key,
    required this.label,
    required this.iconAsset,
    required this.iconSize,
    required this.selected,
    this.emphasized = false,
    this.onTap,
    this.pillKey,
    this.circleKey,
  });

  final String label;
  final String iconAsset;
  final double iconSize;
  final bool selected;
  final bool emphasized;
  final VoidCallback? onTap;
  final Key? pillKey;
  final Key? circleKey;

  @override
  State<_NavDestinationButton> createState() => _NavDestinationButtonState();
}

class _NavDestinationButtonState extends State<_NavDestinationButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final button = widget;
    Widget icon = Image.asset(
      button.iconAsset,
      width: button.iconSize,
      height: button.iconSize,
      filterQuality: FilterQuality.high,
    );
    if (!button.emphasized) {
      final isHomeIcon = button.iconAsset == _CustomerBottomNav._homeIcon;
      if (button.selected && !isHomeIcon) {
        // Non-home glyphs ship in the ink colour; tint them to the warm ivory
        // of the selected state while keeping the original artwork's alpha.
        icon = ColorFiltered(
          colorFilter: const ColorFilter.mode(
            _CustomerBottomNav._selectedIconColor,
            BlendMode.srcIn,
          ),
          child: icon,
        );
      } else if (!button.selected && isHomeIcon) {
        // The home glyph is exported in ivory for the selected pill, so tint it
        // back to the matching dark green when another destination is active.
        icon = ColorFiltered(
          colorFilter: const ColorFilter.mode(
            _CustomerBottomNav._unselectedIconColor,
            BlendMode.srcIn,
          ),
          child: icon,
        );
      }
    }

    final Widget? background = button.emphasized
        ? Container(
            key: button.circleKey,
            width: CustomerHomeScreen.createCircleSize,
            height: CustomerHomeScreen.createCircleSize,
            decoration: const BoxDecoration(
              color: CustomerHomeScreen.greenColor,
              shape: BoxShape.circle,
            ),
          )
        : null;

    return Semantics(
      button: true,
      selected: button.selected,
      enabled: button.onTap != null,
      label: button.label,
      child: SizedBox(
        height: CustomerHomeScreen.bottomNavItemHeight,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: button.onTap,
            onHighlightChanged: (pressed) {
              if (button.onTap != null && _pressed != pressed) {
                setState(() => _pressed = pressed);
              }
            },
            borderRadius: BorderRadius.circular(24),
            child: Center(
              child: AnimatedScale(
                scale: _pressed && !NasijMotion.reduced(context)
                    ? (button.emphasized ? 0.92 : 0.97)
                    : 1,
                duration: NasijMotion.reduced(context)
                    ? Duration.zero
                    : NasijMotion.micro,
                curve: NasijMotion.enter,
                child: Stack(
                  alignment: Alignment.center,
                  children: [?background, icon],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle get _sectionTitleStyle => NasijTextStyles.inter(
  fontSize: 20,
  height: 1.2,
  fontWeight: FontWeight.w600,
  color: CustomerHomeScreen.inkColor,
);

class _DesignerData {
  const _DesignerData({
    required this.id,
    required this.name,
    required this.specialty,
    required this.image,
    required this.rating,
    required this.reviews,
  });

  final String id;
  final String name;
  final String specialty;
  final String image;
  final String rating;
  final int reviews;
}

class _CategoryData {
  const _CategoryData({
    required this.id,
    required this.label,
    required this.image,
  });

  final StyleCategoryId id;
  final String label;
  final String image;
}

class _EditorialData {
  const _EditorialData({
    required this.id,
    required this.title,
    required this.credit,
    required this.image,
  });

  final String id;
  final String title;
  final String credit;
  final String image;
}

class _StepData {
  const _StepData({required this.label, required this.image});

  final String label;
  final String image;
}
