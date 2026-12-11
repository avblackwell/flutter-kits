import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';

/// Text that occasionally glitches: color-split ghosts jump sideways and
/// slices of the glyphs shift for a few frames.
///
/// The effect is purely visual. Screen readers get [text] once, and the
/// glitch never runs when the platform asks to reduce motion or when
/// [animate] is false.
class CyberGlitchText extends StatefulWidget {
  /// Creates glitching text.
  const CyberGlitchText(
    this.text, {
    super.key,
    this.style,
    this.animate = true,
    this.intensity = 1,
  });

  /// The text.
  final String text;

  /// Overrides the default heading style.
  final TextStyle? style;

  /// Whether to play the glitch bursts.
  final bool animate;

  /// Scales the ghost offset; 0 disables the split.
  final double intensity;

  @override
  State<CyberGlitchText> createState() => _CyberGlitchTextState();
}

class _CyberGlitchTextState extends State<CyberGlitchText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  final math.Random _random = math.Random(7);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CyberGlitchText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final CyberThemeData theme = CyberTheme.of(context);
    _controller.duration = theme.glitchInterval;
    final bool run = widget.animate && !CyberMotion.reduceMotion(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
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
    final TextStyle style = theme
        .labelStyle(size: 28, weight: FontWeight.w800, color: theme.onSurface)
        .merge(widget.style);

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          // Glitch is "on" during the last 8% of each cycle.
          final double v = _controller.value;
          final bool burst = v > 0.92;
          final double dx = burst
              ? (_random.nextDouble() * 2 - 1) * 4 * widget.intensity
              : 0;
          final double slice = burst ? _random.nextDouble() : -1;
          Widget layer(Color color, Offset offset) => Transform.translate(
            offset: offset,
            child: Text(widget.text, style: style.copyWith(color: color)),
          );
          return Stack(
            children: <Widget>[
              if (widget.intensity > 0) ...<Widget>[
                layer(
                  theme.secondary.withValues(alpha: 0.8),
                  Offset(-1.5 * widget.intensity + dx, 0),
                ),
                layer(
                  theme.primary.withValues(alpha: 0.8),
                  Offset(1.5 * widget.intensity - dx, 0),
                ),
              ],
              Text(widget.text, style: style),
              if (slice >= 0)
                ClipRect(
                  clipper: _SliceClipper(slice),
                  child: Transform.translate(
                    offset: Offset(dx * 2, 0),
                    child: Text(
                      widget.text,
                      style: style.copyWith(color: theme.accent),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SliceClipper extends CustomClipper<Rect> {
  const _SliceClipper(this.at);

  final double at;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, size.height * at * 0.8, size.width, size.height * 0.18);

  @override
  bool shouldReclip(_SliceClipper old) => old.at != at;
}

/// Overlays CRT-style scanlines and a slow scan sweep on top of [child].
///
/// Purely decorative and excluded from hit testing. The sweep stops when
/// motion is reduced or [sweep] is false.
class CyberScanlines extends StatefulWidget {
  /// Creates a scanline overlay.
  const CyberScanlines({
    super.key,
    required this.child,
    this.spacing = 3,
    this.opacity = 0.12,
    this.sweep = true,
  });

  /// Content under the scanlines.
  final Widget child;

  /// Distance between lines.
  final double spacing;

  /// Line opacity.
  final double opacity;

  /// Whether to animate a bright band moving down.
  final bool sweep;

  @override
  State<CyberScanlines> createState() => _CyberScanlinesState();
}

class _CyberScanlinesState extends State<CyberScanlines>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CyberScanlines oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool run = widget.sweep && !CyberMotion.reduceMotion(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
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
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ScanPainter(
                    spacing: widget.spacing,
                    opacity: widget.opacity,
                    color: theme.primary,
                    animation: _controller,
                    sweep: _controller.isAnimating,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter({
    required this.spacing,
    required this.opacity,
    required this.color,
    required this.animation,
    required this.sweep,
  }) : super(repaint: animation);

  final double spacing;
  final double opacity;
  final Color color;
  final Animation<double> animation;
  final bool sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: opacity * 2)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    if (sweep) {
      final double y = animation.value * (size.height + 120) - 60;
      final Rect band = Rect.fromLTWH(0, y - 60, size.width, 120);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              color.withValues(alpha: 0),
              color.withValues(alpha: opacity * 0.6),
              color.withValues(alpha: 0),
            ],
          ).createShader(band),
      );
    }
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.spacing != spacing ||
      old.opacity != opacity ||
      old.color != color ||
      old.sweep != sweep;
}

/// A faint perspective-free grid backdrop with a soft vignette.
class CyberGridBackground extends StatelessWidget {
  /// Creates a grid backdrop behind [child].
  const CyberGridBackground({super.key, this.child, this.cell = 32});

  /// Foreground content.
  final Widget? child;

  /// Grid cell size.
  final double cell;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    return CustomPaint(
      painter: _GridPainter(
        cell: cell,
        line: theme.gridLine,
        background: theme.background,
      ),
      child: child,
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.cell,
    required this.line,
    required this.background,
  });

  final double cell;
  final Color line;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final Paint p = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    final Rect r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: <Color>[
            background.withValues(alpha: 0),
            background.withValues(alpha: 0.85),
          ],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.cell != cell || old.line != line || old.background != background;
}

/// A small status chip, such as "ONLINE" or "LVL 3".
class CyberTag extends StatelessWidget {
  /// Creates a tag.
  const CyberTag(
    this.label, {
    super.key,
    this.tone = CyberTone.primary,
    this.filled = false,
  });

  /// Tag text, shown in upper case.
  final String label;

  /// Color role.
  final CyberTone tone;

  /// Whether to fill with the tone color.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = tone.resolve(theme);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: filled ? color : color.withValues(alpha: 0.1),
        shape: ChamferBorder(
          side: BorderSide(color: color),
          cut: 5,
          corners: ChamferCorners.diagonal,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label.toUpperCase(),
          style: theme.labelStyle(
            size: 10,
            color: filled ? theme.onPrimary : color,
          ),
        ),
      ),
    );
  }
}

/// A labelled numeric readout: small caption above a large glowing value,
/// with an optional unit and trend line.
class CyberReadout extends StatelessWidget {
  /// Creates a readout.
  const CyberReadout({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.tone = CyberTone.primary,
  });

  /// Caption, such as "Heart rate".
  final String label;

  /// Formatted value, such as "92".
  final String value;

  /// Optional unit, such as "BPM".
  final String? unit;

  /// Optional line under the value, such as "+4 since last scan".
  final String? caption;

  /// Value color role.
  final CyberTone tone;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = tone.resolve(theme);
    return Semantics(
      container: true,
      label: label,
      value: unit == null ? value : '$value $unit',
      hint: caption,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: theme.labelStyle(size: 10, color: theme.onSurfaceMuted),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                value,
                style: theme
                    .labelStyle(size: 30, weight: FontWeight.w700, color: color)
                    .copyWith(
                      letterSpacing: 1,
                      shadows: <Shadow>[
                        Shadow(
                          color: color.withValues(alpha: theme.glowOpacity),
                          blurRadius: theme.glowBlur,
                        ),
                      ],
                    ),
              ),
              if (unit != null) ...<Widget>[
                const SizedBox(width: 6),
                Text(
                  unit!.toUpperCase(),
                  style: theme.labelStyle(size: 11, color: color),
                ),
              ],
            ],
          ),
          if (caption != null)
            Text(
              caption!,
              style: theme.labelStyle(
                size: 10,
                weight: FontWeight.w400,
                color: theme.onSurfaceMuted,
              ),
            ),
        ],
      ),
    );
  }
}

/// A horizontal rule with an optional centered label and end ticks.
class CyberDivider extends StatelessWidget {
  /// Creates a divider.
  const CyberDivider({super.key, this.label, this.tone = CyberTone.primary});

  /// Optional label in the middle of the line.
  final String? label;

  /// Line color role.
  final CyberTone tone;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = tone.resolve(theme).withValues(alpha: 0.6);
    Widget line() => Expanded(child: Container(height: 1, color: color));
    Widget tick() => Container(width: 2, height: 8, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          tick(),
          line(),
          if (label != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                '// ${label!.toUpperCase()}',
                style: theme.labelStyle(size: 10, color: color),
              ),
            ),
          if (label != null) line(),
          tick(),
        ],
      ),
    );
  }
}
