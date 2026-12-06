import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion.dart';

/// A fixed-geometry registration progress segment that fills without moving
/// the surrounding header or changing the indicator's layout.
class RegistrationProgressSegment extends StatefulWidget {
  const RegistrationProgressSegment({
    super.key,
    required this.active,
    required this.scale,
    this.animateOnFirstFrame = false,
  });

  final bool active;
  final double scale;
  final bool animateOnFirstFrame;

  @override
  State<RegistrationProgressSegment> createState() =>
      _RegistrationProgressSegmentState();
}

class _RegistrationProgressSegmentState
    extends State<RegistrationProgressSegment> {
  late bool _filled;

  @override
  void initState() {
    super.initState();
    _filled = widget.active && !widget.animateOnFirstFrame;
    if (widget.active && widget.animateOnFirstFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _filled = true);
      });
    }
  }

  @override
  void didUpdateWidget(covariant RegistrationProgressSegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _filled = widget.active;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: NasijMotion.reduced(context)
        ? Duration.zero
        : NasijMotion.element,
    curve: NasijMotion.standard,
    width: 110 * widget.scale,
    height: 4 * widget.scale,
    decoration: BoxDecoration(
      color: _filled ? const Color(0xFF164B3F) : const Color(0x1A164B3F),
      borderRadius: BorderRadius.circular(2 * widget.scale),
    ),
  );
}
