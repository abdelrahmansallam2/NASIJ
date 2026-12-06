import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/features/customer_home/widgets/nasij_filter_chip.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class DesignerDetailScreen extends StatelessWidget {
  const DesignerDetailScreen({super.key, required this.designerId});

  final String designerId;

  static const Key screenKey = Key('designer-detail-screen');
  static const Key portfolioButtonKey = Key('designer-detail-portfolio');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final designer = customerDesignerById(l10n, designerId);

    return CustomerPageShell(
      key: screenKey,
      title: l10n.customerHomeDesignerProfileTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: NasijImage(
                  asset: designer.image,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(designer.name, style: customerPageTitleStyle(24)),
            const SizedBox(height: 4),
            Text(designer.specialty, style: customerBodyStyle()),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _MetaItem(
                  icon: Icons.star_rounded,
                  iconColor: customerStarColor,
                  label:
                      '${designer.rating} · ${l10n.customerHomeReviews(designer.reviews)}',
                ),
                _MetaItem(
                  icon: Icons.place_outlined,
                  iconColor: customerGreenColor,
                  label: l10n.customerHomeBasedIn(designer.city),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _SectionLabel(text: l10n.customerHomeAboutDesigner),
            const SizedBox(height: 8),
            Text(designer.bio, style: customerBodyStyle(size: 14)),
            const SizedBox(height: 22),
            _SectionLabel(text: l10n.customerHomeSpecialties),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final style in designer.styles)
                  NasijFilterChip(
                    label: style.label(l10n),
                    selected: true,
                    onTap: () {},
                  ),
              ],
            ),
            const SizedBox(height: 22),
            _SectionLabel(text: l10n.customerHomePortfolio),
            const SizedBox(height: 10),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: designer.portfolioImages.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: NasijImage(
                      asset: designer.portfolioImages[index],
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton(
                key: portfolioButtonKey,
                onPressed: () => Navigator.of(context).push<void>(
                  NasijPageRoute(
                    builder: (context) =>
                        PortfolioQuoteScreen(designerId: designer.id),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: customerGreenColor,
                  foregroundColor: customerBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n.customerHomePortfolioQuote,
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
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: NasijTextStyles.inter(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: customerInkColor,
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: NasijTextStyles.inter(
            fontSize: 12,
            height: 1.3,
            fontWeight: FontWeight.w500,
            color: customerInkColor,
          ),
        ),
      ],
    );
  }
}
