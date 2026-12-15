import 'package:flutter/material.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

/// Shared chrome for every destination pushed from Customer Home.
class CustomerPageShell extends StatelessWidget {
  const CustomerPageShell({
    super.key,
    required this.title,
    required this.body,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final Widget body;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customerBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 16, 8),
              child: Row(
                children: [
                  if (showBack)
                    BackButton(color: customerGreenColor)
                  else
                    const SizedBox(width: 48),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: customerInkColor,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

TextStyle customerPageTitleStyle(double size) => NasijTextStyles.inter(
  fontSize: size,
  height: 1.15,
  fontWeight: FontWeight.w600,
  color: customerInkColor,
);

TextStyle customerBodyStyle({double size = 13.5, Color? color}) =>
    NasijTextStyles.inter(
      fontSize: size,
      height: 1.45,
      color: color ?? customerSecondaryTextColor,
    );
