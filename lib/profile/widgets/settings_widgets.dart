import 'package:flutter/material.dart';

import '../profile_theme.dart';
import 'shared_widgets.dart';

/// One row of a settings card: title, subtitle and a down chevron.
///
/// If [expandedChild] is given the row expands in place when tapped;
/// otherwise it only calls [onTap] (the Figma frame does not show
/// what the chevron opens).
class SettingsRow extends StatefulWidget {
  const SettingsRow({
    required this.title,
    required this.subtitle,
    this.expandedChild,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? expandedChild;
  final VoidCallback? onTap;

  @override
  State<SettingsRow> createState() => _SettingsRowState();
}

class _SettingsRowState extends State<SettingsRow> {
  bool _isExpanded = false;

  void _handleTap() {
    if (widget.expandedChild != null) {
      setState(() => _isExpanded = !_isExpanded);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.expandedChild;
    final hasAction = details != null || widget.onTap != null;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          expanded: details == null ? null : _isExpanded,
          child: InkWell(
            onTap: hasAction ? _handleTap : null,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: NasijText.rowTitle),
                        const SizedBox(height: 2),
                        Text(widget.subtitle, style: NasijText.captionSmall),
                      ],
                    ),
                  ),
                  if (hasAction)
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: duration,
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: NasijColors.textPrimary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isExpanded && details != null
              ? Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                  child: details,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// White card holding [rows] separated by hairline dividers.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.rows, super.key});

  final List<SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: NasijColors.divider,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class DeliveryPaymentsGroup extends StatelessWidget {
  const DeliveryPaymentsGroup({
    required this.defaultAddress,
    required this.onAction,
    super.key,
  });

  final String defaultAddress;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      rows: [
        SettingsRow(
          title: 'Default address',
          subtitle: defaultAddress,
          onTap: () => onAction('Default address'),
        ),
        SettingsRow(
          title: 'Payment methods',
          subtitle: 'Add or manage your payment options',
          onTap: () => onAction('Payment methods'),
        ),
      ],
    );
  }
}

class AccountSettingsGroup extends StatelessWidget {
  const AccountSettingsGroup({
    required this.languageName,
    required this.appearanceName,
    required this.onAction,
    super.key,
  });

  final String languageName;
  final String appearanceName;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      rows: [
        SettingsRow(
          title: 'Notifications',
          subtitle: 'Design and order updates',
          onTap: () => onAction('Notifications'),
        ),
        SettingsRow(
          title: 'Language',
          subtitle: languageName,
          onTap: () => onAction('Language'),
        ),
        SettingsRow(
          title: 'Appearance',
          subtitle: appearanceName,
          onTap: () => onAction('Appearance'),
        ),
        SettingsRow(
          title: 'Password & security',
          subtitle: 'Manage your sign-in details',
          onTap: () => onAction('Password and security'),
        ),
        SettingsRow(
          title: 'Privacy & data',
          subtitle: 'Manage your personal information',
          onTap: () => onAction('Privacy and data'),
        ),
      ],
    );
  }
}

class HelpSupportGroup extends StatelessWidget {
  const HelpSupportGroup({required this.onAction, super.key});

  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      rows: [
        SettingsRow(
          title: 'Help center',
          subtitle: 'FAQs and guidance for your projects',
          onTap: () => onAction('Help center'),
        ),
        SettingsRow(
          title: 'Contact NASIJ',
          subtitle: "We're here if you need a hand",
          onTap: () => onAction('Contact NASIJ'),
        ),
      ],
    );
  }
}

// ============================================================================
