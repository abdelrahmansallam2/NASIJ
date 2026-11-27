import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import 'nasij_logo_paths.dart';

class NasijSplashTiming {
  // 0.0–4.4 s: needle entrance and letter pickups.
  static const int needleEntranceStartMs = 0;
  static const int needleEntranceEndMs = 500;
  static const int letterPickupWindowMs = 3900; // 500..4400
  static const int firstPickupMs = 1000;
  static const int otherPickupMs = 725;
  static const int letterAssemblyEndMs = 4400;

  // Per-letter pickup phases (fractions of that letter's pickup duration).
  static const double stitchEndT = 0.18; // reach + short stitch
  static const double slackEndT = 0.42; // thread hangs loose
  static const double tautT = 0.56; // slack disappears, pull begins
  static const double settleStartT = 0.90; // ease rotation back to zero

  // 4.4–5.3 s: three dots enter from the right in one horizontal row.
  static const int dotEntryStartMs = letterAssemblyEndMs;
  static const int dotEntryEndMs = 5300;

  // 5.3–6.3 s: dots complete orbit and settle; last dot gets finishing tug.
  static const int dotFlourishEndMs = 6300;
  static const double finishingTugStartT =
      0.82; // within dot flourish, last-dot tug

  // 6.3–7.0 s: caption rises and fades in.
  static const int captionStartMs = dotFlourishEndMs;
  static const int captionEndMs = 7000;

  static const int totalDurationMs = captionEndMs;
  static const Duration totalDuration = Duration(milliseconds: totalDurationMs);

  static const double letterTravel =
      28.0; // SVG units (legacy, kept for compat)
  static const double dotEntrySpacing = 14.0; // SVG units
  static const double dotEntryLead = 28.0; // SVG units
  static const double captionRisePx = 20.0; // logical px

  // Tunable visual parameters (SVG units unless noted).
  static const double needleLength = 22.0;
  static const double needleThickness = 1.6;
  static const double threadSlack = 14.0;
  static const double pullTilt = 0.10; // radians, max letter tilt during pull
}

class AnimatedNasijLogo extends StatelessWidget {
  const AnimatedNasijLogo({
    super.key,
    required this.progress,
    this.width = 230,
    this.color = NasijLogoPaths.logoColor,
    this.reduceMotion = false,
    this.semanticLabel = 'NASIJ logo',
  });

  final double progress; // 0..1 over NasijSplashTiming.totalDuration
  final double width;
  final Color color;
  final bool reduceMotion;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final height =
        width * NasijLogoPaths.viewBoxHeight / NasijLogoPaths.viewBoxWidth;
    // Extra drawing room for scattered letters/needle; does not affect layout.
    final pad = width * 0.45;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        width: width,
        height: height,
        child: OverflowBox(
          minWidth: width + pad * 2,
          maxWidth: width + pad * 2,
          minHeight: height + pad * 2,
          maxHeight: height + pad * 2,
          child: CustomPaint(
            size: Size(width + pad * 2, height + pad * 2),
            painter: _NasijLogoPainter(
              progressMs:
                  (reduceMotion ? 1.0 : progress) *
                  NasijSplashTiming.totalDurationMs,
              color: color,
              reduceMotion: reduceMotion,
              padding: pad,
              logoSize: Size(width, height),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlutterPathProxy implements PathProxy {
  _FlutterPathProxy(this.path);
  final Path path;
  @override
  void close() => path.close();
  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    path.cubicTo(x1, y1, x2, y2, x3, y3);
  }

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}

class _LetterPlan {
  const _LetterPlan({
    required this.pathIndex,
    required this.scatter,
    required this.attachLocal,
    required this.startMs,
    required this.durationMs,
  });
  final int pathIndex;
  final Offset scatter; // top-left translation of glyph in SVG space
  final Offset attachLocal; // attachment point in glyph local SVG coords
  final int startMs;
  final int durationMs;
}

class _NasijLogoPainter extends CustomPainter {
  _NasijLogoPainter({
    required this.progressMs,
    required this.color,
    required this.reduceMotion,
    required this.padding,
    required this.logoSize,
  });

  final double progressMs;
  final Color color;
  final bool reduceMotion;
  final double padding;
  final Size logoSize;

  static final List<Path> _letterPaths = <String>[
    NasijLogoPaths.letterN,
    NasijLogoPaths.letterA,
    NasijLogoPaths.letterS,
    NasijLogoPaths.letterI,
    NasijLogoPaths.letterJBody,
  ].map(_parsePath).toList();

  static final List<Path> _dotPaths = NasijLogoPaths.dotPaths
      .map(_parsePath)
      .toList();

  static final List<Rect> _letterBounds = _letterPaths
      .map((p) => p.getBounds())
      .toList();

  // Attachment points: deterministic point on each glyph outline (SVG coords).
  static final List<Offset> _attachLocal = List<Offset>.generate(5, (i) {
    final m = _letterPaths[i].computeMetrics().first;
    final len = m.length;
    // Pick points on visible strokes; fractions chosen for readability.
    const fracs = [0.08, 0.12, 0.10, 0.25, 0.05];
    return m.getTangentForOffset(len * fracs[i])!.position;
  });

  // Scattered positions (translation offset from final position), SVG units.
  // Distinct visible areas with margin; responsive by nature of SVG space.
  static const List<Offset> _scatter = <Offset>[
    Offset(-70, -55), // N - upper left
    Offset(-20, 75), // A - lower left
    Offset(55, -70), // S - upper right
    Offset(85, 55), // I - lower right
    Offset(-95, 30), // J - far left
  ];

  static final List<_LetterPlan> _plans = _buildPlans();

  static List<_LetterPlan> _buildPlans() {
    final plans = <_LetterPlan>[];
    var t = NasijSplashTiming.needleEntranceEndMs;
    for (var i = 0; i < 5; i++) {
      final dur = i == 0
          ? NasijSplashTiming.firstPickupMs
          : NasijSplashTiming.otherPickupMs;
      plans.add(
        _LetterPlan(
          pathIndex: i,
          scatter: _scatter[i],
          attachLocal: _attachLocal[i],
          startMs: t,
          durationMs: dur,
        ),
      );
      t += dur;
    }
    return plans;
  }

  static Path _parsePath(String data) {
    final path = Path();
    writeSvgPathDataToPath(data, _FlutterPathProxy(path));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = logoSize.width / NasijLogoPaths.viewBoxWidth;
    canvas.save();
    canvas.translate(padding, padding);
    canvas.scale(scale);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final ms = reduceMotion
        ? NasijSplashTiming.totalDurationMs.toDouble()
        : progressMs;

    _drawLetters(canvas, paint, ms);
    _drawDots(canvas, paint, ms);
    if (!reduceMotion) {
      _drawNeedleAndThread(canvas, ms);
    }
    canvas.restore();
  }

  // --- Letter state ---
  double _letterT(_LetterPlan p, double ms) {
    if (reduceMotion) return 1;
    if (ms <= p.startMs) return 0;
    if (ms >= p.startMs + p.durationMs) return 1;
    return (ms - p.startMs) / p.durationMs;
  }

  Offset _letterTranslation(_LetterPlan p, double t) {
    // Nearly still until taut; then smooth curve to final.
    if (t <= NasijSplashTiming.tautT) return p.scatter;
    final pullT =
        ((t - NasijSplashTiming.tautT) / (1.0 - NasijSplashTiming.tautT)).clamp(
          0.0,
          1.0,
        );
    final eased = Curves.easeInOutCubic.transform(pullT);
    // Smooth curve: control point gives visible arc.
    final from = p.scatter;
    const to = Offset.zero;
    final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2 - 18);
    return _quad(from, mid, to, eased);
  }

  double _letterRotation(_LetterPlan p, double t) {
    if (t <= NasijSplashTiming.tautT) return 0;
    final pullT =
        ((t - NasijSplashTiming.tautT) /
                (NasijSplashTiming.settleStartT - NasijSplashTiming.tautT))
            .clamp(0.0, 1.0);
    final settleT =
        ((t - NasijSplashTiming.settleStartT) /
                (1.0 - NasijSplashTiming.settleStartT))
            .clamp(0.0, 1.0);
    final dir = p.scatter.dx >= 0 ? -1.0 : 1.0;
    final tilt = NasijSplashTiming.pullTilt * dir;
    final inTilt = Curves.easeOut.transform(pullT);
    final outTilt = Curves.easeInCubic.transform(settleT);
    return tilt * inTilt * (1 - outTilt);
  }

  Offset _attachWorld(_LetterPlan p, double ms) {
    final t = _letterT(p, ms);
    final trans = _letterTranslation(p, t);
    final rot = _letterRotation(p, t);
    final b = _letterBounds[p.pathIndex];
    final center = b.center;
    final local = p.attachLocal - center;
    final cosR = math.cos(rot);
    final sinR = math.sin(rot);
    final rotated = Offset(
      local.dx * cosR - local.dy * sinR,
      local.dx * sinR + local.dy * cosR,
    );
    return center + rotated + trans;
  }

  void _drawLetters(Canvas canvas, Paint paint, double ms) {
    for (final p in _plans) {
      final t = _letterT(p, ms);
      // Fade in scattered letters at start of needle entrance.
      final appear = reduceMotion
          ? 1.0
          : Curves.easeOut.transform(
              (ms / NasijSplashTiming.needleEntranceEndMs).clamp(0.0, 1.0),
            );
      final opacity = appear;
      final trans = reduceMotion ? Offset.zero : _letterTranslation(p, t);
      final rot = reduceMotion ? 0.0 : _letterRotation(p, t);
      final b = _letterBounds[p.pathIndex];
      final center = b.center;

      canvas.save();
      canvas.translate(center.dx + trans.dx, center.dy + trans.dy);
      canvas.rotate(rot);
      canvas.translate(-center.dx, -center.dy);
      canvas.drawPath(
        _letterPaths[p.pathIndex],
        paint..color = color.withValues(alpha: opacity),
      );
      canvas.restore();
    }
  }

  // --- Dots ---
  void _drawDots(Canvas canvas, Paint paint, double ms) {
    paint.color = color;
    if (reduceMotion || ms >= NasijSplashTiming.dotFlourishEndMs) {
      for (final path in _dotPaths) {
        canvas.drawPath(path, paint);
      }
      return;
    }
    if (ms < NasijSplashTiming.dotEntryStartMs) return;

    final centers = NasijLogoPaths.dotCenters;
    final orbitCenter = Offset(
      centers.map((c) => c.dx).reduce((a, b) => a + b) / centers.length,
      centers.map((c) => c.dy).reduce((a, b) => a + b) / centers.length,
    );

    for (var i = 0; i < _dotPaths.length; i++) {
      final offset = _dotOffset(i, orbitCenter, ms);
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.drawPath(_dotPaths[i], paint);
      canvas.restore();
    }
  }

  Offset _dotOffset(int index, Offset orbitCenter, double ms) {
    const entryStart = NasijSplashTiming.dotEntryStartMs;
    const entryEnd = NasijSplashTiming.dotEntryEndMs;
    const flourishEnd = NasijSplashTiming.dotFlourishEndMs;
    final finalCenter = NasijLogoPaths.dotCenters[index];

    if (ms < entryEnd) {
      final t = Curves.easeOutCubic.transform(
        ((ms - entryStart) / (entryEnd - entryStart)).clamp(0.0, 1.0),
      );
      final from = _entryStartOffset(index, orbitCenter);
      final to = _lineEndOffset(index, orbitCenter);
      return Offset.lerp(from, to, t)! - finalCenter;
    }

    final t = Curves.easeInOutCubic.transform(
      ((ms - entryEnd) / (flourishEnd - entryEnd)).clamp(0.0, 1.0),
    );
    var pos = _flourishOffset(index, orbitCenter, finalCenter, t);

    // Last dot finishing tug: small pull away then settle.
    if (index == 2 && t >= NasijSplashTiming.finishingTugStartT) {
      final tugT =
          ((t - NasijSplashTiming.finishingTugStartT) /
                  (1.0 - NasijSplashTiming.finishingTugStartT))
              .clamp(0.0, 1.0);
      final pull = math.sin(tugT * math.pi) * 3.0;
      final dir = (finalCenter - orbitCenter);
      final d = dir.distance == 0 ? const Offset(1, 0) : dir / dir.distance;
      pos = Offset.lerp(pos, finalCenter + d * pull, 1.0)!;
      final settle = Curves.easeOut.transform(tugT);
      pos = Offset.lerp(
        finalCenter + d * pull * (1 - settle),
        finalCenter,
        settle,
      )!;
    }
    return pos - finalCenter;
  }

  Offset _entryStartOffset(int index, Offset orbitCenter) {
    final rightEdge = NasijLogoPaths.viewBoxWidth + 40.0;
    final baseY = orbitCenter.dy;
    final x =
        rightEdge +
        NasijSplashTiming.dotEntryLead +
        index * NasijSplashTiming.dotEntrySpacing;
    return Offset(x, baseY);
  }

  Offset _lineEndOffset(int index, Offset orbitCenter) {
    final baseY = orbitCenter.dy;
    final startX = orbitCenter.dx - NasijSplashTiming.dotEntrySpacing;
    return Offset(startX + index * NasijSplashTiming.dotEntrySpacing, baseY);
  }

  Offset _flourishOffset(
    int index,
    Offset orbitCenter,
    Offset finalCenter,
    double t,
  ) {
    final linePos = _lineEndOffset(index, orbitCenter);
    if (t <= 0) return linePos;
    if (t >= 1) return finalCenter;

    final finalAngle = math.atan2(
      finalCenter.dy - orbitCenter.dy,
      finalCenter.dx - orbitCenter.dx,
    );
    final startAngle = math.atan2(
      linePos.dy - orbitCenter.dy,
      linePos.dx - orbitCenter.dx,
    );
    final startRadius = (linePos - orbitCenter).distance;
    final finalRadius = (finalCenter - orbitCenter).distance;

    final phase = index * 0.18 * math.sin(math.pi * t);
    final sweep = finalAngle + math.pi * 2 - startAngle;
    final angle = startAngle + sweep * t + phase;
    final radius = startRadius + (finalRadius - startRadius) * t;
    final curved = Offset(
      orbitCenter.dx + math.cos(angle) * radius,
      orbitCenter.dy + math.sin(angle) * radius,
    );

    final settle = ((t - 0.88) / 0.12).clamp(0.0, 1.0);
    return Offset.lerp(
      curved,
      finalCenter,
      Curves.easeOutCubic.transform(settle),
    )!;
  }

  // --- Needle and thread ---
  void _drawNeedleAndThread(Canvas canvas, double ms) {
    if (ms >= NasijSplashTiming.captionStartMs) {
      // After finishing tug, fade needle/thread out quickly.
      final fade =
          1 -
          Curves.easeIn.transform(
            ((ms - NasijSplashTiming.captionStartMs) / 300).clamp(0.0, 1.0),
          );
      if (fade <= 0) return;
      _paintNeedleThread(canvas, ms, fade);
      return;
    }
    if (ms < 0) return;
    _paintNeedleThread(canvas, ms, 1.0);
  }

  void _paintNeedleThread(Canvas canvas, double ms, double opacity) {
    final needlePos = _needlePosition(ms);
    final threadEnd = _threadEndpoint(ms);
    final slack = _threadSlackAmount(ms);

    // Thread
    final threadPaint = Paint()
      ..color = color.withValues(alpha: 0.75 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final ctrl = _threadControl(needlePos, threadEnd, slack, ms);
    final threadPath = Path()
      ..moveTo(needlePos.dx, needlePos.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, threadEnd.dx, threadEnd.dy);
    canvas.drawPath(threadPath, threadPaint);

    // Needle
    _drawNeedle(canvas, needlePos, threadEnd, opacity);
  }

  Offset _needlePosition(double ms) {
    // Entrance: come from upper-right.
    if (ms < NasijSplashTiming.needleEntranceEndMs) {
      final t = Curves.easeOutCubic.transform(
        (ms / NasijSplashTiming.needleEntranceEndMs).clamp(0.0, 1.0),
      );
      final from = Offset(NasijLogoPaths.viewBoxWidth + 60, -60);
      final firstAttach = _attachWorld(_plans[0], 0);
      final to = firstAttach + const Offset(18, -14);
      return Offset.lerp(from, to, t)!;
    }

    // During letter pickups: needle moves to each letter's attachment.
    for (var i = 0; i < _plans.length; i++) {
      final p = _plans[i];
      final end = p.startMs + p.durationMs;
      if (ms >= p.startMs && ms < end) {
        final t = _letterT(p, ms);
        final attach = _attachWorld(p, ms);
        // Reach: move toward attachment; during stitch stay close; during pull lead.
        if (t < NasijSplashTiming.stitchEndT) {
          final reachT = Curves.easeOut.transform(
            (t / NasijSplashTiming.stitchEndT).clamp(0.0, 1.0),
          );
          final prevEnd = i == 0
              ? _attachWorld(_plans[0], 0) + const Offset(18, -14)
              : _needleRestAfterPickup(_plans[i - 1]);
          return Offset.lerp(prevEnd, attach + const Offset(6, -8), reachT)!;
        }
        if (t < NasijSplashTiming.tautT) {
          // Stitch/slack: small hover near attachment.
          final hover = math.sin((t - NasijSplashTiming.stitchEndT) * 30) * 1.2;
          return attach + Offset(4, -6 + hover);
        }
        // Pull: needle leads the letter toward final position.
        final pullT =
            ((t - NasijSplashTiming.tautT) / (1 - NasijSplashTiming.tautT))
                .clamp(0.0, 1.0);
        final lead =
            Offset(10, -10) * (1 - Curves.easeIn.transform(pullT) * 0.5);
        return attach + lead;
      }
    }

    // Dot phase / finishing: hover near last dot.
    if (ms >= NasijSplashTiming.dotEntryStartMs &&
        ms < NasijSplashTiming.captionStartMs) {
      final lastDot = NasijLogoPaths.dotCenters[2];
      final tug = _finishingTug(ms);
      return lastDot + Offset(8, -10 - tug);
    }

    // After last letter, move to dot staging.
    final last = _plans.last;
    final afterLast = (ms - (last.startMs + last.durationMs)).clamp(0.0, 500.0);
    final t = Curves.easeInOut.transform((afterLast / 500).clamp(0.0, 1.0));
    final from = _needleRestAfterPickup(last);
    final to = NasijLogoPaths.dotCenters[0] + const Offset(12, -12);
    return Offset.lerp(from, to, t)!;
  }

  Offset _needleRestAfterPickup(_LetterPlan p) {
    final attach = p.attachLocal; // final position, t=1
    return attach + const Offset(10, -10);
  }

  double _finishingTug(double ms) {
    const start =
        NasijSplashTiming.dotFlourishEndMs -
        (NasijSplashTiming.dotFlourishEndMs - NasijSplashTiming.dotEntryEndMs) *
            (1 - NasijSplashTiming.finishingTugStartT);
    const end = NasijSplashTiming.dotFlourishEndMs;
    if (ms < start || ms > end) return 0;
    final t = ((ms - start) / (end - start)).clamp(0.0, 1.0);
    return math.sin(t * math.pi) * 3.5;
  }

  Offset _threadEndpoint(double ms) {
    // Thread attaches to active letter, or to last settled/dot.
    for (var i = 0; i < _plans.length; i++) {
      final p = _plans[i];
      final end = p.startMs + p.durationMs;
      if (ms < end) {
        return _attachWorld(p, ms);
      }
    }
    // Dot phase: attach to last dot center.
    if (ms < NasijSplashTiming.captionStartMs) {
      final idx = ms < NasijSplashTiming.dotEntryEndMs ? 2 : 2;
      final c = NasijLogoPaths.dotCenters[idx];
      final tug = _finishingTug(ms);
      return c + Offset(0, -tug * 0.3);
    }
    return NasijLogoPaths.dotCenters[2];
  }

  double _threadSlackAmount(double ms) {
    for (final p in _plans) {
      final end = p.startMs + p.durationMs;
      if (ms >= p.startMs && ms < end) {
        final t = _letterT(p, ms);
        if (t < NasijSplashTiming.stitchEndT) return 2.0;
        if (t < NasijSplashTiming.slackEndT) {
          final s =
              ((t - NasijSplashTiming.stitchEndT) /
                      (NasijSplashTiming.slackEndT -
                          NasijSplashTiming.stitchEndT))
                  .clamp(0.0, 1.0);
          return 2.0 +
              NasijSplashTiming.threadSlack * Curves.easeOut.transform(s);
        }
        if (t < NasijSplashTiming.tautT) {
          final s =
              ((t - NasijSplashTiming.slackEndT) /
                      (NasijSplashTiming.tautT - NasijSplashTiming.slackEndT))
                  .clamp(0.0, 1.0);
          return (2.0 + NasijSplashTiming.threadSlack) *
              (1 - Curves.easeIn.transform(s));
        }
        return 1.0; // taut
      }
    }
    return 2.0;
  }

  Offset _threadControl(Offset a, Offset b, double slack, double ms) {
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final d = b - a;
    final len = d.distance;
    if (len < 0.001) return mid;
    final perp = Offset(-d.dy / len, d.dx / len);
    final wave = math.sin(ms * 0.008) * 0.8;
    return mid + perp * (slack + wave);
  }

  void _drawNeedle(Canvas canvas, Offset tip, Offset toward, double opacity) {
    final dir = (tip - toward);
    final len = dir.distance;
    final angle = len < 0.001 ? -math.pi / 4 : math.atan2(dir.dy, dir.dx);
    final back =
        tip +
        Offset(math.cos(angle), math.sin(angle)) *
            NasijSplashTiming.needleLength;

    final needlePaint = Paint()
      ..color = color.withValues(alpha: 0.95 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = NasijSplashTiming.needleThickness
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawLine(tip, back, needlePaint);

    // Needle eye near back
    final eyeCenter =
        tip +
        Offset(math.cos(angle), math.sin(angle)) *
            (NasijSplashTiming.needleLength - 3.5);
    canvas.drawOval(
      Rect.fromCenter(center: eyeCenter, width: 2.2, height: 3.2),
      Paint()
        ..color = color.withValues(alpha: 0.95 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Tip point
    canvas.drawCircle(
      tip,
      0.8,
      Paint()..color = color.withValues(alpha: opacity),
    );
  }

  static Offset _quad(Offset a, Offset b, Offset c, double t) {
    final ab = Offset.lerp(a, b, t)!;
    final bc = Offset.lerp(b, c, t)!;
    return Offset.lerp(ab, bc, t)!;
  }

  @override
  bool shouldRepaint(covariant _NasijLogoPainter oldDelegate) {
    return oldDelegate.progressMs != progressMs ||
        oldDelegate.color != color ||
        oldDelegate.reduceMotion != reduceMotion ||
        oldDelegate.padding != padding ||
        oldDelegate.logoSize != logoSize;
  }
}
