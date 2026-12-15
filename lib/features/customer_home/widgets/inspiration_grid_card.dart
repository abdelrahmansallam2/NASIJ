import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_image.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class InspirationGridCard extends StatelessWidget {
  const InspirationGridCard({
    super.key,
    required this.item,
    required this.designerName,
    required this.saved,
    required this.onTap,
    required this.onToggleSave,
    required this.l10n,
  });

  final InspirationItem item;
  final String designerName;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final AppLocalizations l10n;

  static Key saveKey(String id) => ValueKey('inspiration-save-$id');

  @override
  Widget build(BuildContext context) {
    return Material(
      color: customerCardColor,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          InkWell(
            onTap: onTap,
            child: NasijImage(
              asset: item.image,
              fit: BoxFit.cover,
              alignment: item.alignment,
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xD9101512)],
                  stops: [0.4, 1],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 10,
            end: 10,
            child: Semantics(
              button: true,
              toggled: saved,
              label: saved
                  ? l10n.customerHomeSavedInspiration
                  : l10n.customerHomeSaveInspiration,
              child: Material(
                color: customerBackgroundColor.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: saveKey(item.id),
                  onTap: onToggleSave,
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                      saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 18,
                      color: customerGreenColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 12,
            end: 10,
            bottom: 12,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 13.5,
                      height: 1.18,
                      fontWeight: FontWeight.w600,
                      color: customerBackgroundColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.customerHomeByDesigner(designerName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NasijTextStyles.inter(
                      fontSize: 10.5,
                      height: 1.2,
                      color: customerBackgroundColor.withValues(alpha: 0.78),
                    ),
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
