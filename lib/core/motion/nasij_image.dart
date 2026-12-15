import 'package:flutter/material.dart';
import 'nasij_motion.dart';

/// Asset image with a matching, layout-stable decode placeholder.
class NasijImage extends StatelessWidget {
  const NasijImage({
    super.key,
    required this.asset,
    this.fit,
    this.alignment = Alignment.center,
    this.placeholderColor = const Color(0xFFEDE8DE),
    this.filterQuality = FilterQuality.medium,
  });
  final String asset;
  final BoxFit? fit;
  final Alignment alignment;
  final Color placeholderColor;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    fit: fit,
    alignment: alignment,
    filterQuality: filterQuality,
    frameBuilder: (context, child, frame, sync) {
      if (sync || NasijMotion.reduced(context)) return child;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (frame == null)
            ColoredBox(color: placeholderColor)
          else
            const SizedBox.expand(),
          AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: NasijMotion.image,
            curve: NasijMotion.enter,
            child: child,
          ),
        ],
      );
    },
    errorBuilder: (context, error, stack) => ColoredBox(
      color: placeholderColor,
      child: const Center(
        child: Icon(Icons.broken_image_outlined, color: Color(0xFF6B6B62)),
      ),
    ),
  );
}

/// Reusable restrained placeholder for future asynchronous Customer content.
class NasijSkeleton extends StatefulWidget {
  const NasijSkeleton({super.key, this.width, this.height, this.radius = 14});
  final double? width;
  final double? height;
  final double radius;

  @override
  State<NasijSkeleton> createState() => _NasijSkeletonState();
}

class _NasijSkeletonState extends State<NasijSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NasijMotion.shimmer,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NasijMotion.reduced(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        gradient: LinearGradient(
          begin: Alignment(-1.5 + _controller.value * 3, 0),
          end: Alignment(-0.5 + _controller.value * 3, 0),
          colors: const [
            Color(0xFFEDE8DE),
            Color(0xFFF7F5F0),
            Color(0xFFEDE8DE),
          ],
        ),
      ),
    ),
  );
}
