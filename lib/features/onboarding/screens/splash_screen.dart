import 'package:flutter/material.dart';
import 'package:nasij/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @visibleForTesting
  static const Key captionKey = Key('splash-caption');

  @visibleForTesting
  static const Key logoKey = Key('splash-logo-gif');

  static const int _totalDurationMs = 4520; // NASIJ GIF total duration
  static const Duration totalDuration = Duration(
    milliseconds: _totalDurationMs,
  );

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _finishedNotified = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SplashScreen.totalDuration,
    )..addStatusListener(_handleStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduceMotion) {
        _controller.value = 1;
        _notifyFinished();
      } else {
        _controller.forward(from: 0);
      }
    });
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _notifyFinished();
  }

  void _notifyFinished() {
    if (_finishedNotified) return;
    _finishedNotified = true;
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  double _captionOpacity(double progressMs) {
    const start = 3700.0;
    const end = 4520.0;
    if (progressMs <= start) return 0;
    final t = ((progressMs - start) / (end - start)).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(t);
  }

  double _captionDy(double progressMs) {
    const start = 3700.0;
    const end = 4520.0;
    const rise = 20.0;
    if (progressMs <= start) return rise;
    final t = ((progressMs - start) / (end - start)).clamp(0.0, 1.0);
    return rise * (1 - Curves.easeOutCubic.transform(t));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final reduceMotion = media.disableAnimations;
    if (reduceMotion && _controller.value != 1) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _notifyFinished());
    }

    final size = media.size;
    final bottomInset = media.padding.bottom;
    final scale = size.width / 390.0;
    final logoWidth = 229.51 * scale;
    final logoTop = 393.0 * (size.height / 844.0);
    final captionWidth = 322.0 * scale;
    final captionBottom = 64.0 + bottomInset;
    final captionStyle =
        Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: const Color(0xFFF7F5F0),
          fontSize: 17 * scale.clamp(0.85, 1.25),
          fontWeight: FontWeight.w400,
          height: 28 / 17,
        ) ??
        TextStyle(
          color: const Color(0xFFF7F5F0),
          fontSize: 17 * scale.clamp(0.85, 1.25),
          fontWeight: FontWeight.w400,
          height: 28 / 17,
        );
    final l10n = AppLocalizations.of(context)!;

    // GIF is 1200x900 with transparent margins; visible content bbox ~270,364,928,528.
    // Scale so visible content width matches logoWidth and keep same visible top.
    const gifW = 1200.0;
    const gifH = 900.0;
    const contentLeft = 270.0;
    const contentTop = 364.0;
    const contentW = 658.0;
    final gifScale = logoWidth / contentW;
    final renderGifW = gifW * gifScale;
    final renderGifH = gifH * gifScale;
    final gifLeft = (size.width - logoWidth) / 2 - contentLeft * gifScale;
    final gifTop = logoTop - contentTop * gifScale;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF11876D), Color(0xFF001410)],
                  stops: [0.0, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            left: gifLeft,
            top: gifTop,
            width: renderGifW,
            height: renderGifH,
            child: Image.asset(
              'assets/logos/nasig_logo_transparent.gif',
              key: SplashScreen.logoKey,
              width: renderGifW,
              height: renderGifH,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ),
          Positioned(
            left: (size.width - captionWidth) / 2,
            width: captionWidth,
            bottom: captionBottom,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final ms = _controller.value * SplashScreen._totalDurationMs;
                final opacity = reduceMotion ? 1.0 : _captionOpacity(ms);
                final dy = reduceMotion ? 0.0 : _captionDy(ms);
                return Opacity(
                  opacity: opacity,
                  child: Transform.translate(
                    offset: Offset(0, dy),
                    child: SizedBox(
                      key: SplashScreen.captionKey,
                      height: 28 * scale.clamp(0.85, 1.25),
                      child: Center(
                        child: Text(
                          l10n.splashCaption,
                          textAlign: TextAlign.center,
                          style: captionStyle,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
