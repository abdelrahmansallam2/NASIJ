import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/screens/portfolio_quote_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/features/customer_home/widgets/designer_grid_card.dart';
import 'package:nasij/features/customer_home/widgets/nasij_filter_chip.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class AllDesignersScreen extends StatefulWidget {
  const AllDesignersScreen({super.key, this.initialStyle});

  final DesignerStyle? initialStyle;

  static const Key screenKey = Key('all-designers-screen');
  static const Key searchFieldKey = Key('all-designers-search');
  static const Key gridKey = Key('all-designers-grid');
  static const Key emptyKey = Key('all-designers-empty');

  static Key filterKey(DesignerStyle? style) =>
      ValueKey('all-designers-filter-${style?.name ?? 'all'}');
  static Key designerCardKey(String id) => ValueKey('all-designers-card-$id');

  @override
  State<AllDesignersScreen> createState() => _AllDesignersScreenState();
}

class _AllDesignersScreenState extends State<AllDesignersScreen> {
  late final TextEditingController _searchController;
  late DesignerStyle? _style;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _style = widget.initialStyle;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allDesigners = customerDesigners(l10n);
    final designers = allDesigners
        .where((designer) => designer.matchesQuery(_query))
        .where((designer) => designer.matchesStyle(_style))
        .toList(growable: false);

    return CustomerPageShell(
      key: AllDesignersScreen.screenKey,
      title: l10n.customerHomeAllDesignersTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customerHomeAllDesignersDescription,
              style: customerBodyStyle(),
            ),
            const SizedBox(height: 18),
            TextField(
              key: AllDesignersScreen.searchFieldKey,
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: NasijTextStyles.inter(
                fontSize: 14,
                height: 1.3,
                color: customerInkColor,
              ),
              decoration: InputDecoration(
                hintText: l10n.customerHomeSearchDesigners,
                hintStyle: NasijTextStyles.inter(
                  fontSize: 13.5,
                  height: 1.3,
                  color: customerSecondaryTextColor,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: customerGreenColor,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.customerHomeClearSearch,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: customerGreenColor,
                        ),
                      ),
                filled: true,
                fillColor: customerCardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: customerLineColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: customerGreenColor,
                    width: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  NasijFilterChip(
                    key: AllDesignersScreen.filterKey(null),
                    label: l10n.customerHomeAll,
                    selected: _style == null,
                    onTap: () => setState(() => _style = null),
                  ),
                  for (final style in DesignerStyle.values) ...[
                    const SizedBox(width: 8),
                    NasijFilterChip(
                      key: AllDesignersScreen.filterKey(style),
                      label: style.label(l10n),
                      selected: _style == style,
                      onTap: () => setState(() => _style = style),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (designers.isEmpty)
              _EmptyState(
                key: AllDesignersScreen.emptyKey,
                title: l10n.customerHomeNoResultsTitle,
                body: l10n.customerHomeNoResultsBody,
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 860
                      ? 3
                      : constraints.maxWidth >= 560
                      ? 2
                      : 1;
                  const spacing = 14.0;
                  return GridView.builder(
                    key: AllDesignersScreen.gridKey,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: designers.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      mainAxisExtent: 350,
                    ),
                    itemBuilder: (context, index) {
                      final designer = designers[index];
                      return DesignerGridCard(
                        key: AllDesignersScreen.designerCardKey(designer.id),
                        designer: designer,
                        l10n: l10n,
                        onViewProfile: () => _openDesigner(designer),
                        onPortfolioQuote: () => _openPortfolio(designer),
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

  void _openDesigner(CustomerDesigner designer) {
    Navigator.of(context).push<void>(
      NasijPageRoute(
        builder: (context) => DesignerDetailScreen(designerId: designer.id),
      ),
    );
  }

  void _openPortfolio(CustomerDesigner designer) {
    Navigator.of(context).push<void>(
      NasijPageRoute(
        builder: (context) => PortfolioQuoteScreen(designerId: designer.id),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: customerCardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: customerLineColor),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 30,
            color: customerGreenColor,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: NasijTextStyles.inter(
              fontSize: 15,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: customerInkColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, textAlign: TextAlign.center, style: customerBodyStyle()),
        ],
      ),
    );
  }
}
