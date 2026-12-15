import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/inspiration_detail_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/features/customer_home/widgets/inspiration_grid_card.dart';
import 'package:nasij/features/customer_home/widgets/nasij_filter_chip.dart';
import 'package:nasij/l10n/app_localizations.dart';

class InspirationGalleryScreen extends StatefulWidget {
  const InspirationGalleryScreen({super.key});

  static const Key screenKey = Key('inspiration-gallery-screen');
  static const Key gridKey = Key('inspiration-gallery-grid');
  static const Key emptyKey = Key('inspiration-gallery-empty');

  static Key filterKey(InspirationStyle? style) =>
      ValueKey('inspiration-filter-${style?.name ?? 'all'}');
  static Key cardKey(String id) => ValueKey('inspiration-card-$id');

  @override
  State<InspirationGalleryScreen> createState() =>
      _InspirationGalleryScreenState();
}

class _InspirationGalleryScreenState extends State<InspirationGalleryScreen> {
  InspirationStyle? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = customerInspirationItems(l10n)
        .where((item) => _filter == null || item.styles.contains(_filter))
        .toList(growable: false);

    return CustomerPageShell(
      key: InspirationGalleryScreen.screenKey,
      title: l10n.customerHomeInspirationTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customerHomeInspirationDescription,
              style: customerBodyStyle(size: 14),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  NasijFilterChip(
                    key: InspirationGalleryScreen.filterKey(null),
                    label: l10n.customerHomeAll,
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final style in InspirationStyle.values) ...[
                    const SizedBox(width: 8),
                    NasijFilterChip(
                      key: InspirationGalleryScreen.filterKey(style),
                      label: style.label(l10n),
                      selected: _filter == style,
                      onTap: () => setState(() => _filter = style),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (items.isEmpty)
              Container(
                key: InspirationGalleryScreen.emptyKey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: customerCardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: customerLineColor),
                ),
                child: Text(
                  l10n.customerHomeNoResultsBody,
                  textAlign: TextAlign.center,
                  style: customerBodyStyle(),
                ),
              )
            else
              ValueListenableBuilder<Set<String>>(
                valueListenable: customerSavedInspirationNotifier,
                builder: (context, saved, _) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 12.0;
                      return GridView.builder(
                        key: InspirationGalleryScreen.gridKey,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: spacing,
                              mainAxisSpacing: spacing,
                              mainAxisExtent: 218,
                            ),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final designer = customerDesignerById(
                            l10n,
                            item.designerId,
                          );
                          return InspirationGridCard(
                            key: InspirationGalleryScreen.cardKey(item.id),
                            item: item,
                            designerName: designer.name,
                            saved: saved.contains(item.id),
                            l10n: l10n,
                            onTap: () => Navigator.of(context).push<void>(
                              NasijPageRoute(
                                builder: (context) =>
                                    InspirationDetailScreen(itemId: item.id),
                              ),
                            ),
                            onToggleSave: () => toggleInspirationSaved(item.id),
                          );
                        },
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
