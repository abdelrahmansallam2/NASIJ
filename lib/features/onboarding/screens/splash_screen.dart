import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nasij/l10n/app_localizations.dart';

const int _splashFallbackMs = 4520;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished, this.codecLoader});

  final VoidCallback? onFinished;
  @visibleForTesting
  final Future<ui.Codec> Function(Uint8List bytes)? codecLoader;

  @visibleForTesting
  static const Key captionKey = Key('splash-caption');
  @visibleForTesting
  static const Key logoKey = Key('splash-logo-gif');
  static const Duration totalDuration = Duration(
    milliseconds: _splashFallbackMs,
  );

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _asset = 'assets/logos/nasig_logo_transparent.gif';
  static const int _captionLeadMs = 820;

  late final AnimationController _captionController;
  ui.Codec? _codec;
  ui.FrameInfo? _frame;
  Timer? _frameTimer;
  bool _finishedNotified = false;
  bool _started = false;
  bool _disposed = false;
  bool _reduceMotion = false;
  int _shownFrames = 0;
  int _elapsedMs = 0;
  int _totalGifMs = _splashFallbackMs;

  @override
  void initState() {
    super.initState();
    _captionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _captionLeadMs),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!_started) {
      _reduceMotion = reduce;
      _started = true;
      if (_reduceMotion) {
        _showFinalReducedMotion();
      } else {
        _loadAndPlay();
      }
    } else if (reduce && !_reduceMotion && !_finishedNotified) {
      _reduceMotion = true;
      _showFinalReducedMotion();
    }
  }

  Future<ui.Codec> _loadCodec() async {
    final data = await rootBundle.load(_asset);
    final bytes = data.buffer.asUint8List();
    _totalGifMs = _gifTotalMsFromBytes(bytes);
    final loader = widget.codecLoader;
    if (loader != null) return loader(bytes);
    return ui.instantiateImageCodec(bytes);
  }

  Future<void> _showFinalReducedMotion() async {
    _frameTimer?.cancel();
    try {
      final codec = await _loadCodec();
      if (_disposed) {
        codec.dispose();
        return;
      }
      _codec?.dispose();
      _codec = codec;
      ui.FrameInfo? last;
      for (var i = 0; i < codec.frameCount; i++) {
        last?.image.dispose();
        last = await codec.getNextFrame();
        if (_disposed) {
          last.image.dispose();
          return;
        }
      }
      if (_disposed) {
        last?.image.dispose();
        return;
      }
      if (mounted) {
        setState(() {
          _frame?.image.dispose();
          _frame = last;
        });
      }
    } catch (_) {}
    _captionController.value = 1;
    _notifyFinished();
  }

  Future<void> _loadAndPlay() async {
    try {
      final codec = await _loadCodec();
      if (_disposed || _reduceMotion) {
        codec.dispose();
        return;
      }
      _codec = codec;
      _shownFrames = 0;
      _elapsedMs = 0;
      _scheduleNextFrame();
    } catch (_) {
      if (!_disposed) _notifyFinished();
    }
  }

  void _scheduleNextFrame() async {
    if (_disposed || _reduceMotion) return;
    final codec = _codec;
    if (codec == null) return;
    try {
      final fi = await codec.getNextFrame();
      if (_disposed || _reduceMotion) {
        fi.image.dispose();
        return;
      }
      final old = _frame;
      if (mounted) {
        setState(() {
          _frame = fi;
        });
      }
      old?.image.dispose();
      _shownFrames++;
      final frameMs = fi.duration.inMilliseconds > 0
          ? fi.duration.inMilliseconds
          : 40;
      _elapsedMs += frameMs;

      final remainingMs = _totalGifMs - _elapsedMs;
      if (!_captionController.isAnimating &&
          _captionController.value < 1 &&
          remainingMs <= _captionLeadMs) {
        final from = ((_captionLeadMs - remainingMs) / _captionLeadMs).clamp(
          0.0,
          1.0,
        );
        _captionController.forward(from: from);
      }

      final isLast = _shownFrames >= codec.frameCount;
      _frameTimer?.cancel();
      _frameTimer = Timer(Duration(milliseconds: frameMs), () {
        if (_disposed || _reduceMotion) return;
        if (isLast) {
          _onPlaybackComplete();
        } else {
          _scheduleNextFrame();
        }
      });
    } catch (_) {
      if (!_disposed) _notifyFinished();
    }
  }

  void _onPlaybackComplete() {
    if (_captionController.value < 1) {
      void status(AnimationStatus s) {
        if (s == AnimationStatus.completed) {
          _captionController.removeStatusListener(status);
          _notifyFinished();
        }
      }

      _captionController.addStatusListener(status);
      if (!_captionController.isAnimating) _captionController.forward();
    } else {
      _notifyFinished();
    }
  }

  void _notifyFinished() {
    if (_finishedNotified || _disposed) return;
    _finishedNotified = true;
    widget.onFinished?.call();
  }

  static int _gifTotalMsFromBytes(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    var i = 6;
    if (bytes.length < 13) return _splashFallbackMs;
    final packed = bytes[i + 4];
    final gctFlag = (packed & 0x80) != 0;
    final gctSize = gctFlag ? 3 * (1 << ((packed & 0x07) + 1)) : 0;
    i += 7 + gctSize;
    var total = 0;
    while (i < bytes.length) {
      final b = bytes[i++];
      if (b == 0x21) {
        if (i >= bytes.length) break;
        final label = bytes[i++];
        if (label == 0xF9 && i + 5 <= bytes.length) {
          i++;
          i++;
          final delay = bd.getUint16(i, Endian.little);
          i += 2;
          i += 1;
          i += 1;
          total += delay * 10;
        } else {
          while (i < bytes.length) {
            final sz = bytes[i++];
            if (sz == 0) break;
            i += sz;
          }
        }
      } else if (b == 0x2C) {
        if (i + 9 > bytes.length) break;
        i += 8;
        final ipacked = bytes[i++];
        final lctFlag = (ipacked & 0x80) != 0;
        final lctSize = lctFlag ? 3 * (1 << ((ipacked & 0x07) + 1)) : 0;
        i += lctSize;
        i += 1;
        while (i < bytes.length) {
          final sz = bytes[i++];
          if (sz == 0) break;
          i += sz;
        }
      } else if (b == 0x3B) {
        break;
      }
    }
    return total > 0 ? total : _splashFallbackMs;
  }

  @override
  void dispose() {
    _disposed = true;
    _frameTimer?.cancel();
    _captionController.dispose();
    _frame?.image.dispose();
    _codec?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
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

    const gifW = 1200.0,
        gifH = 900.0,
        contentLeft = 270.0,
        contentTop = 364.0,
        contentW = 658.0;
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
            child: _frame == null
                ? SizedBox(
                    key: SplashScreen.logoKey,
                    width: renderGifW,
                    height: renderGifH,
                  )
                : RawImage(
                    key: SplashScreen.logoKey,
                    image: _frame!.image,
                    width: renderGifW,
                    height: renderGifH,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
          ),
          Positioned(
            left: (size.width - captionWidth) / 2,
            width: captionWidth,
            bottom: captionBottom,
            child: AnimatedBuilder(
              animation: _captionController,
              builder: (context, _) {
                final t = Curves.easeOutCubic.transform(
                  _captionController.value,
                );
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - t)),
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
