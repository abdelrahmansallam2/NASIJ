import 'package:flutter/material.dart';
import 'package:nasij/l10n/app_localizations.dart';

class VerificationEmailRow extends StatelessWidget {
  const VerificationEmailRow({
    super.key,
    required this.email,
    required this.scale,
    required this.onEdit,
    this.rowKey,
    this.emailKey,
    this.editKey,
    this.backgroundColor = const Color(0xFFF2F2F2),
    this.textColor = const Color(0xFF202020),
    this.accentColor = const Color(0xFF164B3F),
  });

  final String email;
  final double scale;
  final VoidCallback onEdit;
  final Key? rowKey;
  final Key? emailKey;
  final Key? editKey;
  final Color backgroundColor;
  final Color textColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: rowKey,
      height: 48 * scale,
      padding: EdgeInsets.only(left: 14 * scale, right: 4 * scale),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Row(
        children: [
          Icon(Icons.mail_outline, size: 20 * scale, color: textColor),
          SizedBox(width: 12 * scale),
          Expanded(
            child: Text(
              key: emailKey,
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14 * scale,
                fontWeight: FontWeight.w500,
                height: 20 / 14,
                color: textColor,
              ),
            ),
          ),
          SizedBox(width: 12 * scale),
          SizedBox(
            width: 56 * scale,
            height: 48 * scale,
            child: TextButton(
              key: editKey,
              onPressed: onEdit,
              style: ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(accentColor),
                overlayColor: WidgetStatePropertyAll(
                  accentColor.withValues(alpha: 0.06),
                ),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(
                  Size(56 * scale, 48 * scale),
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: WidgetStatePropertyAll(
                  TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                  ),
                ),
              ),
              child: Text(l10n.editEmail),
            ),
          ),
        ],
      ),
    );
  }
}
