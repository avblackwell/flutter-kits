/// @docImport 'package:flutter/widgets.dart';
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A [Decoration] that paints soft clay: a puffy, embossed lump when [depth]
/// is positive, a pressed-in, debossed well when [depth] is negative, and a
/// flat slab at zero.
///
/// The light is assumed to come from the top left. Raised clay casts a
/// [shade] shadow to the bottom right and catches a [highlight] glow on the
/// top left; debossed clay does the opposite on its inner walls.
///
/// Because it implements [lerp], it animates inside [AnimatedContainer] or a
/// [DecorationTween], which is how clay buttons sink when pressed.
@immutable
class ClayDecoration extends Decoration {
  /// Creates a clay decoration.
  const ClayDecoration({
    required this.color,
    required this.highlight,
    required this.shade,
    this.depth = 1,
    this.distance = 6,
    this.softness = 1.6,
    this.borderRadius = BorderRadius.zero,
    this.shape = BoxShape.rectangle,
    this.outline,
    this.outlineWidth = 2.5,
    this.gloss = true,
  });

  /// The base color of the clay.
  final Color color;

  /// The color of light falling on edges that face the light.
  final Color highlight;

  /// The color of the shadow on edges that face away from the light.
  final Color shade;

  /// How raised the clay is, from -1 (deeply debossed) to 1 (fully puffy).
  /// Values beyond that range exaggerate the effect.
  final double depth;

  /// The shadow offset, in logical pixels, at a [depth] of 1.
  final double distance;

  /// Shadow blur as a multiple of the shadow offset.
  final double softness;

  /// Corner radius when [shape] is [BoxShape.rectangle].
  final BorderRadiusGeometry borderRadius;

  /// Whether the clay is a rounded rectangle or a circle.
  final BoxShape shape;

  /// An optional ring drawn just outside the clay, used for keyboard focus.
  final Color? outline;

  /// Width of the [outline] ring.
  final double outlineWidth;

  /// Whether raised clay gets a soft specular sheen on its top-left.
  final bool gloss;

  /// Returns a copy with the given fields replaced.
  ClayDecoration copyWith({
    Color? color,
    Color? highlight,
    Color? shade,
    double? depth,
    double? distance,
    double? softness,
    BorderRadiusGeometry? borderRadius,
    BoxShape? shape,
    Color? outline,
    double? outlineWidth,
    bool? gloss,
  }) {
    return ClayDecoration(
      color: color ?? this.color,
      highlight: highlight ?? this.highlight,
      shade: shade ?? this.shade,
      depth: depth ?? this.depth,
      distance: distance ?? this.distance,
      softness: softness ?? this.softness,
      borderRadius: borderRadius ?? this.borderRadius,
      shape: shape ?? this.shape,
      outline: outline ?? this.outline,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      gloss: gloss ?? this.gloss,
    );
  }

  /// Interpolates between two clay decorations. A missing end is treated as
  /// the same clay at zero depth, so a decoration can fade in from flat.
  static ClayDecoration? lerp(ClayDecoration? a, ClayDecoration? b, double t) {
    if (identical(a, b)) return a;
    if (a == null) return b!.copyWith(depth: b.depth * t);
    if (b == null) return a.copyWith(depth: a.depth * (1 - t));
    return ClayDecoration(
      color: Color.lerp(a.color, b.color, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      shade: Color.lerp(a.shade, b.shade, t)!,
      depth: lerpDouble(a.depth, b.depth, t)!,
      distance: lerpDouble(a.distance, b.distance, t)!,
      softness: lerpDouble(a.softness, b.softness, t)!,
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      )!,
      shape: t < 0.5 ? a.shape : b.shape,
      outline: a.outline == null && b.outline == null
          ? null
          : Color.lerp(
              a.outline ?? b.outline!.withValues(alpha: 0),
              b.outline ?? a.outline!.withValues(alpha: 0),
              t,
            ),
      outlineWidth: lerpDouble(a.outlineWidth, b.outlineWidth, t)!,
      gloss: t < 0.5 ? a.gloss : b.gloss,
    );
  }

  @override
  ClayDecoration? lerpFrom(Decoration? a, double t) {
    if (a == null || a is ClayDecoration) {
      return ClayDecoration.lerp(a as ClayDecoration?, this, t);
    }
    return super.lerpFrom(a, t) as ClayDecoration?;
  }

  @override
  ClayDecoration? lerpTo(Decoration? b, double t) {
    if (b == null || b is ClayDecoration) {
      return ClayDecoration.lerp(this, b as ClayDecoration?, t);
    }
    return super.lerpTo(b, t) as ClayDecoration?;
  }

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.zero;

  @override
  bool get isComplex => true;

  RRect _shapeFor(Rect rect, TextDirection? textDirection) {
    if (shape == BoxShape.circle) {
      final double r = rect.shortestSide / 2;
      return RRect.fromRectAndRadius(
        Rect.fromCircle(center: rect.center, radius: r),
        Radius.circular(r),
      );
    }
    return borderRadius.resolve(textDirection).toRRect(rect);
  }

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      Path()..addRRect(_shapeFor(rect, textDirection));

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      _shapeFor(Offset.zero & size, textDirection).contains(position);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _ClayPainter(this, onChanged);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClayDecoration &&
        other.color == color &&
        other.highlight == highlight &&
        other.shade == shade &&
        other.depth == depth &&
        other.distance == distance &&
        other.softness == softness &&
        other.borderRadius == borderRadius &&
        other.shape == shape &&
        other.outline == outline &&
        other.outlineWidth == outlineWidth &&
        other.gloss == gloss;
  }

  @override
  int get hashCode => Object.hash(
    color,
    highlight,
    shade,
    depth,
    distance,
    softness,
    borderRadius,
    shape,
    outline,
    outlineWidth,
    gloss,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('depth', depth))
      ..add(EnumProperty<BoxShape>('shape', shape))
      ..add(ColorProperty('outline', outline, defaultValue: null));
  }
}

class _ClayPainter extends BoxPainter {
  _ClayPainter(this._decoration, super.onChanged);

  final ClayDecoration _decoration;

  static Color _darken(Color color, double amount) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  static Paint _blurPaint(Color color, double blur) {
    final Paint paint = Paint()..color = color;
    if (blur > 0) {
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        Shadow.convertRadiusToSigma(blur),
      );
    }
    return paint;
  }

  /// Paints a shadow along the inner walls of [shape], as if light were cut
  /// off by the edge on the side opposite [offset].
  static void _insetShadow(
    Canvas canvas,
    RRect shape,
    Offset offset,
    double blur,
    Color color,
  ) {
    final Rect outer = shape.outerRect.inflate(blur * 2 + offset.distance + 4);
    final Path ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRRect(shape.shift(offset));
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawPath(ring, _blurPaint(color, blur))
      ..restore();
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    if (size == null || size.isEmpty) return;
    final ClayDecoration d = _decoration;
    final Rect rect = offset & size;
    final RRect shape = d._shapeFor(rect, configuration.textDirection);

    final double e = d.depth;
    final double strength = e.abs();
    final double dist = d.distance * strength;
    final double blur = dist * d.softness;

    if (e > 0) {
      // Outer shadows: the lump is lit from the top left.
      canvas
        ..drawRRect(shape.shift(Offset(dist, dist)), _blurPaint(d.shade, blur))
        ..drawRRect(
          shape.shift(Offset(-dist * 0.8, -dist * 0.8)),
          _blurPaint(d.highlight, blur),
        );
    }

    // Body.
    final Color top = e >= 0
        ? Color.lerp(d.color, d.highlight, 0.18 * strength)!
        : Color.lerp(d.color, d.shade, 0.22 * strength)!;
    final Color bottom = e >= 0
        ? _darken(d.color, 0.03 * strength)
        : Color.lerp(d.color, d.highlight, 0.06 * strength)!;
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[top, bottom],
        ).createShader(rect),
    );

    if (strength > 0) {
      final double inner = math.max(1.5, dist * (e > 0 ? 0.6 : 0.9));
      final double innerBlur = inner * d.softness * 1.4;
      final Color innerLight = Color.lerp(
        d.color,
        d.highlight,
        0.75,
      )!.withValues(alpha: 0.9 * math.min(1, strength));
      final Color innerDark = Color.lerp(
        _darken(d.color, e > 0 ? 0.14 : 0.26),
        d.shade,
        e > 0 ? 0.35 : 0.15,
      )!.withValues(alpha: math.min(1, strength));
      if (e > 0) {
        // Puffy: light rim top-left, soft shade bottom-right, inside.
        _insetShadow(
          canvas,
          shape,
          Offset(inner, inner),
          innerBlur,
          innerLight,
        );
        _insetShadow(
          canvas,
          shape,
          Offset(-inner, -inner),
          innerBlur,
          innerDark.withValues(alpha: innerDark.a * 0.7),
        );
        if (d.gloss && shape.width > 16 && shape.height > 16) {
          final Rect sheen = Rect.fromLTWH(
            shape.left + shape.width * 0.1,
            shape.top + shape.height * 0.1,
            math.min(shape.width * 0.35, 60),
            math.min(shape.height * 0.28, 22),
          );
          canvas
            ..save()
            ..clipRRect(shape)
            ..drawOval(
              sheen,
              _blurPaint(
                d.highlight.withValues(alpha: 0.35 * math.min(1, strength)),
                sheen.shortestSide * 0.5,
              ),
            )
            ..restore();
        }
      } else {
        // Debossed: shade on the top-left wall, light on the bottom-right.
        _insetShadow(canvas, shape, Offset(inner, inner), innerBlur, innerDark);
        _insetShadow(
          canvas,
          shape,
          Offset(-inner * 0.8, -inner * 0.8),
          innerBlur,
          innerLight.withValues(alpha: innerLight.a * 0.8),
        );
      }
    }

    final Color? outline = d.outline;
    if (outline != null && outline.a > 0) {
      final double w = d.outlineWidth;
      canvas.drawRRect(
        shape.inflate(w / 2 + 2),
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
  }
}
