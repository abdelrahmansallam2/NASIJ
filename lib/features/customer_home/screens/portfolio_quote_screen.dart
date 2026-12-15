import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class PortfolioQuoteScreen extends StatelessWidget {
  const PortfolioQuoteScreen({super.key, required this.designerId});

  final String designerId;

  static const Key screenKey = Key('portfolio-quote-screen');
  static const Key requestQuoteKey = Key('portfolio-quote-request');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final designer = customerDesignerById(l10n, designerId);

    return CustomerPageShell(
      key: screenKey,
      title: l10n.customerHomePortfolioQuoteTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customerHomeByDesigner(designer.name),
              style: customerBodyStyle(),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.customerHomePortfolioQuoteDescription,
              style: customerBodyStyle(size: 14),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 420 ? 3 : 2;
                const spacing = 10.0;
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final piece in designer.portfolioImages)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: tileWidth,
                          height: tileWidth * 1.28,
                          child: NasijImage(
                            asset: piece.image,
                            fit: piece.fill ? BoxFit.cover : BoxFit.contain,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: customerCardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: customerLineColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _QuoteRow(
                    label: l10n.customerHomeQuoteEstimate,
                    value: l10n.customerHomeQuoteEstimateValue,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: customerLineColor),
                  ),
                  _QuoteRow(
                    label: l10n.customerHomeLeadTime,
                    value: l10n.customerHomeLeadTimeValue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: FilledButton(
                key: requestQuoteKey,
                onPressed: () => _requestQuote(context, l10n),
                style: FilledButton.styleFrom(
                  backgroundColor: customerGreenColor,
                  foregroundColor: customerBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n.customerHomeRequestQuote,
                  style: NasijTextStyles.inter(
                    fontSize: 14.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: customerBackgroundColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestQuote(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    if (JourneyScope.open(context, designerId)) return;
    await showNasijDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: customerBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          l10n.customerHomeQuoteRequestedTitle,
          style: NasijTextStyles.inter(
            fontSize: 18,
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: customerInkColor,
          ),
        ),
        content: Text(
          l10n.customerHomeQuoteRequestedBody,
          style: customerBodyStyle(size: 14, color: customerInkColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.customerHomeDone,
              style: NasijTextStyles.inter(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: customerGreenColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: NasijTextStyles.inter(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: customerSecondaryTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: NasijTextStyles.inter(
            fontSize: 14,
            height: 1.35,
            color: customerInkColor,
          ),
        ),
      ],
    );
  }
}
