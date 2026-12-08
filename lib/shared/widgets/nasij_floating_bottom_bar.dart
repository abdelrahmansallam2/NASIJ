import 'package:flutter/material.dart';

class NasijFloatingBottomBar extends StatelessWidget {
  const NasijFloatingBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onAddTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onAddTap;

  static const Color _barBgColor = Color(0xFFF3F2EC);
  static const Color _activePillColor = Color(0xFF1B4332);
  static const Color _iconColor = Color(0xFF1B4332);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _barBgColor,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(
              index: 0,
              label: 'Home',
              outlineIcon: Icons.home_outlined,
              filledIcon: Icons.home_rounded,
            ),
            _buildNavItem(
              index: 1,
              label: 'Profile',
              outlineIcon: Icons.person_outline_rounded,
              filledIcon: Icons.person_rounded,
            ),
            _buildCenterAddButton(),
            _buildNavItem(
              index: 2,
              label: 'Designs',
              outlineIcon: Icons.layers_outlined,
              filledIcon: Icons.layers,
            ),
            _buildNavItem(
              index: 3,
              label: 'Messages',
              outlineIcon: Icons.chat_bubble_outline_rounded,
              filledIcon: Icons.chat_bubble_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData outlineIcon,
    required IconData filledIcon,
  }) {
    final isSelected = currentIndex == index;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isSelected ? 22 : 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected ? _activePillColor : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(
            isSelected ? filledIcon : outlineIcon,
            size: 24,
            color: isSelected ? Colors.white : _iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildCenterAddButton() {
    return Semantics(
      button: true,
      label: 'Create',
      child: GestureDetector(
        onTap: onAddTap ?? () => onTap(4),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: _activePillColor,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 26,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
