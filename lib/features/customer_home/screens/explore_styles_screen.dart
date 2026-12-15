import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/style_category_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/features/customer_home/widgets/style_category_card.dart';
import 'package:nasij/l10n/app_localizations.dart';

class ExploreStylesScreen extends StatelessWidget {
  const ExploreStylesScreen({super.key});

  static const Key screenKey = Key('explore-styles-screen');
  static const Key gridKey = Key('explore-styles-grid');

  static Key categoryKey(StyleCategoryId id) =>
      ValueKey('explore-styles-category-${id.name}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = customerStyleCategories(l10n);

    return CustomerPageShell(
      key: screenKey,
      title: l10n.customerHomeExploreStylesTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customerHomeExploreStylesDescription,
              style: customerBodyStyle(size: 14),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 720 ? 3 : 2;
                const spacing = 12.0;
                return GridView.builder(
                  key: gridKey,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    mainAxisExtent: 214,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return StyleCategoryCard(
                      key: categoryKey(category.id),
                      category: category,
                      onTap: () => Navigator.of(context).push<void>(
                        NasijPageRoute(
                          builder: (context) =>
                              StyleCategoryScreen(categoryId: category.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
