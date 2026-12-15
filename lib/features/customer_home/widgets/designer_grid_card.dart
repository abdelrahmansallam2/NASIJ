import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class DesignerGridCard extends StatelessWidget {
  const DesignerGridCard({
    super.key,
    required this.designer,
    required this.l10n,
    required this.onViewProfile,
    required this.onPortfolioQuote,
  });

  final CustomerDesigner designer;
  final AppLocalizations l10n;
  final VoidCallback onViewProfile;
  final VoidCallback onPortfolioQuote;

  static Key profileKey(String id) => ValueKey('designer-card-profile-$id');
  static Key portfolioKey(String id) => ValueKey('designer-card-portfolio-$id');

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: customerCardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: customerLineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 152,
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
                      color: customerInkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    designer.specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 11.5,
                      height: 1.3,
                      color: customerSecondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: customerStarColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        designer.rating,
                        style: NasijTextStyles.inter(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: customerInkColor,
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
                            color: customerSecondaryTextColor,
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
                          height: 38,
                          child: FilledButton(
                            key: portfolioKey(designer.id),
                            onPressed: onPortfolioQuote,
                            style: FilledButton.styleFrom(
                              backgroundColor: customerGreenColor,
                              foregroundColor: customerBackgroundColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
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
                                color: customerBackgroundColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: OutlinedButton(
                            key: profileKey(designer.id),
                            onPressed: onViewProfile,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: customerGreenColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              side: const BorderSide(color: customerLineColor),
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
                                color: customerGreenColor,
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
    );
  }
}
