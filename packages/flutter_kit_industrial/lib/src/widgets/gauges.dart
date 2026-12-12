import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/process_limits.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

String _semanticValue(double? v, int digits, String? unit, LimitState s) {
  final String base = v == null || !v.isFinite
      ? 'no data'
      : '${v.toStringAsFixed(digits)}${unit == null ? '' : ' $unit'}';
  return s.isAbnormal ? '$base, ${s.name} limit' : base;
}

String _tickLabel(double v, {bool thousands = false}) {
  if (thousands) {
    final double k = v / 1000;
    return '${k == k.roundToDouble() ? k.toStringAsFixed(0) : k.toStringAsFixed(1)}k';
  }
  return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

/// A round dial gauge with a sweeping needle, engraved scale, colored limit
/// bands and a digital readout.
///
/// Limit bands are drawn in the warning and alarm colors; the readout picks
/// up the limit color and a text tag (for example `HI`) when the value is
/// outside its limits. The needle animates to new values and is clamped
/// to the dial, while the readout always shows the true value.
class RadialGauge extends StatelessWidget {
  /// Creates a radial gauge.
  const RadialGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.limits = ProcessLimits.none,
    this.setpoint,
    this.label,
    this.unit,
    this.fractionDigits = 1,
    this.majorTicks = 5,
    this.minorTicks = 4,
    this.sweepDegrees = 270,
    this.size = 200,
    this.showReadout = true,
    this.animationDuration = const Duration(milliseconds: 400),
  }) : assert(min < max);

  /// Current value. Null means no data (bad quality); the needle parks at
  /// [min] and the readout shows dashes.
  final double? value;

  /// Scale minimum.
  final double min;

  /// Scale maximum.
  final double max;

  /// Limits to draw as bands and to evaluate [value] against.
  final ProcessLimits limits;

  /// Optional setpoint, drawn as a triangular marker.
  final double? setpoint;

  /// Tag or name shown on the dial face, for example "PT-101".
  final String? label;

  /// Engineering unit, for example "bar".
  final String? unit;

  /// Decimals in the readout.
  final int fractionDigits;

  /// Number of labelled intervals.
  final int majorTicks;

  /// Unlabelled ticks between labelled ones.
  final int minorTicks;

  /// Total dial sweep in degrees.
  final double sweepDegrees;

  /// Diameter.
  final double size;

  /// Whether to show the digital readout under the hub.
  final bool showReadout;

  /// Needle animation duration. Ignored when reduced motion is requested.
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final LimitState state = value == null
        ? LimitState.normal
        : limits.evaluate(value!);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double target = (value ?? min).clamp(min, max);
    return Semantics(
      label: label ?? 'Gauge',
      value: _semanticValue(value, fractionDigits, unit, state),
      readOnly: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: target),
            duration: reduceMotion ? Duration.zero : animationDuration,
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double needle, _) => CustomPaint(
              size: Size.square(size),
              painter: _RadialGaugePainter(
                theme: t,
                needle: needle,
                value: value,
                min: min,
                max: max,
                limits: limits,
                setpoint: setpoint,
                label: label,
                unit: unit,
                fractionDigits: fractionDigits,
                majorTicks: majorTicks,
                minorTicks: minorTicks,
                sweep: sweepDegrees * math.pi / 180,
                state: state,
                showReadout: showReadout,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  _RadialGaugePainter({
    required this.theme,
    required this.needle,
    required this.value,
    required this.min,
    required this.max,
    required this.limits,
    required this.setpoint,
    required this.label,
    required this.unit,
    required this.fractionDigits,
    required this.majorTicks,
    required this.minorTicks,
    required this.sweep,
    required this.state,
    required this.showReadout,
  });

  final IndustrialThemeData theme;
  final double needle;
  final double? value;
  final double min;
  final double max;
  final ProcessLimits limits;
  final double? setpoint;
  final String? label;
  final String? unit;
  final int fractionDigits;
  final int majorTicks;
  final int minorTicks;
  final double sweep;
  final LimitState state;
  final bool showReadout;

  double get _start => math.pi / 2 + (2 * math.pi - sweep) / 2;
  double _angle(double v) =>
      _start + sweep * ((v.clamp(min, max) - min) / (max - min));

  void _text(Canvas canvas, String s, TextStyle style, Offset center) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final IndustrialThemeData t = theme;
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect outer = Rect.fromCircle(center: c, radius: r);

    // Bezel ring and face.
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[t.edgeLight, t.fastener, t.edgeDark],
          ).createShader(outer),
      )
      ..drawCircle(c, r * 0.93, Paint()..color = t.edgeDark)
      ..drawCircle(
        c,
        r * 0.91,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              t.panelSunken,
              Color.lerp(t.panelSunken, const Color(0xFF000000), 0.25)!,
            ],
          ).createShader(outer),
      );

    final double scaleR = r * 0.78;
    // Limit bands.
    void band(double? from, double? to, Color color) {
      if (from == null && to == null) return;
      final double a0 = _angle(from ?? min);
      final double a1 = _angle(to ?? max);
      if (a1 <= a0) return;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: scaleR + r * 0.05),
        a0,
        a1 - a0,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.07
          ..color = color.withValues(alpha: 0.9),
      );
    }

    if (limits.low != null) band(limits.lowLow ?? min, limits.low, t.warning);
    if (limits.high != null) {
      band(limits.high, limits.highHigh ?? max, t.warning);
    }
    if (limits.lowLow != null) band(min, limits.lowLow, t.alarm);
    if (limits.highHigh != null) band(limits.highHigh, max, t.alarm);

    // Scale arc and ticks.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: scaleR),
      _start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = t.inkMuted,
    );
    final int total = majorTicks * (minorTicks + 1);
    final Paint majorPaint = Paint()
      ..color = t.ink
      ..strokeWidth = math.max(1.5, r * 0.018);
    final Paint minorPaint = Paint()
      ..color = t.inkMuted
      ..strokeWidth = 1;
    final TextStyle tickStyle = t.labelStyle.copyWith(
      color: t.ink,
      fontSize: math.max(8, r * 0.095),
      letterSpacing: 0,
    );
    final bool thousands = math.max(min.abs(), max.abs()) >= 10000;
    for (int i = 0; i <= total; i++) {
      final double f = i / total;
      final double a = _start + sweep * f;
      final Offset d = Offset(math.cos(a), math.sin(a));
      final bool major = i % (minorTicks + 1) == 0;
      canvas.drawLine(
        c + d * (scaleR - (major ? r * 0.11 : r * 0.06)),
        c + d * scaleR,
        major ? majorPaint : minorPaint,
      );
      if (major) {
        _text(
          canvas,
          _tickLabel(min + (max - min) * f, thousands: thousands),
          tickStyle,
          c + d * (scaleR - r * 0.22),
        );
      }
    }

    // Label and unit on the face.
    if (label != null) {
      _text(
        canvas,
        label!.toUpperCase(),
        t.labelStyle.copyWith(fontSize: math.max(8, r * 0.09)),
        c + Offset(0, -r * 0.3),
      );
    }

    // Setpoint marker.
    if (setpoint case final double sp) {
      final double a = _angle(sp);
      final Offset d = Offset(math.cos(a), math.sin(a));
      final Offset n = Offset(-d.dy, d.dx);
      final Offset tip = c + d * (scaleR + r * 0.01);
      final Path tri = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(
          (tip + d * r * 0.09 + n * r * 0.05).dx,
          (tip + d * r * 0.09 + n * r * 0.05).dy,
        )
        ..lineTo(
          (tip + d * r * 0.09 - n * r * 0.05).dx,
          (tip + d * r * 0.09 - n * r * 0.05).dy,
        )
        ..close();
      canvas.drawPath(tri, Paint()..color = t.accent);
    }

    // Readout.
    if (showReadout) {
      final Color? lc = t.limitColor(state);
      final Rect box = Rect.fromCenter(
        center: c + Offset(0, r * 0.47),
        width: r * 0.64,
        height: r * 0.24,
      );
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(2)),
          Paint()..color = lc ?? t.screen,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(2)),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = t.edgeDark,
        );
      final String text = formatValue(value, fractionDigits);
      _text(
        canvas,
        state.isAbnormal ? '$text ${state.shortLabel}' : text,
        t.valueStyle.copyWith(
          fontSize: r * 0.13,
          color: lc == null ? t.screenInk : t.onColor(lc),
        ),
        box.center,
      );
      if (unit != null) {
        _text(
          canvas,
          unit!,
          t.labelStyle.copyWith(
            fontSize: math.max(8, r * 0.09),
            letterSpacing: 0.5,
          ),
          c + Offset(0, r * 0.68),
        );
      }
    }

    // Needle with shadow.
    final double a = _start + sweep * ((needle - min) / (max - min));
    final Offset d = Offset(math.cos(a), math.sin(a));
    final Offset n = Offset(-d.dy, d.dx);
    final Path needlePath = Path()
      ..moveTo(
        (c - d * r * 0.16 + n * r * 0.035).dx,
        (c - d * r * 0.16 + n * r * 0.035).dy,
      )
      ..lineTo((c + d * scaleR * 0.98).dx, (c + d * scaleR * 0.98).dy)
      ..lineTo(
        (c - d * r * 0.16 - n * r * 0.035).dx,
        (c - d * r * 0.16 - n * r * 0.035).dy,
      )
      ..close();
    canvas
      ..drawPath(
        needlePath.shift(Offset(r * 0.015, r * 0.025)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        needlePath,
        Paint()..color = value == null ? t.inkMuted : t.alarm,
      );
    // Hub.
    canvas
      ..drawCircle(
        c,
        r * 0.08,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[t.edgeLight, t.fastener, t.edgeDark],
          ).createShader(Rect.fromCircle(center: c, radius: r * 0.08)),
      )
      ..drawCircle(c, r * 0.03, Paint()..color = t.edgeDark);
  }

  @override
  bool shouldRepaint(_RadialGaugePainter old) =>
      old.needle != needle ||
      old.value != value ||
      old.theme != theme ||
      old.limits != limits ||
      old.setpoint != setpoint ||
      old.min != min ||
      old.max != max ||
      old.label != label ||
      old.unit != unit ||
      old.sweep != sweep ||
      old.majorTicks != majorTicks ||
      old.minorTicks != minorTicks ||
      old.fractionDigits != fractionDigits ||
      old.showReadout != showReadout;
}

/// A bar gauge (tank level, flow, temperature column) with a scale, limit
/// markers and an optional setpoint pointer.
class LinearGauge extends StatelessWidget {
  /// Creates a linear gauge.
  const LinearGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.limits = ProcessLimits.none,
    this.setpoint,
    this.label,
    this.unit,
    this.fractionDigits = 1,
    this.majorTicks = 5,
    this.axis = Axis.vertical,
    this.length = 200,
    this.thickness = 26,
  }) : assert(min < max);

  /// Current value, or null for no data.
  final double? value;

  /// Scale minimum.
  final double min;

  /// Scale maximum.
  final double max;

  /// Limits to mark and to evaluate [value] against.
  final ProcessLimits limits;

  /// Optional setpoint pointer.
  final double? setpoint;

  /// Caption and accessible label.
  final String? label;

  /// Engineering unit.
  final String? unit;

  /// Decimals in the readout.
  final int fractionDigits;

  /// Number of labelled scale intervals.
  final int majorTicks;

  /// Vertical (fills upward) or horizontal (fills rightward).
  final Axis axis;

  /// Length of the bar along [axis].
  final double length;

  /// Bar thickness.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final LimitState state = value == null
        ? LimitState.normal
        : limits.evaluate(value!);
    final Color? lc = t.limitColor(state);
    final bool vertical = axis == Axis.vertical;
    final Size paintSize = vertical
        ? Size(thickness + 44, length)
        : Size(length, thickness + 34);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final String readout = formatValue(value, fractionDigits);
    return Semantics(
      label: label ?? 'Level',
      value: _semanticValue(value, fractionDigits, unit, state),
      readOnly: true,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: vertical
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: <Widget>[
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(label!.toUpperCase(), style: t.labelStyle),
              ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: (value ?? min).clamp(min, max)),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (BuildContext context, double v, _) => CustomPaint(
                size: paintSize,
                painter: _LinearGaugePainter(
                  t,
                  value: v,
                  hasValue: value != null,
                  min: min,
                  max: max,
                  limits: limits,
                  setpoint: setpoint,
                  majorTicks: majorTicks,
                  vertical: vertical,
                  thickness: thickness,
                  fill: lc ?? t.accent,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: lc ?? t.screen,
              child: Text(
                '$readout${unit == null ? '' : ' $unit'}${state.isAbnormal ? ' ${state.shortLabel}' : ''}',
                style: t.valueStyle.copyWith(
                  fontSize: 13,
                  color: lc == null ? t.screenInk : t.onColor(lc),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinearGaugePainter extends CustomPainter {
  _LinearGaugePainter(
    this.t, {
    required this.value,
    required this.hasValue,
    required this.min,
    required this.max,
    required this.limits,
    required this.setpoint,
    required this.majorTicks,
    required this.vertical,
    required this.thickness,
    required this.fill,
  });

  final IndustrialThemeData t;
  final double value;
  final bool hasValue;
  final double min;
  final double max;
  final ProcessLimits limits;
  final double? setpoint;
  final int majorTicks;
  final bool vertical;
  final double thickness;
  final Color fill;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    // Work in a vertical frame; rotate for horizontal.
    Size size = canvasSize;
    if (!vertical) {
      canvas
        ..save()
        ..translate(size.width, 0)
        ..rotate(math.pi / 2);
      size = Size(size.height, size.width);
    }
    const double barLeft = 6;
    final Rect bar = Rect.fromLTWH(barLeft, 0, thickness, size.height);
    double y(double v) =>
        bar.bottom - bar.height * ((v.clamp(min, max) - min) / (max - min));

    canvas
      ..drawRect(bar, Paint()..color = t.edgeDark)
      ..drawRect(bar.deflate(2), Paint()..color = t.screen);
    if (hasValue) {
      final Rect level = Rect.fromLTRB(
        bar.left + 2,
        y(value),
        bar.right - 2,
        bar.bottom - 2,
      );
      canvas.drawRect(
        level,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              Color.lerp(fill, const Color(0xFF000000), 0.25)!,
              Color.lerp(fill, const Color(0xFFFFFFFF), 0.2)!,
              Color.lerp(fill, const Color(0xFF000000), 0.25)!,
            ],
          ).createShader(level),
      );
    }
    // Limit marks on the bar.
    void mark(double? v, Color color) {
      if (v == null) return;
      canvas.drawLine(
        Offset(bar.left - 4, y(v)),
        Offset(bar.right + 2, y(v)),
        Paint()
          ..color = color
          ..strokeWidth = 2,
      );
    }

    mark(limits.lowLow, t.alarm);
    mark(limits.low, t.warning);
    mark(limits.high, t.warning);
    mark(limits.highHigh, t.alarm);

    // Scale.
    final double sx = bar.right + 4;
    final Paint tick = Paint()
      ..color = t.inkMuted
      ..strokeWidth = 1;
    final int minor = majorTicks * 5;
    for (int i = 0; i <= minor; i++) {
      final double v = min + (max - min) * i / minor;
      final bool major = i % 5 == 0;
      canvas.drawLine(
        Offset(sx, y(v)),
        Offset(sx + (major ? 8 : 4), y(v)),
        tick,
      );
      if (major && vertical) {
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: _tickLabel(v),
            style: t.labelStyle.copyWith(fontSize: 9, letterSpacing: 0),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(sx + 10, y(v) - tp.height / 2));
        tp.dispose();
      }
    }
    // Setpoint pointer on the left.
    if (setpoint case final double sp) {
      final double py = y(sp);
      canvas.drawPath(
        Path()
          ..moveTo(barLeft - 1, py)
          ..lineTo(0, py - 5)
          ..lineTo(0, py + 5)
          ..close(),
        Paint()..color = t.accent,
      );
    }
    if (!vertical) canvas.restore();
    if (!vertical) {
      // Horizontal scale labels are drawn unrotated, under the bar.
      final double barBottom = thickness + 20;
      for (int i = 0; i <= majorTicks; i++) {
        final double v = min + (max - min) * i / majorTicks;
        final double x = size.height - y(v);
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: _tickLabel(v),
            style: t.labelStyle.copyWith(fontSize: 9, letterSpacing: 0),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, barBottom));
        tp.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_LinearGaugePainter old) =>
      old.value != value ||
      old.hasValue != hasValue ||
      old.t != t ||
      old.limits != limits ||
      old.setpoint != setpoint ||
      old.fill != fill ||
      old.min != min ||
      old.max != max;
}
