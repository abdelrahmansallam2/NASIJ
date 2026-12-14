import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion.dart';

/// The shared five-destination Customer navigation bar.
///
/// This is the exact component rendered by Customer Home. It is public so the
/// designer profile can keep the same persistent chrome; its metrics, keys and
/// press behaviour are unchanged.
class CustomerBottomNav extends StatelessWidget {
  const CustomerBottomNav({
    super.key,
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
    this.backgroundColor = backgroundColorValue,
    this.accentColor = accentColorValue,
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
  final Color backgroundColor;
  final Color accentColor;

  static const Key containerKey = Key('customer-home-bottom-nav');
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

  static const int homeIndex = 0;
  static const int designersIndex = 1;
  static const int createIndex = 2;
  static const int projectsIndex = 3;
  static const int inboxIndex = 4;

  // Figma navigation component metrics (393 px reference width).
  static const double height = 49;
  static const double itemHeight = 46.226;
  static const double itemGap = 2.75;
  static const double horizontalMargin = 10;
  static const double innerPadding = 6;
  static const double navIconSize = 22;
  static const double navCreateIconSize = 24;
  static const double pillWidth = 56;
  static const double pillHeight = 31.434;
  static const double circleSize = 32;

  static const Color backgroundColorValue = Color(0xFFF7F5F0);
  static const Color accentColorValue = Color(0xFF164B3F);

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
      key: containerKey,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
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
        padding: const EdgeInsets.symmetric(horizontal: innerPadding),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = (constraints.maxWidth - itemGap * 4) / 5;
            final selectedKey = switch (selectedIndex) {
              homeIndex => homePillKey,
              designersIndex => designersPillKey,
              projectsIndex => projectsPillKey,
              inboxIndex => inboxPillKey,
              _ => null,
            };
            final logicalIndex = selectedIndex.clamp(0, 4);
            final indicatorStart =
                logicalIndex * (slotWidth + itemGap) +
                (slotWidth - pillWidth) / 2;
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
                    top: (itemHeight - pillHeight) / 2,
                    width: pillWidth,
                    height: pillHeight,
                    child: SizedBox(
                      key: selectedKey,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: _NavDestinationButton(
                        key: homeTabKey,
                        label: homeLabel,
                        iconAsset: _homeIcon,
                        iconSize: navIconSize,
                        accentColor: accentColor,
                        selected: selectedIndex == homeIndex,
                        pillKey: homePillKey,
                        onTap: onHome,
                      ),
                    ),
                    const SizedBox(width: itemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: designersTabKey,
                        label: designersLabel,
                        iconAsset: _designersIcon,
                        iconSize: navIconSize,
                        accentColor: accentColor,
                        selected: selectedIndex == designersIndex,
                        pillKey: designersPillKey,
                        onTap: onDesigners,
                      ),
                    ),
                    const SizedBox(width: itemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: createTabKey,
                        label: createLabel,
                        iconAsset: _createIcon,
                        iconSize: navCreateIconSize,
                        accentColor: accentColor,
                        emphasized: true,
                        selected: selectedIndex == createIndex,
                        circleKey: createCircleKey,
                        onTap: onCreate,
                      ),
                    ),
                    const SizedBox(width: itemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: projectsTabKey,
                        label: projectsLabel,
                        iconAsset: _projectsIcon,
                        iconSize: navIconSize,
                        accentColor: accentColor,
                        selected: selectedIndex == projectsIndex,
                        pillKey: projectsPillKey,
                        onTap: onProjects,
                      ),
                    ),
                    const SizedBox(width: itemGap),
                    Expanded(
                      child: _NavDestinationButton(
                        key: inboxTabKey,
                        label: inboxLabel,
                        iconAsset: _inboxIcon,
                        iconSize: navIconSize,
                        accentColor: accentColor,
                        selected: selectedIndex == inboxIndex,
                        pillKey: inboxPillKey,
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
    required this.accentColor,
    required this.selected,
    this.emphasized = false,
    this.onTap,
    this.pillKey,
    this.circleKey,
  });

  final String label;
  final String iconAsset;
  final double iconSize;
  final Color accentColor;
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
      final isHomeIcon = button.iconAsset == CustomerBottomNav._homeIcon;
      if (button.selected && !isHomeIcon) {
        // Non-home glyphs ship in the ink colour; tint them to the warm ivory
        // of the selected state while keeping the original artwork's alpha.
        icon = ColorFiltered(
          colorFilter: const ColorFilter.mode(
            CustomerBottomNav._selectedIconColor,
            BlendMode.srcIn,
          ),
          child: icon,
        );
      } else if (!button.selected && isHomeIcon) {
        // The home glyph is exported in ivory for the selected pill, so tint it
        // back to the matching dark green when another destination is active.
        icon = ColorFiltered(
          colorFilter: const ColorFilter.mode(
            CustomerBottomNav._unselectedIconColor,
            BlendMode.srcIn,
          ),
          child: icon,
        );
      }
    }

    final Widget? background = button.emphasized
        ? Container(
            key: button.circleKey,
            width: CustomerBottomNav.circleSize,
            height: CustomerBottomNav.circleSize,
            decoration: BoxDecoration(
              color: widget.accentColor,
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
        height: CustomerBottomNav.itemHeight,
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
