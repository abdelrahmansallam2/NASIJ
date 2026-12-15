import 'package:nasij/features/customer_home/screens/atelier_destinations.dart';
import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_bottom_nav.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

/// The full View Designer Profile screen.
///
/// It reuses the Customer Home chrome: the ivory header, the shared floating
/// bottom navigation and the same motion utilities. Content scrolls clear of
/// both the fixed creation CTA and the navigation bar.
class DesignerDetailScreen extends StatefulWidget {
  const DesignerDetailScreen({
    super.key,
    required this.designerId,
    this.onStartDesign,
    this.onPreview3d,
    this.onReadReviews,
  });

  final String designerId;

  /// Integration points for destinations owned by the caller.
  final VoidCallback? onStartDesign;
  final VoidCallback? onPreview3d;
  final VoidCallback? onReadReviews;

  static const Key screenKey = Key('designer-detail-screen');
  static const Key scrollViewKey = Key('designer-detail-scroll');
  static const Key headerKey = Key('designer-detail-header');
  static const Key menuKey = Key('designer-detail-menu');
  static const Key notificationsKey = Key('designer-detail-notifications');
  static const Key settingsKey = Key('designer-detail-settings');
  static const Key coverKey = Key('designer-detail-cover');
  static const Key avatarKey = Key('designer-detail-avatar');
  static const Key availabilityKey = Key('designer-detail-availability');
  static const Key nameKey = Key('designer-detail-name');
  static const Key statsKey = Key('designer-detail-stats');
  static const Key featuredKey = Key('designer-detail-featured');
  static const Key previewKey = Key('designer-detail-preview');
  static const Key designLanguageKey = Key('designer-detail-design-language');
  static const Key portfolioSectionKey = Key(
    'designer-detail-portfolio-section',
  );
  static const Key seeAllKey = Key('designer-detail-see-all');
  static const Key reviewKey = Key('designer-detail-review');
  static const Key readReviewsKey = Key('designer-detail-read-reviews');
  static const Key atelierKey = Key('designer-detail-atelier');

  /// Kept from the previous profile for existing callers and tests.
  static const Key portfolioButtonKey = Key('designer-detail-portfolio');

  static Key portfolioTileKey(int index) =>
      ValueKey('designer-detail-portfolio-$index');

  static const double _gutter = 24;

  /// Compact chrome row below the system status inset, as in the export.
  static const double _headerHeight = 44;
  static const double _ctaHeight = 56;
  static const double _ctaToNavGap = 10;
  static const double _navBottomGap = 10;

  @override
  State<DesignerDetailScreen> createState() => _DesignerDetailScreenState();
}

class _DesignerDetailScreenState extends State<DesignerDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  double get _bottomClearance =>
      DesignerDetailScreen._ctaHeight +
      DesignerDetailScreen._ctaToNavGap +
      CustomerBottomNav.height +
      DesignerDetailScreen._navBottomGap +
      20;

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

  bool get activeJourney => JourneyScope.of(context) != null;
  void showDestination(Destination dest, {int? index}) =>
      atelier(context, dest, designer: widget.designerId, index: index);
  void _startDesign(BuildContext context, CustomerDesigner designer) {
    final callback = widget.onStartDesign;
    if (callback != null) {
      callback();
      return;
    }
    if (JourneyScope.open(context, designer.id)) return;
    Navigator.of(context).push<void>(
      NasijPageRoute(
        builder: (context) => PortfolioQuoteScreen(designerId: designer.id),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: NasijTextStyles.inter(
              fontSize: 13,
              height: 1.3,
              color: customerBackgroundColor,
            ),
          ),
          backgroundColor: customerInkColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final designer = customerDesignerById(l10n, widget.designerId);
    final mediaQuery = MediaQuery.of(context);
    final topInset = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;

    // Edge-to-edge chrome: the ivory header fills the status-bar area, and the
    // scroll content starts below the status inset plus the header row. This
    // keeps the real system icons readable without a second top padding.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        key: DesignerDetailScreen.screenKey,
        backgroundColor: customerBackgroundColor,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    key: DesignerDetailScreen.scrollViewKey,
                    controller: _scrollController,
                    padding: EdgeInsets.only(top: topInset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(
                          height: DesignerDetailScreen._headerHeight,
                        ),
                        _reveal(_buildCover(context, designer)),
                        const SizedBox(height: 10),
                        _reveal(_buildIdentity(context, l10n, designer)),
                        const SizedBox(height: 20),
                        _reveal(_buildStats(context, l10n, designer)),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildFeatured(context, l10n, designer),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildDesignLanguage(context, l10n, designer),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildPortfolio(context, l10n, designer),
                        ),
                        const SizedBox(height: 30),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildClientLove(context, l10n, designer),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildAtelierBanner(context, l10n, designer),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(height: _bottomClearance + bottomInset),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildHeader(context, topInset),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(
                      bottom: DesignerDetailScreen._navBottomGap,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignerDetailScreen._gutter,
                          ),
                          child: _buildFixedCta(context, l10n, designer),
                        ),
                        const SizedBox(
                          height: DesignerDetailScreen._ctaToNavGap,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: CustomerBottomNav.horizontalMargin,
                          ),
                          child: CustomerBottomNav(
                            selectedIndex: CustomerBottomNav.designersIndex,
                            homeLabel: l10n.customerHomeNavHome,
                            designersLabel: l10n.customerHomeNavDesigners,
                            createLabel: l10n.customerHomeNavCreate,
                            projectsLabel: l10n.customerHomeNavProjects,
                            inboxLabel: l10n.customerHomeNavInbox,
                            onHome: () => returnHome(context),
                            onDesigners: activeJourney
                                ? () => showDestination(Destination.designers)
                                : null,
                            onCreate: JourneyScope.of(context) == null
                                ? null
                                : () => _startDesign(context, designer),
                            onProjects: activeJourney
                                ? () => showDestination(Destination.projects)
                                : null,
                            onInbox: activeJourney
                                ? () => showDestination(Destination.inbox)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double topInset) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: DesignerDetailScreen.headerKey,
      height: DesignerDetailScreen._headerHeight + topInset,
      padding: EdgeInsets.only(top: topInset),
      color: customerBackgroundColor,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                key: DesignerDetailScreen.menuKey,
                onPressed: activeJourney
                    ? () => showDestination(Destination.menu)
                    : () => Navigator.maybePop(context),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.menu_rounded, size: 24),
                style: IconButton.styleFrom(
                  foregroundColor: customerInkColor,
                  fixedSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          Center(
            child: ExcludeSemantics(
              child: NasijHeaderLogo(
                width: 84,
                darkColor: customerInkColor,
                greenColor: customerGreenColor,
              ),
            ),
          ),
          PositionedDirectional(
            end: 6,
            top: 0,
            bottom: 0,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: DesignerDetailScreen.notificationsKey,
                    onPressed: activeJourney
                        ? () => showDestination(Destination.notifications)
                        : () => _showComingSoon(
                            context,
                            l10n.customerHomeNotificationsComingSoon,
                          ),
                    tooltip: l10n.customerHomeNotifications,
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_none_rounded, size: 21),
                        PositionedDirectional(
                          end: -1,
                          top: -1,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFC9503E),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    style: IconButton.styleFrom(
                      foregroundColor: customerInkColor,
                      fixedSize: const Size(36, 36),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  IconButton(
                    key: DesignerDetailScreen.settingsKey,
                    onPressed: activeJourney
                        ? () => showDestination(Destination.settings)
                        : () => _showComingSoon(
                            context,
                            l10n.customerHomeSettingsComingSoon,
                          ),
                    tooltip: l10n.customerHomeSettings,
                    icon: const Icon(Icons.settings_outlined, size: 20),
                    style: IconButton.styleFrom(
                      foregroundColor: customerInkColor,
                      fixedSize: const Size(36, 36),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCover(BuildContext context, CustomerDesigner designer) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 115 px at the 393 px reference width.
        final coverHeight = (constraints.maxWidth / 3.4).clamp(110.0, 168.0);
        const avatarSize = 92.0;
        const overlap = 30.0;
        return SizedBox(
          height: coverHeight + avatarSize - overlap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  key: DesignerDetailScreen.coverKey,
                  height: coverHeight,
                  child: NasijImage(
                    asset: designer.coverImage,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    placeholderColor: customerSoftColor,
                  ),
                ),
              ),
              Positioned(
                top: coverHeight - overlap,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    key: DesignerDetailScreen.avatarKey,
                    width: avatarSize,
                    height: avatarSize,
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: customerCardColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1A000000),
                          offset: Offset(0, 3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          NasijImage(
                            asset: designer.image,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                          PositionedDirectional(
                            end: 0,
                            bottom: 0,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: customerGreenColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: customerCardColor,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 12,
                                color: customerBackgroundColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: coverHeight + 18,
                end: DesignerDetailScreen._gutter,
                child: _AvailabilityPill(
                  key: DesignerDetailScreen.availabilityKey,
                  open: designer.openForRequests,
                  label: designer.openForRequests
                      ? context.l10n.customerHomeOpenForRequests
                      : context.l10n.customerHomeAtCapacity,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIdentity(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignerDetailScreen._gutter,
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: activeJourney
                ? () => showDestination(Destination.about)
                : null,
            child: Text(
              designer.name,
              key: DesignerDetailScreen.nameKey,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: NasijTextStyles.inter(
                fontSize: 24,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: customerGreenColor,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            designer.specialty,
            textAlign: TextAlign.center,
            style: NasijTextStyles.inter(
              fontSize: 11.5,
              height: 1.35,
              color: customerSecondaryTextColor,
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: customerStarColor,
                ),
                const SizedBox(width: 4),
                Text(
                  designer.rating,
                  style: NasijTextStyles.inter(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: customerGreenColor,
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  width: 3,
                  height: 3,
                  decoration: const BoxDecoration(
                    color: customerSecondaryTextColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  l10n.customerHomeReviews(designer.reviews),
                  style: NasijTextStyles.inter(
                    fontSize: 12.5,
                    height: 1.3,
                    color: customerSecondaryTextColor,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  l10n.customerHomeDesignsCount(designer.designs),
                  style: NasijTextStyles.inter(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: customerGreenColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    final stats = <({IconData icon, String value, String label})>[
      (
        icon: Icons.calendar_today_rounded,
        value: '${designer.yearsExperience}+',
        label: l10n.customerHomeStatYears,
      ),
      (
        icon: Icons.people_alt_outlined,
        value: '${designer.clients}',
        label: l10n.customerHomeStatClients,
      ),
      (
        icon: Icons.layers_outlined,
        value: '${designer.collections}',
        label: l10n.customerHomeStatCollections,
      ),
      (
        icon: Icons.emoji_events_outlined,
        value: '${designer.awards}',
        label: l10n.customerHomeStatAwards,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignerDetailScreen._gutter,
      ),
      child: Row(
        key: DesignerDetailScreen.statsKey,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < stats.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                icon: stats[index].icon,
                value: stats[index].value,
                label: stats[index].label,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatured(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    return Container(
      key: DesignerDetailScreen.featuredKey,
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: customerCardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: customerLineColor.withValues(alpha: 0.6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -4,
            bottom: 0,
            width: 148,
            height: 196,
            child: NasijImage(
              asset: designer.featuredImage,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 138, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.customerHomeFeatured3dPiece,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NasijTextStyles.inter(
                    fontSize: 9,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: customerSecondaryTextColor,
                  ).copyWith(letterSpacing: 0.9),
                ),
                const SizedBox(height: 10),
                // The reference stacks this display title on two lines.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: 140,
                    child: Text(
                      designer.featuredTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.serif(
                        fontSize: 26,
                        height: 1.02,
                        fontWeight: FontWeight.w600,
                        color: customerGreenColor,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _OutlinePillButton(
                      key: DesignerDetailScreen.previewKey,
                      icon: Icons.view_in_ar_outlined,
                      label: l10n.customerHomePreview360Action,
                      showArrow: true,
                      onPressed: () {
                        if (activeJourney && widget.onPreview3d == null) {
                          showDestination(Destination.featured);
                          return;
                        }
                        final callback = widget.onPreview3d;
                        if (callback != null) {
                          callback();
                        } else {
                          _showComingSoon(
                            context,
                            l10n.customerHomePreviewComingSoon,
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesignLanguage(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    return Column(
      key: DesignerDetailScreen.designLanguageKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.customerHomeDesignLanguage,
                style: NasijTextStyles.inter(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: customerGreenColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.customerHomeHerSignature,
              style: NasijTextStyles.inter(
                fontSize: 9,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: customerSecondaryTextColor,
              ).copyWith(letterSpacing: 1.2),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (
              var index = 0;
              index < designer.signatureStyles.length;
              index++
            ) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: customerSoftColor.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: customerLineColor.withValues(alpha: 0.9),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      designer.signatureStyles[index],
                      maxLines: 1,
                      style: NasijTextStyles.inter(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: customerGreenColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildPortfolio(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    void openPortfolio() {
      if (activeJourney) {
        showDestination(Destination.portfolio);
        return;
      }
      Navigator.of(context).push<void>(
        NasijPageRoute(
          builder: (context) => PortfolioQuoteScreen(designerId: designer.id),
        ),
      );
    }

    final pieces = designer.portfolioImages;

    return Column(
      key: DesignerDetailScreen.portfolioSectionKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: l10n.customerHomePortfolio,
          action: _SectionAction(
            key: DesignerDetailScreen.seeAllKey,
            label: l10n.customerHomeSeeAll,
            onPressed: openPortfolio,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columnWidth = (constraints.maxWidth - gap) / 2;
            // Masonry composition from the reference: a tall portrait on the
            // left, a short landscape on the right, then two portrait tiles
            // whose bottoms align.
            final leftTop = columnWidth * 1.12;
            final leftBottom = columnWidth * 0.86;
            final rightTop = columnWidth * 0.62;
            final rightBottom = leftTop + leftBottom - rightTop;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _PortfolioTile(
                        key: DesignerDetailScreen.portfolioTileKey(0),
                        piece: pieces[0],
                        height: leftTop,
                        label: designer.name,
                        onPressed: activeJourney
                            ? () => showDestination(Destination.look, index: 0)
                            : openPortfolio,
                      ),
                      const SizedBox(height: gap),
                      _PortfolioTile(
                        key: DesignerDetailScreen.portfolioTileKey(1),
                        piece: pieces[2],
                        height: leftBottom,
                        label: designer.name,
                        onPressed: activeJourney
                            ? () => showDestination(Destination.look, index: 2)
                            : openPortfolio,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: gap),
                Expanded(
                  child: Column(
                    children: [
                      _PortfolioTile(
                        key: DesignerDetailScreen.portfolioTileKey(2),
                        piece: pieces[1],
                        height: rightTop,
                        label: designer.name,
                        onPressed: activeJourney
                            ? () => showDestination(Destination.look, index: 1)
                            : openPortfolio,
                      ),
                      const SizedBox(height: gap),
                      _PortfolioTile(
                        key: DesignerDetailScreen.portfolioTileKey(3),
                        piece: pieces[3],
                        height: rightBottom,
                        label: designer.name,
                        onPressed: activeJourney
                            ? () => showDestination(Destination.look, index: 3)
                            : openPortfolio,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildClientLove(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    final review = designer.review;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: l10n.customerHomeClientLove,
          action: _SectionAction(
            key: DesignerDetailScreen.readReviewsKey,
            label: l10n.customerHomeReadReviews,
            onPressed: () {
              if (activeJourney && widget.onReadReviews == null) {
                showDestination(Destination.reviews);
                return;
              }
              final callback = widget.onReadReviews;
              if (callback != null) {
                callback();
              } else {
                _showComingSoon(context, l10n.customerHomeReviewsComingSoon);
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Container(
          key: DesignerDetailScreen.reviewKey,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: customerCardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: customerLineColor.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 38,
                      height: 38,
                      child: NasijImage(
                        asset: review.avatar,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NasijTextStyles.inter(
                            fontSize: 12.5,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: customerGreenColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: customerStarColor,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              review.rating,
                              style: NasijTextStyles.inter(
                                fontSize: 11.5,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: customerStarColor,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '·',
                              style: NasijTextStyles.inter(
                                fontSize: 11.5,
                                height: 1.2,
                                color: customerSecondaryTextColor,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.customerHomeVerifiedClient,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NasijTextStyles.inter(
                                  fontSize: 11.5,
                                  height: 1.3,
                                  color: customerSecondaryTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '“${review.quote}”',
                style: NasijTextStyles.inter(
                  fontSize: 12.5,
                  height: 1.45,
                  color: customerSecondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAtelierBanner(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    return SizedBox(
      key: DesignerDetailScreen.atelierKey,
      height: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: customerGreenColor),
            // The supplied artwork is the full 347 × 120 editorial
            // composition: clear space on the left, fashion artwork on the
            // right. Keep it at its intended size instead of shrinking it
            // into a small decorative corner image.
            Positioned.fill(
              child: IgnorePointer(
                child: NasijImage(
                  asset: 'assets/images/customer/designer/atelier_art.png',
                  fit: BoxFit.cover,
                  alignment: Directionality.of(context) == TextDirection.rtl
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, banner) {
                // Narrow screens keep more room for the artwork so the
                // headline stays on two lines.
                final endPadding = banner.maxWidth < 320 ? 100.0 : 138.0;
                final textWidth = banner.maxWidth - 16 - endPadding;
                return Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    16,
                    10,
                    endPadding,
                    10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.customerHomeAtelierEyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NasijTextStyles.inter(
                          fontSize: 8,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: customerBackgroundColor.withValues(
                            alpha: 0.65,
                          ),
                        ).copyWith(letterSpacing: 1.3),
                      ),
                      const SizedBox(height: 3),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            // Keep the editorial break after the first clause.
                            width: textWidth < 148 ? textWidth : 148,
                            child: Text(
                              l10n.customerHomeAtelierHeadline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: NasijTextStyles.serif(
                                fontSize: textWidth < 175 ? 16.5 : 19,
                                height: 1.02,
                                fontWeight: FontWeight.w500,
                                color: customerBackgroundColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.customerHomeAtelierSupport(designer.name),
                          maxLines: 1,
                          style: NasijTextStyles.inter(
                            fontSize: 8.5,
                            height: 1.2,
                            color: customerBackgroundColor.withValues(
                              alpha: 0.72,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: _OutlinePillButton(
                          icon: null,
                          label: l10n.customerHomeStartADesign,
                          light: true,
                          showArrow: true,
                          compact: true,
                          onPressed: () => _startDesign(context, designer),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedCta(
    BuildContext context,
    AppLocalizations l10n,
    CustomerDesigner designer,
  ) {
    return Container(
      height: DesignerDetailScreen._ctaHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24103A2E),
            offset: Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      child: NasijPressScale(
        child: Material(
          color: customerGreenColor,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: DesignerDetailScreen.portfolioButtonKey,
            onTap: () => _startDesign(context, designer),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.customerHomeStartADesign,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: customerBackgroundColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 22,
                    color: customerBackgroundColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

class _AvailabilityPill extends StatelessWidget {
  const _AvailabilityPill({super.key, required this.open, required this.label});

  final bool open;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: customerSoftColor.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: open ? customerGreenColor : customerStarColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            style: NasijTextStyles.inter(
              fontSize: 9,
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: customerGreenColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
      decoration: BoxDecoration(
        color: customerCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: customerLineColor.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: customerGreenColor),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  style: NasijTextStyles.inter(
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: customerGreenColor,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: NasijTextStyles.inter(
                      fontSize: 8.5,
                      height: 1.1,
                      color: customerSecondaryTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action});

  final String title;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NasijTextStyles.inter(
              fontSize: 15,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: customerGreenColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        action,
      ],
    );
  }
}

class _SectionAction extends StatelessWidget {
  const _SectionAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NasijPressable(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              style: NasijTextStyles.inter(
                fontSize: 11.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: customerGreenColor,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 14,
              color: customerGreenColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlinePillButton extends StatelessWidget {
  const _OutlinePillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.showArrow = false,
    this.light = false,
    this.compact = false,
  });

  final IconData? icon;
  final String label;
  final VoidCallback onPressed;
  final bool showArrow;
  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const foreground = customerGreenColor;
    final background = light ? customerBackgroundColor : customerCardColor;
    return NasijPressable(
      onPressed: onPressed,
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: light
                ? customerBackgroundColor.withValues(alpha: 0.5)
                : customerGreenColor.withValues(alpha: 0.55),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 12 : 14, color: foreground),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              maxLines: 1,
              style: NasijTextStyles.inter(
                fontSize: compact ? 9.5 : 10.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
            if (showArrow) ...[
              const SizedBox(width: 9),
              Icon(
                Icons.arrow_forward_rounded,
                size: compact ? 12 : 14,
                color: foreground,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PortfolioTile extends StatelessWidget {
  const _PortfolioTile({
    super.key,
    required this.piece,
    required this.height,
    required this.label,
    required this.onPressed,
  });

  final CustomerPortfolioPiece piece;
  final double height;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      button: true,
      label: label,
      child: NasijPressable(
        onPressed: onPressed,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: height,
            width: double.infinity,
            color: customerSoftColor.withValues(alpha: 0.55),
            padding: piece.fill ? EdgeInsets.zero : const EdgeInsets.all(10),
            child: NasijImage(
              asset: piece.image,
              fit: piece.fill ? BoxFit.cover : BoxFit.contain,
              alignment: Alignment.center,
            ),
          ),
        ),
      ),
    );
  }
}
