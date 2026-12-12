/// @docImport 'package:flutter/widgets.dart';
/// @docImport '../widgets/sketch_box.dart';
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../theme/sketch_theme.dart';
import 'sketcher.dart';

/// The outline drawn by a [SketchDecoration].
enum SketchShape {
  /// Four strokes crossing at the corners.
  rectangle,

  /// A single looping stroke with rounded corners.
  roundedRectangle,

  /// A looping oval stroke.
  ellipse,

  /// A single stroke along the bottom edge, like a form underline.
  underline,

  /// No outline. Useful with a fill or shadow only.
  none,
}

/// A [Decoration] that draws a hand-drawn outline, fill and offset shadow.
///
/// Works anywhere a decoration does: [DecoratedBox], [Container],
/// [AnimatedContainer] and so on. [SketchBox] builds one from the ambient
/// [SketchTheme] for you.
@immutable
class SketchDecoration extends Decoration {
  /// Creates a sketch decoration.
  const SketchDecoration({
    this.shape = SketchShape.roundedRectangle,
    required this.color,
    this.strokeWidth = 1.6,
    this.roughness = 1.0,
    this.doubleStroke = true,
    this.cornerRadius = 6.0,
    this.fill = SketchFill.none,
    this.fillColor,
    this.hatchGap = 6.0,
    this.hatchAngle = -math.pi / 4,
    this.shadowOffset = Offset.zero,
    this.shadowColor,
    this.seed = 0,
  });

  /// Builds a decoration from [theme], overriding any given values.
  factory SketchDecoration.fromTheme(
    SketchThemeData theme, {
    SketchShape shape = SketchShape.roundedRectangle,
    Color? color,
    double? strokeWidth,
    SketchFill fill = SketchFill.none,
    Color? fillColor,
    Offset shadowOffset = Offset.zero,
    Color? shadowColor,
    int seed = 0,
  }) {
    return SketchDecoration(
      shape: shape,
      color: color ?? theme.inkColor,
      strokeWidth: strokeWidth ?? theme.strokeWidth,
      roughness: theme.roughness,
      doubleStroke: theme.doubleStroke,
      cornerRadius: theme.cornerRadius,
      fill: fill,
      fillColor: fillColor,
      hatchGap: theme.hatchGap,
      hatchAngle: theme.hatchAngle,
      shadowOffset: shadowOffset,
      shadowColor: shadowColor,
      seed: seed,
    );
  }

  /// Outline shape.
  final SketchShape shape;

  /// Outline colour.
  final Color color;

  /// Outline width.
  final double strokeWidth;

  /// Wobble amount. 0 draws clean geometry.
  final double roughness;

  /// Whether to draw the outline twice.
  final bool doubleStroke;

  /// Corner radius for [SketchShape.roundedRectangle].
  final double cornerRadius;

  /// How the inside is filled.
  final SketchFill fill;

  /// Fill colour. Defaults to [color] for line fills.
  final Color? fillColor;

  /// Gap between hatch lines.
  final double hatchGap;

  /// Hatch angle in radians.
  final double hatchAngle;

  /// Offset of a hatched drop shadow. [Offset.zero] draws none.
  final Offset shadowOffset;

  /// Shadow colour. Defaults to [color].
  final Color? shadowColor;

  /// Seed for the wobble, so each box looks a little different but stable.
  final int seed;

  /// Returns a copy with the given fields replaced.
  SketchDecoration copyWith({
    SketchShape? shape,
    Color? color,
    double? strokeWidth,
    double? roughness,
    bool? doubleStroke,
    double? cornerRadius,
    SketchFill? fill,
    Color? fillColor,
    double? hatchGap,
    double? hatchAngle,
    Offset? shadowOffset,
    Color? shadowColor,
    int? seed,
  }) {
    return SketchDecoration(
      shape: shape ?? this.shape,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      roughness: roughness ?? this.roughness,
      doubleStroke: doubleStroke ?? this.doubleStroke,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      fill: fill ?? this.fill,
      fillColor: fillColor ?? this.fillColor,
      hatchGap: hatchGap ?? this.hatchGap,
      hatchAngle: hatchAngle ?? this.hatchAngle,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      shadowColor: shadowColor ?? this.shadowColor,
      seed: seed ?? this.seed,
    );
  }

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.all(strokeWidth + 1);

  /// The clean, un-wobbled outline of this shape within [rect].
  Path idealPath(Rect rect) {
    switch (shape) {
      case SketchShape.ellipse:
        return Path()..addOval(rect);
      case SketchShape.roundedRectangle:
        final double r = math.min(cornerRadius, rect.shortestSide / 2);
        return Path()
          ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)));
      case SketchShape.rectangle:
      case SketchShape.underline:
      case SketchShape.none:
        return Path()..addRect(rect);
    }
  }

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) {
    if (shape == SketchShape.ellipse) {
      return idealPath(Offset.zero & size).contains(position);
    }
    return true;
  }

  @override
  SketchDecoration? lerpFrom(Decoration? a, double t) {
    if (a is SketchDecoration) {
      return SketchDecoration.lerp(a, this, t);
    }
    return null;
  }

  @override
  SketchDecoration? lerpTo(Decoration? b, double t) {
    if (b is SketchDecoration) {
      return SketchDecoration.lerp(this, b, t);
    }
    return null;
  }

  /// Interpolates colours and sizes; discrete fields switch at the midpoint.
  static SketchDecoration lerp(
    SketchDecoration a,
    SketchDecoration b,
    double t,
  ) {
    final bool first = t < 0.5;
    return SketchDecoration(
      shape: first ? a.shape : b.shape,
      color: Color.lerp(a.color, b.color, t)!,
      strokeWidth: lerpDouble(a.strokeWidth, b.strokeWidth, t)!,
      roughness: lerpDouble(a.roughness, b.roughness, t)!,
      doubleStroke: first ? a.doubleStroke : b.doubleStroke,
      cornerRadius: lerpDouble(a.cornerRadius, b.cornerRadius, t)!,
      fill: first ? a.fill : b.fill,
      fillColor: Color.lerp(a.fillColor, b.fillColor, t),
      hatchGap: lerpDouble(a.hatchGap, b.hatchGap, t)!,
      hatchAngle: lerpDouble(a.hatchAngle, b.hatchAngle, t)!,
      shadowOffset: Offset.lerp(a.shadowOffset, b.shadowOffset, t)!,
      shadowColor: Color.lerp(a.shadowColor, b.shadowColor, t),
      seed: first ? a.seed : b.seed,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _SketchBoxPainter(this);

  /// Paints this decoration into [rect] on [canvas]. Exposed so custom
  /// painters can reuse the exact same look.
  void paintInto(Canvas canvas, Rect rect) {
    if (rect.isEmpty) {
      return;
    }
    // Keep the wobble inside the box.
    final Rect inner = rect.deflate(strokeWidth / 2 + roughness);
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (shadowOffset != Offset.zero) {
      final Rect shadowRect = inner.shift(shadowOffset);
      final Path shadowShape = idealPath(shadowRect);
      canvas
        ..save()
        ..clipPath(
          Path.combine(PathOperation.difference, shadowShape, idealPath(inner)),
        );
      final Sketcher shadowSketcher = Sketcher(
        seed: seed + 7,
        roughness: roughness,
      );
      canvas.drawPath(
        shadowSketcher.hatch(
          shadowRect,
          gap: math.max(2.5, hatchGap * 0.55),
          angle: hatchAngle,
        ),
        Paint()
          ..color = shadowColor ?? color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 0.6,
      );
      canvas.restore();
    }

    final Sketcher sketcher = Sketcher(seed: seed, roughness: roughness);
    _paintFill(canvas, inner, sketcher);

    final int passes = doubleStroke ? 2 : 1;
    switch (shape) {
      case SketchShape.none:
        break;
      case SketchShape.rectangle:
        canvas.drawPath(sketcher.rectangle(inner, passes: passes), stroke);
      case SketchShape.roundedRectangle:
      case SketchShape.ellipse:
        canvas.drawPath(
          sketcher.roughen(idealPath(inner), passes: passes),
          stroke,
        );
      case SketchShape.underline:
        final Path path = Path();
        for (int i = 0; i < passes; i++) {
          sketcher.line(
            path,
            inner.bottomLeft,
            inner.bottomRight,
            overshoot: 2,
          );
        }
        canvas.drawPath(path, stroke);
    }
  }

  void _paintFill(Canvas canvas, Rect rect, Sketcher sketcher) {
    if (fill == SketchFill.none) {
      return;
    }
    final Color fc = fillColor ?? color;
    final Path area = idealPath(rect);
    if (fill == SketchFill.solid) {
      // Slightly mis-registered, like a marker wash that missed the lines.
      final Offset shift = Offset(sketcher.jitter(1.5), sketcher.jitter(1.5));
      canvas.drawPath(area.shift(shift), Paint()..color = fc);
      return;
    }
    final Paint linePaint = Paint()
      ..color = fc
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(0.8, strokeWidth * 0.7);
    canvas
      ..save()
      ..clipPath(area);
    switch (fill) {
      case SketchFill.hatch:
        canvas.drawPath(
          sketcher.hatch(rect, gap: hatchGap, angle: hatchAngle),
          linePaint,
        );
      case SketchFill.crossHatch:
        canvas
          ..drawPath(
            sketcher.hatch(rect, gap: hatchGap, angle: hatchAngle),
            linePaint,
          )
          ..drawPath(
            sketcher.hatch(
              rect,
              gap: hatchGap,
              angle: hatchAngle + math.pi / 2,
            ),
            linePaint,
          );
      case SketchFill.scribble:
        canvas.drawPath(
          sketcher.hatch(
            rect,
            gap: math.max(2, hatchGap * 0.6),
            angle: hatchAngle,
            zigzag: true,
          ),
          linePaint..strokeWidth = strokeWidth * 1.4,
        );
      case SketchFill.none:
      case SketchFill.solid:
        break;
    }
    canvas.restore();
  }

  @override
  bool operator ==(Object other) {
    return other is SketchDecoration &&
        other.shape == shape &&
        other.color == color &&
        other.strokeWidth == strokeWidth &&
        other.roughness == roughness &&
        other.doubleStroke == doubleStroke &&
        other.cornerRadius == cornerRadius &&
        other.fill == fill &&
        other.fillColor == fillColor &&
        other.hatchGap == hatchGap &&
        other.hatchAngle == hatchAngle &&
        other.shadowOffset == shadowOffset &&
        other.shadowColor == shadowColor &&
        other.seed == seed;
  }

  @override
  int get hashCode => Object.hash(
    shape,
    color,
    strokeWidth,
    roughness,
    doubleStroke,
    cornerRadius,
    fill,
    fillColor,
    hatchGap,
    hatchAngle,
    shadowOffset,
    shadowColor,
    seed,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SketchShape>('shape', shape))
      ..add(ColorProperty('color', color))
      ..add(EnumProperty<SketchFill>('fill', fill))
      ..add(IntProperty('seed', seed));
  }
}

class _SketchBoxPainter extends BoxPainter {
  _SketchBoxPainter(this._decoration);

  final SketchDecoration _decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    if (size == null) {
      return;
    }
    _decoration.paintInto(canvas, offset & size);
  }
}
