import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/all_designers_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class StyleCategoryScreen extends StatelessWidget {
  const StyleCategoryScreen({super.key, required this.categoryId});

  final StyleCategoryId categoryId;

  static const Key screenKey = Key('style-category-screen');
  static const Key exploreDesignersKey = Key(
    'style-category-explore-designers',
  );

  static Key designerKey(String id) => ValueKey('style-category-designer-$id');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final category = styleCategoryById(l10n, categoryId);
    final designers = category.designerIds
        .map((id) => customerDesignerById(l10n, id))
        .toList(growable: false);

    return CustomerPageShell(
      key: screenKey,
      title: category.name,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [customerCardColor, customerSoftColor],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: customerLineColor),
              ),
              child: NasijImage(
                asset: category.image,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
              ),
            ),
            const SizedBox(height: 18),
            Text(category.description, style: customerBodyStyle(size: 14)),
            const SizedBox(height: 24),
            _SectionLabel(text: l10n.customerHomeGarmentExamples),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 3 : 2;
                const spacing = 12.0;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: category.examples.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    mainAxisExtent: 180,
                  ),
                  itemBuilder: (context, index) {
                    final example = category.examples[index];
                    return _ExampleTile(example: example);
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel(text: l10n.customerHomeDesignersForStyle),
            const SizedBox(height: 12),
            for (final designer in designers) ...[
              _DesignerTile(
                key: designerKey(designer.id),
                designer: designer,
                l10n: l10n,
                onTap: () => Navigator.of(context).push<void>(
                  NasijPageRoute(
                    builder: (context) =>
                        DesignerDetailScreen(designerId: designer.id),
                  ),
                ),
              ),
              if (designer != designers.last) const SizedBox(height: 10),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton(
                key: exploreDesignersKey,
                onPressed: () => Navigator.of(context).push<void>(
                  NasijPageRoute(
                    builder: (context) => AllDesignersScreen(
                      initialStyle: category.designerStyle,
                    ),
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
                  l10n.customerHomeExploreDesigners,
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

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.example});

  final StyleExample example;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: customerCardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: customerLineColor),
            ),
            child: NasijImage(
              asset: example.image,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          example.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NasijTextStyles.inter(
            fontSize: 11.5,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: customerInkColor,
          ),
        ),
      ],
    );
  }
}

class _DesignerTile extends StatelessWidget {
  const _DesignerTile({
    super.key,
    required this.designer,
    required this.l10n,
    required this.onTap,
  });

  final CustomerDesigner designer;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: customerCardColor,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: customerLineColor),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: NasijImage(
                    asset: designer.image,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      designer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 14.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: customerInkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      designer.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NasijTextStyles.inter(
                        fontSize: 11.5,
                        height: 1.25,
                        color: customerSecondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: customerStarColor,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '${designer.rating} · ${l10n.customerHomeReviews(designer.reviews)}',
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
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 20,
                color: customerGreenColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
