part of '../screens/journey_screen.dart';

class _Float extends StatefulWidget {
  const _Float(this.builder);
  final Widget Function(double) builder;
  @override
  State<_Float> createState() => _FloatState();
}

class _FloatState extends State<_Float> with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.stop();
      motion.value = 0;
      return;
    }
    if (!motion.isAnimating) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          motion.repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: motion,
    builder: (_, _) => widget.builder(Curves.easeInOut.transform(motion.value)),
  );
}
