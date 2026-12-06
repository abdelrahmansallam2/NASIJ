import 'package:flutter/material.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class NasijFilterChip extends StatelessWidget {
  const NasijFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = StadiumBorder(
      side: BorderSide(
        color: selected ? customerGreenColor : customerLineColor,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? customerGreenColor : customerCardColor,
        shape: border,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: border,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: Text(
              label,
              maxLines: 1,
              style: NasijTextStyles.inter(
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: selected ? customerBackgroundColor : customerInkColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
