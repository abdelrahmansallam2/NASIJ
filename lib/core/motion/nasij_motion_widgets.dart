import 'package:flutter/material.dart';
import 'nasij_motion.dart';

/// Small scale response with a stable layout and no owned ticker.
class NasijPressable extends StatefulWidget {
  const NasijPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.scale = 0.985,
  });
  final Widget child;
  final VoidCallback? onPressed;
  final double scale;

  @override
  State<NasijPressable> createState() => _NasijPressableState();
}

/// Adds a restrained physical press response without changing tap semantics.
class NasijPressScale extends StatefulWidget {
  const NasijPressScale({
    super.key,
    required this.child,
    this.scale = 0.99,
    this.enabled = true,
  });
  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<NasijPressScale> createState() => _NasijPressScaleState();
}

/// A compact, reduced-motion-aware switch for icons, validation copy, and
/// button loading/success states.
class NasijMotionSwitcher extends StatelessWidget {
  const NasijMotionSwitcher({
    super.key,
    required this.child,
    this.duration = NasijMotion.element,
    this.verticalOffset = 0.04,
  });

  final Widget child;
  final Duration duration;
  final double verticalOffset;

  @override
  Widget build(BuildContext context) {
    final reduced = NasijMotion.reduced(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      switchInCurve: NasijMotion.enter,
      switchOutCurve: NasijMotion.standard,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: reduced || verticalOffset == 0
            ? child
            : SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0, verticalOffset),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
      ),
      child: child,
    );
  }
}

/// Animates validation and request feedback in and out without abrupt layout
/// changes. Pass null when the message is not active.
class NasijAnimatedMessage extends StatelessWidget {
  const NasijAnimatedMessage({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    alignment: Alignment.topCenter,
    duration: NasijMotion.reduced(context)
        ? Duration.zero
        : NasijMotion.element,
    curve: NasijMotion.enter,
    child: NasijMotionSwitcher(
      child: child ?? const SizedBox.shrink(key: ValueKey('empty-message')),
    ),
  );
}

class _NasijPressScaleState extends State<NasijPressScale> {
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant NasijPressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pressed) _pressed = false;
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _setPressed(widget.enabled),
    onPointerUp: (_) => _setPressed(false),
    onPointerCancel: (_) => _setPressed(false),
    child: AnimatedScale(
      scale: _pressed && widget.enabled && !NasijMotion.reduced(context)
          ? widget.scale
          : 1,
      duration: NasijMotion.reduced(context)
          ? Duration.zero
          : NasijMotion.micro,
      curve: NasijMotion.enter,
      child: widget.child,
    ),
  );
}

class _NasijPressableState extends State<NasijPressable> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final reduced = NasijMotion.reduced(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onPressed,
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onPressed == null
          ? null
          : () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: !reduced && _pressed ? widget.scale : 1,
        duration: reduced ? Duration.zero : NasijMotion.micro,
        curve: NasijMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// Reveals a section once when it approaches the viewport.
class NasijScrollReveal extends StatefulWidget {
  const NasijScrollReveal({
    super.key,
    required this.child,
    required this.scrollController,
    this.delay = Duration.zero,
    this.duration = NasijMotion.sectionReveal,
  });
  final Widget child;
  final ScrollController scrollController;
  final Duration delay;
  final Duration duration;

  @override
  State<NasijScrollReveal> createState() => _NasijScrollRevealState();
}

class _NasijScrollRevealState extends State<NasijScrollReveal>
    with SingleTickerProviderStateMixin {
  final GlobalKey _key = GlobalKey();
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  bool _started = false;
  bool _checkQueued = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _controller, curve: NasijMotion.enter);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.045),
      end: Offset.zero,
    ).animate(_opacity);
    widget.scrollController.addListener(_queueCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didUpdateWidget(covariant NasijScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_queueCheck);
      widget.scrollController.addListener(_queueCheck);
    }
  }

  void _queueCheck() {
    if (_started || _checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    if (!mounted || _started) return;
    final object = _key.currentContext?.findRenderObject();
    if (object is! RenderBox || !object.hasSize) return;
    final top = object.localToGlobal(Offset.zero).dy;
    final height = object.size.height;
    final screenHeight = MediaQuery.sizeOf(context).height;
    if (top < screenHeight * 0.92 && top + height > 0) {
      _started = true;
      if (NasijMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        Future<void>.delayed(widget.delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_queueCheck);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    key: _key,
    opacity: _opacity,
    child: SlideTransition(position: _offset, child: widget.child),
  );
}
