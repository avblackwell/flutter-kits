import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';

/// A glass tube that fills with colored liquid, like a thermometer.
///
/// Pass a null [value] for an indeterminate state, where a bubble drifts
/// along the tube.
class SkeuoProgressBar extends StatefulWidget {
  /// Creates a progress tube.
  const SkeuoProgressBar({
    super.key,
    this.value,
    this.height = 20,
    this.color,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null when indeterminate.
  final double? value;

  /// Height of the tube.
  final double height;

  /// Overrides the theme liquid color.
  final Color? color;

  /// Read by screen readers, for example "Uploading".
  final String? semanticLabel;

  @override
  State<SkeuoProgressBar> createState() => _SkeuoProgressBarState();
}

class _SkeuoProgressBarState extends State<SkeuoProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bubble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SkeuoProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool indeterminate = widget.value == null;
    if (indeterminate && !_bubble.isAnimating) {
      _bubble.repeat(reverse: true);
    } else if (!indeterminate && _bubble.isAnimating) {
      _bubble.stop();
    }
  }

  @override
  void dispose() {
    _bubble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final double? value = widget.value;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value ?? 0),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double v, Widget? _) => CustomPaint(
            painter: _TubePainter(
              theme: theme,
              color: widget.color ?? theme.liquid,
              value: value == null ? null : v,
              bubble: _bubble,
            ),
          ),
        ),
      ),
    );
  }
}

class _TubePainter extends CustomPainter {
  _TubePainter({
    required this.theme,
    required this.color,
    required this.value,
    required this.bubble,
  }) : super(repaint: bubble);

  final SkeuoThemeData theme;
  final Color color;
  final double? value;
  final Animation<double> bubble;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height;
    final RRect tube = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(h / 2),
    );
    final RRect bore = tube.deflate(3);

    // Brass mount around the glass.
    canvas
      ..drawRRect(
        tube.shift(const Offset(0, 1.5)),
        Paint()..color = theme.shadow.withValues(alpha: 0.45),
      )
      ..drawRRect(
        tube,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[theme.brassLight, theme.brassDark],
          ).createShader(tube.outerRect),
      )
      ..drawRRect(
        bore,
        Paint()..color = Color.lerp(theme.paper, theme.shadow, 0.15)!,
      );

    canvas
      ..save()
      ..clipRRect(bore);
    final Rect boreRect = bore.outerRect;
    final double? v = value;
    final Paint liquid = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color.lerp(color, theme.sheen, 0.35)!,
          color,
          Color.lerp(color, theme.shadow, 0.35)!,
        ],
      ).createShader(boreRect);
    if (v != null) {
      final double w = boreRect.width * v;
      if (w > 0) {
        canvas
          ..drawRect(
            Rect.fromLTWH(boreRect.left, boreRect.top, w, boreRect.height),
            liquid,
          )
          // Meniscus.
          ..drawOval(
            Rect.fromCenter(
              center: Offset(boreRect.left + w, boreRect.center.dy),
              width: boreRect.height * 0.5,
              height: boreRect.height,
            ),
            liquid,
          );
      }
    } else {
      final double t = Curves.easeInOut.transform(bubble.value);
      final double bw = boreRect.width * 0.3;
      final double x = boreRect.left + (boreRect.width - bw) * t;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, boreRect.top, bw, boreRect.height),
          Radius.circular(boreRect.height / 2),
        ),
        liquid,
      );
    }
    canvas.restore();
    paintInnerShadow(
      canvas,
      bore,
      color: theme.shadow.withValues(alpha: 0.45),
      blurRadius: 2.5,
    );
    // Glass glare.
    final Rect glare = Rect.fromLTWH(
      boreRect.left + boreRect.height / 2,
      boreRect.top + boreRect.height * 0.15,
      math.max(0, boreRect.width - boreRect.height),
      boreRect.height * 0.25,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(glare, Radius.circular(glare.height)),
      Paint()..color = theme.sheen.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_TubePainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.color != color ||
      oldDelegate.value != value;
}

/// An analog needle gauge behind glass, with a brass bezel.
class SkeuoGauge extends StatelessWidget {
  /// Creates a gauge.
  const SkeuoGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.majorTicks = 5,
    this.minorTicks = 4,
    this.size = 160,
    this.label,
    this.redline,
    this.semanticFormatter,
  }) : assert(min < max);

  /// The reading, clamped between [min] and [max].
  final double value;

  /// Value at the left end of the scale.
  final double min;

  /// Value at the right end of the scale.
  final double max;

  /// Number of numbered intervals on the scale.
  final int majorTicks;

  /// Number of minor ticks between numbers.
  final int minorTicks;

  /// Diameter.
  final double size;

  /// Caption printed on the dial face, such as "PSI". Also read by screen
  /// readers.
  final String? label;

  /// Value from which the scale is printed red; null for none.
  final double? redline;

  /// Formats the reading for screen readers.
  final String Function(double value)? semanticFormatter;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final double v = value.clamp(min, max);
    return Semantics(
      container: true,
      label: label,
      value: semanticFormatter?.call(v) ?? v.toStringAsFixed(0),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: v),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutBack,
        builder: (BuildContext context, double animated, Widget? _) =>
            CustomPaint(
              size: Size.square(size),
              painter: _GaugePainter(
                theme: theme,
                value: animated,
                min: min,
                max: max,
                majorTicks: majorTicks,
                minorTicks: minorTicks,
                label: label,
                redline: redline,
                textDirection: Directionality.of(context),
              ),
            ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.theme,
    required this.value,
    required this.min,
    required this.max,
    required this.majorTicks,
    required this.minorTicks,
    required this.label,
    required this.redline,
    required this.textDirection,
  });

  final SkeuoThemeData theme;
  final double value;
  final double min;
  final double max;
  final int majorTicks;
  final int minorTicks;
  final String? label;
  final double? redline;
  final TextDirection textDirection;

  static const double _start = math.pi * 0.8;
  static const double _sweep = math.pi * 1.4;

  double _angle(double v) => _start + _sweep * ((v - min) / (max - min));

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
    )..layout();
    tp
      ..paint(canvas, center - Offset(tp.width / 2, tp.height / 2))
      ..dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect outer = Rect.fromCircle(center: c, radius: r);

    // Bezel.
    canvas
      ..drawCircle(
        c.translate(0, r * 0.04),
        r,
        Paint()
          ..color = theme.shadow.withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = SweepGradient(
            colors: <Color>[
              theme.brassLight,
              theme.brassDark,
              theme.brassLight,
              theme.brassDark,
              theme.brassLight,
            ],
          ).createShader(outer),
      );
    final double fr = r * 0.86;
    final RRect face = RRect.fromRectAndRadius(
      Rect.fromCircle(center: c, radius: fr),
      Radius.circular(fr),
    );
    canvas.drawRRect(face, Paint()..color = theme.paper);
    paintInnerShadow(
      canvas,
      face,
      color: theme.shadow.withValues(alpha: 0.55),
      blurRadius: r * 0.06,
      offset: Offset(0, r * 0.03),
    );

    // Red zone.
    final double? red = redline;
    if (red != null && red < max) {
      final double a0 = _angle(math.max(red, min));
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: fr * 0.84),
        a0,
        _angle(max) - a0,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = fr * 0.08
          ..color = theme.paperMargin,
      );
    }

    // Scale.
    final Paint tick = Paint()
      ..color = theme.ink
      ..strokeCap = StrokeCap.butt;
    final int total = majorTicks * (minorTicks + 1);
    final TextStyle numberStyle = theme.captionStyle.copyWith(
      color: theme.ink,
      fontSize: math.max(8, r * 0.13),
      fontWeight: FontWeight.w700,
    );
    for (int i = 0; i <= total; i++) {
      final bool major = i % (minorTicks + 1) == 0;
      final double v = min + (max - min) * i / total;
      final double a = _angle(v);
      tick.strokeWidth = major ? 2 : 1;
      canvas.drawLine(
        c + Offset.fromDirection(a, fr * (major ? 0.72 : 0.78)),
        c + Offset.fromDirection(a, fr * 0.88),
        tick,
      );
      if (major) {
        _text(
          canvas,
          v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1),
          c + Offset.fromDirection(a, fr * 0.56),
          numberStyle,
        );
      }
    }
    final String? caption = label;
    if (caption != null) {
      _text(
        canvas,
        caption.toUpperCase(),
        c.translate(0, fr * 0.45),
        theme.labelStyle.copyWith(
          color: theme.inkMuted,
          fontSize: math.max(8, r * 0.11),
        ),
      );
    }

    // Needle.
    final double a = _angle(value.clamp(min - (max - min) * 0.02, max));
    final Offset tip = c + Offset.fromDirection(a, fr * 0.82);
    final Offset tail = c - Offset.fromDirection(a, fr * 0.18);
    final Offset n = Offset.fromDirection(a + math.pi / 2, r * 0.03);
    final Path needle = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((tail + n).dx, (tail + n).dy)
      ..lineTo((tail - n).dx, (tail - n).dy)
      ..close();
    canvas
      ..drawPath(
        needle.shift(Offset(r * 0.02, r * 0.04)),
        Paint()
          ..color = theme.shadow.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.02),
      )
      ..drawPath(needle, Paint()..color = theme.liquid)
      ..drawCircle(
        c,
        r * 0.08,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: <Color>[theme.brassLight, theme.brassDark],
          ).createShader(Rect.fromCircle(center: c, radius: r * 0.08)),
      );

    // Glass glare.
    canvas
      ..save()
      ..clipRRect(face)
      ..drawOval(
        Rect.fromLTWH(c.dx - fr * 0.9, c.dy - fr * 1.05, fr * 1.6, fr * 1.0),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              theme.sheen.withValues(alpha: 0.35),
              theme.sheen.withValues(alpha: 0),
            ],
          ).createShader(outer),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.value != value ||
      oldDelegate.min != min ||
      oldDelegate.max != max ||
      oldDelegate.majorTicks != majorTicks ||
      oldDelegate.minorTicks != minorTicks ||
      oldDelegate.label != label ||
      oldDelegate.redline != redline ||
      oldDelegate.textDirection != textDirection;
}
