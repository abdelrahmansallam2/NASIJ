import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class InspirationDetailScreen extends StatelessWidget {
  const InspirationDetailScreen({super.key, required this.itemId});

  final String itemId;

  static const Key screenKey = Key('inspiration-detail-screen');
  static const Key saveKey = Key('inspiration-detail-save');
  static const Key viewDesignerKey = Key('inspiration-detail-view-designer');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = inspirationById(l10n, itemId);
    final designer = customerDesignerById(l10n, item.designerId);

    return CustomerPageShell(
      key: screenKey,
      title: item.title,
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: customerSavedInspirationNotifier,
        builder: (context, saved, _) {
          final isSaved = saved.contains(item.id);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: NasijImage(
                      asset: item.image,
                      fit: BoxFit.cover,
                      alignment: item.alignment,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(item.title, style: customerPageTitleStyle(24)),
                const SizedBox(height: 4),
                Text(
                  l10n.customerHomeByDesigner(designer.name),
                  style: customerBodyStyle(size: 13.5),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.customerHomeInspirationDescription,
                  style: customerBodyStyle(size: 14),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: saveKey,
                          onPressed: () => toggleInspirationSaved(item.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: customerGreenColor,
                            side: const BorderSide(color: customerLineColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isSaved
                                ? l10n.customerHomeInspirationSaved
                                : l10n.customerHomeInspirationSave,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NasijTextStyles.inter(
                              fontSize: 13,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: customerGreenColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(
                          key: viewDesignerKey,
                          onPressed: () => Navigator.of(context).push<void>(
                            NasijPageRoute(
                              builder: (context) =>
                                  DesignerDetailScreen(designerId: designer.id),
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: customerGreenColor,
                            foregroundColor: customerBackgroundColor,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            l10n.customerHomeViewDesigner,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NasijTextStyles.inter(
                              fontSize: 13,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: customerBackgroundColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
