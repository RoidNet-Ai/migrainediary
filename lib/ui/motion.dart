import 'package:flutter/material.dart';

/// Motion with an off switch.
///
/// A health app that ignores the system "remove animations" setting is a health
/// app that hurts some of its users: vestibular sensitivity is common with
/// migraine. Every animated value in the app goes through here, so one setting
/// turns all of it into a cut, and nothing loops while the app is backgrounded.
class Motion {
  const Motion._();

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// A duration, or nothing when the person asked for no motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 480);
}

/// Runs an animation only while the app is in the foreground.
mixin ForegroundTicker<T extends StatefulWidget> on State<T> {
  AnimationController? _controller;
  AppLifecycleListener? _lifecycle;

  /// Call from initState with the controller that should pause.
  void bindForeground(AnimationController controller) {
    _controller = controller;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final c = _controller;
        if (c == null) return;
        if (state == AppLifecycleState.resumed) {
          if (!c.isAnimating && !Motion.reduced(context)) {
            c.repeat(reverse: true);
          }
        } else {
          // Backgrounded: stop. Nothing loops where nobody can see it, and a
          // paused ticker costs nothing.
          c.stop();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }
}

/// The breathing aura: slow, small, and it stops when nobody is looking.
class BreathingRings extends StatefulWidget {
  const BreathingRings({
    super.key,
    required this.child,
    this.period = const Duration(seconds: 5),
  });

  final Widget child;
  final Duration period;

  @override
  State<BreathingRings> createState() => _BreathingRingsState();
}

class _BreathingRingsState extends State<BreathingRings>
    with SingleTickerProviderStateMixin, ForegroundTicker {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  late final Animation<double> _breath = CurvedAnimation(
    parent: _c,
    curve: Curves.easeInOutSine,
  );

  @override
  void initState() {
    super.initState();
    bindForeground(_c);
    // The loop is decided in didChangeDependencies, where MediaQuery is legal.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
      // A controller started during the first build can be left with a muted
      // ticker; starting again once the frame is up makes the loop reliable.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !Motion.reduced(context) && !_c.isAnimating) {
          _c.repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _breath,
      builder: (context, child) {
        // A breath is 3% of scale, not a throb.
        final t = _breath.value;
        return Transform.scale(
          scale: 0.985 + 0.03 * t,
          child: Opacity(opacity: 0.85 + 0.15 * t, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// A number that counts to its new value instead of jumping.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.builder,
    this.duration = Motion.slow,
  });

  final double value;
  final Widget Function(BuildContext, double) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final d = Motion.of(context, duration);
    if (d == Duration.zero) return builder(context, value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: d,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => builder(context, v),
    );
  }
}

/// The earned moment: a check that draws itself once, then leaves.
class SaveFlash extends StatefulWidget {
  const SaveFlash({super.key, required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<SaveFlash> createState() => _SaveFlashState();
}

class _SaveFlashState extends State<SaveFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (Motion.reduced(context)) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final inScale = Curves.easeOutBack.transform((t / 0.4).clamp(0.0, 1.0));
        final outOpacity = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3);
        return IgnorePointer(
          child: Opacity(
            opacity: outOpacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.6 + 0.4 * inScale,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: const Size(26, 26),
                      painter: _CheckPainter(
                        progress: Curves.easeOut.transform((t / 0.5).clamp(0, 1)),
                        color: scheme.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(widget.message,
                        style: TextStyle(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final a = Offset(size.width * 0.16, size.height * 0.55);
    final b = Offset(size.width * 0.42, size.height * 0.78);
    final c = Offset(size.width * 0.86, size.height * 0.22);
    final path = Path()..moveTo(a.dx, a.dy);
    final firstLeg = 0.45;
    if (progress <= firstLeg) {
      final t = progress / firstLeg;
      path.lineTo(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);
    } else {
      path.lineTo(b.dx, b.dy);
      final t = (progress - firstLeg) / (1 - firstLeg);
      path.lineTo(b.dx + (c.dx - b.dx) * t, b.dy + (c.dy - b.dy) * t);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

/// A control that answers the finger before anything else happens.
///
/// The press shrinks it by four percent, which is enough to feel like the app
/// heard the tap and small enough to read as weight rather than bounce. It is a
/// transform on the compositor, so it costs nothing to scroll past, and under
/// reduce-motion it does not move at all.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
  });

  final Widget child;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _set(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    // Reduce-motion means no movement, not a faster movement: the control is
    // the control and nothing about it changes under the finger.
    if (Motion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
