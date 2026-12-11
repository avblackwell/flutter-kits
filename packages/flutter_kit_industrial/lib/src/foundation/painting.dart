import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A raised or recessed bevelled surface, the basic building block of the
/// kit's plates, caps and wells.
///
/// Returns a [ShapeDecoration] with a [BevelBorder], so rounded corners and
/// two-tone edges work together.
ShapeDecoration bevelDecoration(
  IndustrialThemeData t, {
  required bool raised,
  Color? color,
  double? radius,
  bool focused = false,
  List<BoxShadow>? shadows,
}) {
  final Color face = color ?? (raised ? t.panelRaised : t.panelSunken);
  final Color top = raised ? t.edgeLight : t.edgeDark;
  final Color bottom = raised ? t.edgeDark : t.edgeLight;
  return ShapeDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[
        Color.lerp(face, top, raised ? 0.18 : 0.25)!,
        face,
        Color.lerp(face, bottom, raised ? 0.12 : 0.05)!,
      ],
      stops: const <double>[0, 0.5, 1],
    ),
    shape: BevelBorder(
      light: top,
      dark: bottom,
      width: t.bevel,
      borderRadius: BorderRadius.circular(radius ?? t.radius),
    ),
    shadows: <BoxShadow>[
      ...?shadows,
      if (focused) BoxShadow(color: t.focus, spreadRadius: t.focusWidth),
    ],
  );
}

/// A rounded-rectangle border whose edge shades from [light] at the top
/// left to [dark] at the bottom right, giving a raised or recessed look.
@immutable
class BevelBorder extends OutlinedBorder {
  /// Creates a bevel border.
  const BevelBorder({
    required this.light,
    required this.dark,
    this.width = 2,
    this.borderRadius = BorderRadius.zero,
  });

  /// Edge color at the top left.
  final Color light;

  /// Edge color at the bottom right.
  final Color dark;

  /// Edge width.
  final double width;

  /// Corner radii.
  final BorderRadius borderRadius;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(borderRadius.toRRect(rect).deflate(width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(borderRadius.toRRect(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (width <= 0) return;
    final RRect outer = borderRadius.toRRect(rect);
    final RRect inner = outer.deflate(width);
    // Top and left edges in the light color, bottom and right in the dark
    // color, split along the bottom-left to top-right diagonal.
    final Path lightHalf = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.left, rect.bottom)
      ..close();
    canvas
      ..save()
      ..clipPath(lightHalf)
      ..drawDRRect(outer, inner, Paint()..color = light)
      ..restore()
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect)
          ..addPath(lightHalf, Offset.zero),
      )
      ..drawDRRect(outer, inner, Paint()..color = dark)
      ..restore();
  }

  @override
  ShapeBorder scale(double t) => BevelBorder(
    light: light,
    dark: dark,
    width: width * t,
    borderRadius: borderRadius * t,
  );

  @override
  BevelBorder copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is BevelBorder
      ? BevelBorder(
          light: Color.lerp(a.light, light, t)!,
          dark: Color.lerp(a.dark, dark, t)!,
          width: lerpDouble(a.width, width, t)!,
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        )
      : super.lerpFrom(a, t);

  @override
  bool operator ==(Object other) =>
      other is BevelBorder &&
      other.light == light &&
      other.dark == dark &&
      other.width == width &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(light, dark, width, borderRadius);
}

/// A focus ring drawn around a child when [focused] is true.
class FocusRing extends StatelessWidget {
  /// Creates a focus ring.
  const FocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.shape = BoxShape.rectangle,
  });

  /// Whether to draw the ring.
  final bool focused;

  /// The decorated child.
  final Widget child;

  /// Rectangle or circle.
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(t.radius + 2)
            : null,
        border: focused
            ? Border.all(
                color: t.focus,
                width: t.focusWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: child,
    );
  }
}

/// Paints a screw head with a slot at [center].
void paintScrew(
  Canvas canvas,
  Offset center,
  double r,
  IndustrialThemeData t, {
  double angle = 0.6,
}) {
  final Rect rect = Rect.fromCircle(center: center, radius: r);
  canvas
    ..drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.4),
          colors: <Color>[
            Color.lerp(t.fastener, t.edgeLight, 0.5)!,
            t.fastener,
            Color.lerp(t.fastener, t.edgeDark, 0.5)!,
          ],
        ).createShader(rect),
    )
    ..drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = t.edgeDark,
    );
  final Offset d = Offset(math.cos(angle), math.sin(angle)) * (r * 0.7);
  canvas.drawLine(
    center - d,
    center + d,
    Paint()
      ..color = t.edgeDark
      ..strokeWidth = math.max(1, r * 0.28)
      ..strokeCap = StrokeCap.round,
  );
}

/// Paints diagonal hazard stripes filling [rect].
void paintHazardStripes(
  Canvas canvas,
  Rect rect,
  IndustrialThemeData t, {
  double stripe = 10,
  Color? light,
  Color? dark,
}) {
  canvas
    ..save()
    ..clipRect(rect)
    ..drawRect(rect, Paint()..color = light ?? t.hazardLight);
  final Paint p = Paint()..color = dark ?? t.hazardDark;
  final double h = rect.height;
  for (double x = rect.left - h; x < rect.right + h; x += stripe * 2) {
    final Path path = Path()
      ..moveTo(x, rect.bottom)
      ..lineTo(x + stripe, rect.bottom)
      ..lineTo(x + stripe + h, rect.top)
      ..lineTo(x + h, rect.top)
      ..close();
    canvas.drawPath(path, p);
  }
  canvas.restore();
}

/// Formats [value] with [fractionDigits] decimals, or dashes when null or
/// not finite (bad quality / no data).
String formatValue(double? value, int fractionDigits) {
  if (value == null || !value.isFinite) return '-' * (fractionDigits + 3);
  return value.toStringAsFixed(fractionDigits);
}
