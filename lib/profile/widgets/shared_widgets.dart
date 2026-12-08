import 'package:flutter/material.dart';

import '../profile_theme.dart';

/// Rounded card used by almost every block on the profile page.
///
/// A [Material] sits inside the shadow box so `InkWell` ripples of children
/// stay visible and are clipped to the rounded corners.
class NasijCard extends StatelessWidget {
  const NasijCard({
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(16),
    this.color = NasijColors.surface,
    this.borderColor = NasijColors.border,
    this.hasShadow = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  /// Pass `null` for a card with no outline.
  final Color? borderColor;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final outline = borderColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: NasijRadii.card,
        boxShadow: hasShadow ? const [NasijShadows.card] : null,
      ),
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: NasijRadii.card,
          side: outline == null ? BorderSide.none : BorderSide(color: outline),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Text button shown at the end of a section header ("Edit", "Manage"...).
class SectionAction {
  const SectionAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// A titled block: spacing above, header row, then [child].
class NasijSection extends StatelessWidget {
  const NasijSection({
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    super.key,
  });

  final String title;
  final String? subtitle;
  final SectionAction? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NasijSpacing.sectionGap),
        _SectionHeader(title: title, subtitle: subtitle, action: action),
        const SizedBox(height: NasijSpacing.headerToContent),
        child,
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final SectionAction? action;

  @override
  Widget build(BuildContext context) {
    final trailing = action;
    final description = subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: NasijText.sectionTitle),
                ),
              ),
              if (trailing != null)
                TextButton(
                  onPressed: trailing.onPressed,
                  style: TextButton.styleFrom(
                    foregroundColor: NasijColors.primary,
                    textStyle: NasijText.action,
                    minimumSize: const Size(48, 32),
                    padding: EdgeInsets.zero,
                    alignment: AlignmentDirectional.centerEnd,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(trailing.label),
                ),
            ],
          ),
        ),
        if (description != null) Text(description, style: NasijText.caption),
      ],
    );
  }
}

class _NavDestination {
  const _NavDestination(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Floating pill-shaped bottom bar.
///
/// Index 2 is the "create" action (always a filled circle); every other
/// index is a normal tab that shows a filled pill when selected.
/// The labels are only used for screen readers.
class NasijBottomNav extends StatelessWidget {
  const NasijBottomNav({
    required this.selectedIndex,
    required this.onItemSelected,
    super.key,
  });

  static const double height = 60;
  static const int actionIndex = 2;

  static const List<_NavDestination> _destinations = [
    _NavDestination(Icons.home_outlined, 'Home'),
    _NavDestination(Icons.person_outline, 'Profile'),
    _NavDestination(Icons.add, 'Create'),
    _NavDestination(Icons.layers_outlined, 'Designs'),
    _NavDestination(Icons.chat_bubble_outline, 'Messages'),
  ];

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(40)),
        boxShadow: [NasijShadows.nav],
      ),
      child: Material(
        color: NasijColors.navBackground,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (var i = 0; i < _destinations.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _destinations[i].icon,
                    label: _destinations[i].label,
                    isAction: i == actionIndex,
                    isSelected: i == selectedIndex,
                    onTap: () => onItemSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isAction,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isAction;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFilled = isAction || isSelected;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: Center(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: isFilled ? NasijColors.primary : Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: SizedBox(
              width: isAction ? 40 : 56,
              height: isAction ? 40 : 38,
              child: Center(
                child: Icon(
                  icon,
                  size: 22,
                  color: isFilled ? Colors.white : NasijColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
