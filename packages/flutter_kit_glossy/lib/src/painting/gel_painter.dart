import 'package:flutter/widgets.dart';

/// Paints a candy-gel surface: a saturated body, a bright specular highlight
/// across the top half, and a soft glow welling up from the bottom edge.
///
/// This is the core look of the kit and is shared by buttons, switches,
/// slider thumbs, progress fills, scrollbar thumbs and selected tabs.
class GelPainter extends CustomPainter {
  /// Creates a gel painter.
  const GelPainter({
    required this.color,
    required this.borderRadius,
    this.glossStrength = 0.85,
    this.pressed = false,
    this.outlineColor,
  });

  /// The base color of the gel.
  final Color color;

  /// The corner radii of the gel body.
  final BorderRadius borderRadius;

  /// Opacity of the top highlight, from 0 to 1.
  final double glossStrength;

  /// Whether to draw the gel pushed in (darker, flatter highlight).
  final bool pressed;

  /// Hairline outline; defaults to a darkened [color].
  final Color? outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final hsl = HSLColor.fromColor(color);
    final top = hsl
        .withLightness((hsl.lightness - (pressed ? 0.16 : 0.10)).clamp(0, 1))
        .toColor();
    final bottom = hsl
        .withLightness((hsl.lightness + (pressed ? 0.02 : 0.08)).clamp(0, 1))
        .withSaturation((hsl.saturation + 0.05).clamp(0, 1))
        .toColor();

    // Body.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, color, bottom],
          stops: const <double>[0, 0.5, 1],
        ).createShader(rect),
    );

    // Bottom inner glow.
    canvas.save();
    canvas.clipRRect(rrect);
    final glowRect = Rect.fromLTWH(
      rect.left - rect.width * 0.1,
      rect.top + rect.height * 0.6,
      rect.width * 1.2,
      rect.height * 0.9,
    );
    canvas.drawOval(
      glowRect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: pressed ? 0.1 : 0.3),
            const Color(0x00FFFFFF),
          ],
        ).createShader(glowRect),
    );
    canvas.restore();

    // Specular highlight: an inset pill over the top half.
    final inset = (size.shortestSide * 0.08).clamp(1.0, 4.0);
    final hlRect = Rect.fromLTWH(
      rect.left + inset,
      rect.top + inset * 0.6,
      rect.width - inset * 2,
      rect.height * 0.4,
    );
    final hlRadius = BorderRadius.only(
      topLeft: _shrink(borderRadius.topLeft, inset),
      topRight: _shrink(borderRadius.topRight, inset),
      bottomLeft: Radius.circular(hlRect.height * 0.35),
      bottomRight: Radius.circular(hlRect.height * 0.35),
    );
    final strength = glossStrength * (pressed ? 0.45 : 1);
    canvas.drawRRect(
      hlRadius.toRRect(hlRect),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: 0.8 * strength),
            const Color(0xFFFFFFFF).withValues(alpha: 0.08 * strength),
          ],
        ).createShader(hlRect),
    );

    // Outline.
    final outline =
        outlineColor ??
        hsl.withLightness((hsl.lightness - 0.25).clamp(0, 1)).toColor();
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = outline.withValues(alpha: 0.85),
    );
  }

  static Radius _shrink(Radius r, double by) =>
      Radius.elliptical((r.x - by).clamp(0, r.x), (r.y - by).clamp(0, r.y));

  @override
  bool shouldRepaint(GelPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.glossStrength != glossStrength ||
      oldDelegate.pressed != pressed ||
      oldDelegate.outlineColor != outlineColor;
}

/// A box filled with a candy-gel surface, with an optional soft drop shadow.
///
/// Use it as a building block for custom glossy widgets.
class GelSurface extends StatelessWidget {
  /// Creates a gel surface.
  const GelSurface({
    super.key,
    required this.color,
    this.borderRadius = BorderRadius.zero,
    this.glossStrength = 0.85,
    this.pressed = false,
    this.shadowColor,
    this.shadowBlur = 6,
    this.outlineColor,
    this.child,
  });

  /// The base color of the gel.
  final Color color;

  /// The corner radii of the gel body.
  final BorderRadius borderRadius;

  /// Opacity of the top highlight, from 0 to 1.
  final double glossStrength;

  /// Whether to draw the gel pushed in.
  final bool pressed;

  /// Color of the drop shadow; no shadow when null.
  final Color? shadowColor;

  /// Blur radius of the drop shadow.
  final double shadowBlur;

  /// Hairline outline; defaults to a darkened [color].
  final Color? outlineColor;

  /// Content drawn above the gel.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget result = CustomPaint(
      painter: GelPainter(
        color: color,
        borderRadius: borderRadius,
        glossStrength: glossStrength,
        pressed: pressed,
        outlineColor: outlineColor,
      ),
      child: child,
    );
    if (shadowColor != null) {
      result = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: shadowColor!,
              blurRadius: pressed ? shadowBlur / 3 : shadowBlur,
              offset: Offset(0, pressed ? 1 : shadowBlur / 3),
            ),
          ],
        ),
        child: result,
      );
    }
    return result;
  }
}
