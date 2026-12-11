import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/cyber_motion.dart';
import '../theme/cyber_theme.dart';

/// A segmented linear progress bar.
///
/// Pass a [value] from 0 to 1 for determinate progress, or null for an
/// indeterminate sweep. The sweep stops and shows a static pattern when the
/// platform asks to reduce motion.
class CyberProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const CyberProgressBar({
    super.key,
    this.value,
    this.segments = 24,
    this.height = 12,
    this.tone = CyberTone.primary,
    this.label,
    this.showPercent = true,
  }) : assert(value == null || (value >= 0 && value <= 1)),
       assert(segments > 1);

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// Number of blocks.
  final int segments;

  /// Bar height.
  final double height;

  /// Color role of lit blocks.
  final CyberTone tone;

  /// Optional caption above the bar, also used as the semantic label.
  final String? label;

  /// Whether to show the percentage next to the label.
  final bool showPercent;

  @override
  State<CyberProgressBar> createState() => _CyberProgressBarState();
}

class _CyberProgressBarState extends State<CyberProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CyberProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool animate =
        widget.value == null && !CyberMotion.reduceMotion(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = widget.tone.resolve(theme);
    final double? v = widget.value;
    final String? percent = v == null ? null : '${(v * 100).round()}%';

    final Widget bar = RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _BarPainter(
            value: v,
            segments: widget.segments,
            color: color,
            off: theme.onSurfaceMuted.withValues(alpha: 0.16),
            animation: _controller,
            directionRtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );

    return Semantics(
      label: widget.label,
      value: percent,
      liveRegion: false,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.label != null || (widget.showPercent && percent != null))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  if (widget.label != null)
                    Expanded(
                      child: Text(
                        widget.label!.toUpperCase(),
                        style: theme.labelStyle(
                          size: 11,
                          color: theme.onSurfaceMuted,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (widget.showPercent)
                    Text(
                      percent ?? 'SCANNING',
                      style: theme.labelStyle(size: 11, color: color),
                    ),
                ],
              ),
            ),
          bar,
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.value,
    required this.segments,
    required this.color,
    required this.off,
    required this.animation,
    required this.directionRtl,
  }) : super(repaint: animation);

  final double? value;
  final int segments;
  final Color color;
  final Color off;
  final Animation<double> animation;
  final bool directionRtl;

  @override
  void paint(Canvas canvas, Size size) {
    const double gap = 3;
    final double w = (size.width - gap * (segments - 1)) / segments;
    final Paint offPaint = Paint()..color = off;
    final double lit = (value ?? 0) * segments;
    final double head = animation.value * (segments + 6) - 3;
    for (int i = 0; i < segments; i++) {
      final int slot = directionRtl ? segments - 1 - i : i;
      final double x = slot * (w + gap);
      final Rect r = Rect.fromLTWH(x, 0, w, size.height);
      final Path p = Path()
        ..moveTo(r.left + 3, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right - 3, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close();
      double alpha;
      if (value != null) {
        alpha = (lit - i).clamp(0, 1).toDouble();
      } else if (animation.isAnimating || animation.value != 0) {
        final double d = (i - head).abs();
        alpha = math.max(0, 1 - d / 3);
      } else {
        // Static pattern when motion is reduced.
        alpha = i.isEven ? 0.6 : 0;
      }
      canvas.drawPath(p, offPaint);
      if (alpha > 0) {
        canvas.drawPath(p, Paint()..color = color.withValues(alpha: alpha));
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.segments != segments ||
      old.color != color ||
      old.off != off ||
      old.directionRtl != directionRtl;
}

/// A circular HUD gauge made of tick segments, with the value in the middle.
///
/// Null [value] rotates an arc indefinitely, or holds still when motion is
/// reduced.
class CyberRing extends StatefulWidget {
  /// Creates a ring gauge.
  const CyberRing({
    super.key,
    this.value,
    this.size = 96,
    this.tone = CyberTone.primary,
    this.label,
    this.center,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// Diameter.
  final double size;

  /// Color role.
  final CyberTone tone;

  /// Semantic label, also shown under the number.
  final String? label;

  /// Replaces the default percentage text in the middle.
  final Widget? center;

  @override
  State<CyberRing> createState() => _CyberRingState();
}

class _CyberRingState extends State<CyberRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CyberRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool animate =
        widget.value == null && !CyberMotion.reduceMotion(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = widget.tone.resolve(theme);
    final String? percent = widget.value == null
        ? null
        : '${(widget.value! * 100).round()}';
    return Semantics(
      label: widget.label,
      value: percent == null ? null : '$percent%',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _RingPainter(
            value: widget.value,
            color: color,
            off: theme.onSurfaceMuted.withValues(alpha: 0.18),
            inner: theme.gridLine,
            animation: _controller,
          ),
          child: Center(
            child:
                widget.center ??
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      percent ?? '--',
                      style: theme.labelStyle(
                        size: widget.size * 0.24,
                        color: color,
                        weight: FontWeight.w700,
                      ),
                    ),
                    if (widget.label != null)
                      Text(
                        widget.label!.toUpperCase(),
                        style: theme.labelStyle(
                          size: math.max(8, widget.size * 0.09),
                          color: theme.onSurfaceMuted,
                        ),
                      ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.off,
    required this.inner,
    required this.animation,
  }) : super(repaint: animation);

  final double? value;
  final Color color;
  final Color off;
  final Color inner;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    const int ticks = 40;
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint tick = Paint()
      ..strokeWidth = math.max(2, r * 0.06)
      ..strokeCap = StrokeCap.butt;
    final double rotation = animation.value * ticks;
    for (int i = 0; i < ticks; i++) {
      final double a = -math.pi / 2 + i / ticks * math.pi * 2;
      final Offset dir = Offset(math.cos(a), math.sin(a));
      bool on;
      if (value != null) {
        on = i < (value! * ticks).round();
      } else {
        on = ((i - rotation) % ticks + ticks) % ticks < ticks / 4;
      }
      tick.color = on ? color : off;
      canvas.drawLine(c + dir * (r * 0.78), c + dir * (r * 0.98), tick);
    }
    canvas.drawCircle(
      c,
      r * 0.68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = inner,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.off != off;
}
