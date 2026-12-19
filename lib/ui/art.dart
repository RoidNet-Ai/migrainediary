import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';

import 'theme.dart';

/// Artwork drawn by code, in this app's own language: an aura of rings around a
/// point of pain, and the jagged line of an attack. No images, no stock, and
/// nothing that has to be downloaded.
class AuraPainter extends CustomPainter {
  AuraPainter({
    required this.progress,
    required this.accent,
    required this.onSurface,
    this.rings = 5,
    this.intensity = 1.0,
    this.showPoint = true,
    this.center = const Offset(0.78, 0.42),
  });

  /// 0 to 1: how far the record has come, which the rings quietly echo.
  final double progress;
  final Color accent;
  final Color onSurface;
  final int rings;
  final double intensity;

  /// The dot marks the point of pain. It is off when the artwork sits behind
  /// controls, where a dot on a progress bar reads as a knob.
  final bool showPoint;

  /// Where the rings sit, as a fraction of the box. The hero puts them in the
  /// corner the text does not use.
  final Offset center;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * center.dx, size.height * center.dy);
    final maxR = size.shortestSide * 0.95;
    for (var i = rings; i >= 1; i--) {
      final t = i / rings;
      final radius = maxR * t;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 + (1 - t) * 1.4
        ..color = Color.lerp(onSurface, accent, 1 - t)!
            .withValues(alpha: (0.05 + 0.10 * (1 - t)) * intensity);
      canvas.drawCircle(c, radius, paint);
    }

    // The attack curve: a baseline that breaks into a jagged peak and settles.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withValues(alpha: 0.38 * intensity);
    final w = size.width;
    final h = size.height;
    final path = Path()..moveTo(0, h * 0.80);
    const steps = 40;
    for (var i = 0; i <= steps; i++) {
      final x = w * i / steps;
      final u = i / steps;
      final spike = math.exp(-math.pow((u - 0.62) * 9, 2).toDouble());
      final y = h * 0.80 - spike * h * 0.34 - math.sin(u * math.pi * 3) * h * 0.02;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, line);

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accent.withValues(alpha: 0.10 * intensity),
          accent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final area = Path.from(path)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(area, fill);

    if (showPoint) {
      canvas.drawCircle(
        c,
        size.shortestSide * 0.055,
        Paint()..color = accent.withValues(alpha: 0.85),
      );
      canvas.drawCircle(
        c,
        size.shortestSide * 0.11,
        Paint()..color = accent.withValues(alpha: 0.16),
      );
    }
  }

  @override
  bool shouldRepaint(AuraPainter old) =>
      old.progress != progress ||
      old.accent != accent ||
      old.onSurface != onSurface ||
      old.intensity != intensity ||
      old.showPoint != showPoint ||
      old.center != center;
}

/// The severity dial: a filled arc that answers "how bad is it" without a
/// number being read first.
class SeverityDial extends StatelessWidget {
  const SeverityDial({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.caption,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final size = math.min(box.maxWidth, 220.0);
        return Column(
          children: [
            SizedBox(
              width: size,
              height: size,
              child: GestureDetector(
                onPanUpdate: (d) => _update(d.localPosition, size),
                onTapDown: (d) => _update(d.localPosition, size),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The arc springs to the new step instead of jumping, so a
                    // drag feels connected to the dial. The number lands at
                    // once: a number that lags its own dial reads as a bug.
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: value.toDouble()),
                      duration: Motion.of(context, Motion.medium),
                      curve: Curves.easeOutBack,
                      builder: (context, v, _) => CustomPaint(
                        size: Size(size, size),
                        painter: _DialPainter(
                          value: v.clamp(0, 10),
                          track: scheme.surfaceContainerHighest,
                          fill: scheme.primary,
                          accent: accentCoral,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey(value),
                          tween: Tween(begin: 1.08, end: 1),
                          duration: Motion.of(
                              context, const Duration(milliseconds: 160)),
                          curve: Curves.easeOutCubic,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: Text('$value', style: text.displayLarge),
                        ),
                        Text('/ 10',
                            textDirection: TextDirection.ltr,
                            style: text.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gap.s),
            Text(label, style: text.titleMedium),
            const SizedBox(height: Gap.xs),
            Text(caption, style: text.bodySmall, textAlign: TextAlign.center),
          ],
        );
      },
    );
  }

  void _update(Offset local, double size) {
    final center = Offset(size / 2, size / 2);
    final v = local - center;
    // Angle from the top, clockwise.
    var angle = math.atan2(v.dy, v.dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;
    final fraction = angle / (2 * math.pi);
    onChanged((1 + fraction * 9).round().clamp(1, 10));
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.value,
    required this.track,
    required this.fill,
    required this.accent,
  });

  final double value;
  final Color track;
  final Color fill;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = size.width * 0.075;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );

    final sweep = 2 * math.pi * (value / 10);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );

    // Ticks at every step, so the scale is legible without the number.
    for (var i = 0; i <= 10; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / 10;
      final inner = radius - stroke * 0.95;
      final outer = radius - stroke * 0.35;
      canvas.drawLine(
        center + Offset(math.cos(a) * inner, math.sin(a) * inner),
        center + Offset(math.cos(a) * outer, math.sin(a) * outer),
        Paint()
          ..strokeWidth = 1.5
          ..color = i <= value.round() ? fill.withValues(alpha: 0.55) : track,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.value != value || old.fill != fill || old.accent != accent;
}

/// Attacks per week, drawn as bars, so the shape of the month is visible at a
/// glance in the report.
class WeekBars extends StatelessWidget {
  const WeekBars({
    super.key,
    required this.counts,
    required this.maxValue,
    required this.caption,
  });

  final List<int> counts;
  final int maxValue;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 84,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < counts.length; i++) ...[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${counts[i]}', style: text.labelMedium),
                      const SizedBox(height: Gap.xs),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 6 +
                            (maxValue == 0 ? 0 : 48 * counts[i] / maxValue),
                        decoration: BoxDecoration(
                          color: counts[i] == 0
                              ? scheme.surfaceContainerHighest
                              : counts[i] == maxValue
                                  ? accentCoral
                                  : scheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != counts.length - 1) const SizedBox(width: Gap.s),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gap.s),
        Text(caption, style: text.bodySmall),
      ],
    );
  }
}

/// The app's own mark, drawn rather than shipped as a bitmap: a navy disc with
/// a coral arc over it. It is the same shape as the launcher icon, so a screen
/// that carries it looks like the same app as the one on the home screen.
class AppMark extends StatelessWidget {
  /// Static by default: a mark on a settings page is identity, not motion. It
  /// only breathes where it is the point of the screen.
  const AppMark({super.key, this.size = 64, this.animate = false});

  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mark = CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(disc: scheme.primary, arc: accentCoral),
    );
    if (!animate) return mark;
    return BreathingRings(period: const Duration(seconds: 7), child: mark);
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.disc, required this.arc});

  final Color disc;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = disc);
    // An aura: one open arc over the point, the same shape the home hero and
    // the launcher icon use. Two arcs, the inner one shorter, so it reads as a
    // wave leaving a point rather than a smile.
    final paint = Paint()
      ..color = arc
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.1
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.66),
      -2.85,
      1.75,
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.4),
      -2.7,
      1.3,
      false,
      paint..strokeWidth = size.width * 0.085,
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy + r * 0.1),
      size.width * 0.085,
      Paint()..color = arc,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.disc != disc || old.arc != arc;
}

/// The MIDAS bands as one bar, with the score marked on it. The bands are the
/// published ones, so a person can see where their number falls without the app
/// telling them what it means.
class BandScale extends StatelessWidget {
  const BandScale({super.key, required this.score, required this.labelFor});

  final int score;

  /// Returns the short label for a band index 0 to 3.
  final String Function(int) labelFor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Bands are 0-5, 6-10, 11-20 and 21+. The bar is drawn on a 0 to 30 scale
    // with the last band open-ended, so the marker never sits at the far edge.
    const bounds = [5.0, 10.0, 20.0, 30.0];
    final fraction = (score / 30).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return SizedBox(
              height: 44,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Row(
                      children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                            flex: (bounds[i] - (i == 0 ? 0 : bounds[i - 1]))
                                .round(),
                            child: Container(
                              height: 10,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: (i == 3 ? accentCoral : scheme.primary)
                                    .withValues(alpha: 0.18 + 0.14 * i),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: (w * fraction - 2).clamp(0.0, w - 4),
                    bottom: 10,
                    child: Column(
                      children: [
                        Container(
                          width: 4,
                          height: 22,
                          decoration: BoxDecoration(
                            color: scheme.onSurface,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Text(
                  labelFor(i),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
