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
