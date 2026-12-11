import 'package:flutter/widgets.dart';

import '../theme/cyber_theme.dart';

/// Original line glyphs drawn in code, so the kit ships no icon fonts or
/// bitmaps.
enum CyberGlyphKind {
  /// A check mark.
  check,

  /// A diagonal cross.
  close,

  /// A downward chevron.
  chevronDown,

  /// A right-pointing chevron. Mirrors in right-to-left layouts.
  chevronRight,

  /// A triangular warning sign.
  warning,

  /// A power symbol.
  power,

  /// Rising signal bars.
  signal,

  /// A padlock.
  lock,

  /// A crosshair reticle.
  target,

  /// Stacked lines, for menus.
  menu,
}

/// Draws a [CyberGlyphKind] with a neon stroke.
///
/// Glyphs are decorative by default. Pass [semanticLabel] when the glyph
/// carries meaning on its own.
class CyberGlyph extends StatelessWidget {
  /// Creates a glyph.
  const CyberGlyph(
    this.kind, {
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final CyberGlyphKind kind;

  /// Edge length of the square glyph box.
  final double size;

  /// Stroke color. Defaults to [CyberThemeData.primary].
  final Color? color;

  /// Stroke width. Defaults to 8% of [size], at least 1.5.
  final double? strokeWidth;

  /// Label announced by screen readers. Null keeps the glyph decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final bool rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final Widget glyph = CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
        kind: kind,
        color: color ?? theme.primary,
        strokeWidth: strokeWidth ?? (size * 0.08).clamp(1.5, 4),
        mirror: rtl && kind == CyberGlyphKind.chevronRight,
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: glyph);
    }
    return Semantics(label: semanticLabel, image: true, child: glyph);
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.kind,
    required this.color,
    required this.strokeWidth,
    required this.mirror,
  });

  final CyberGlyphKind kind;
  final Color color;
  final double strokeWidth;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    if (mirror) {
      canvas
        ..translate(s, 0)
        ..scale(-1, 1);
    }
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    Offset o(double x, double y) => Offset(x * s, y * s);
    Path poly(List<Offset> pts, {bool close = false}) {
      final Path path = Path()..addPolygon(pts, close);
      return path;
    }

    switch (kind) {
      case CyberGlyphKind.check:
        canvas.drawPath(
          poly(<Offset>[o(.18, .52), o(.4, .74), o(.84, .28)]),
          p,
        );
      case CyberGlyphKind.close:
        canvas
          ..drawLine(o(.22, .22), o(.78, .78), p)
          ..drawLine(o(.78, .22), o(.22, .78), p);
      case CyberGlyphKind.chevronDown:
        canvas.drawPath(poly(<Offset>[o(.2, .36), o(.5, .66), o(.8, .36)]), p);
      case CyberGlyphKind.chevronRight:
        canvas.drawPath(poly(<Offset>[o(.36, .2), o(.66, .5), o(.36, .8)]), p);
      case CyberGlyphKind.warning:
        canvas
          ..drawPath(
            poly(<Offset>[o(.5, .12), o(.9, .86), o(.1, .86)], close: true),
            p,
          )
          ..drawLine(o(.5, .38), o(.5, .6), p)
          ..drawLine(o(.5, .72), o(.5, .74), p);
      case CyberGlyphKind.power:
        canvas
          ..drawArc(
            Rect.fromCircle(center: o(.5, .54), radius: s * .32),
            -1.0,
            5.14,
            false,
            p,
          )
          ..drawLine(o(.5, .1), o(.5, .48), p);
      case CyberGlyphKind.signal:
        for (int i = 0; i < 4; i++) {
          final double x = .18 + i * .2;
          canvas.drawLine(o(x, .86), o(x, .7 - i * .16), p);
        }
      case CyberGlyphKind.lock:
        canvas
          ..drawRect(Rect.fromPoints(o(.2, .46), o(.8, .88)), p)
          ..drawPath(
            poly(<Offset>[
              o(.32, .46),
              o(.32, .22),
              o(.42, .12),
              o(.58, .12),
              o(.68, .22),
              o(.68, .46),
            ]),
            p,
          );
      case CyberGlyphKind.target:
        canvas
          ..drawRect(
            Rect.fromCenter(center: o(.5, .5), width: s * .44, height: s * .44),
            p,
          )
          ..drawLine(o(.5, .04), o(.5, .3), p)
          ..drawLine(o(.5, .7), o(.5, .96), p)
          ..drawLine(o(.04, .5), o(.3, .5), p)
          ..drawLine(o(.7, .5), o(.96, .5), p);
      case CyberGlyphKind.menu:
        canvas
          ..drawLine(o(.16, .28), o(.84, .28), p)
          ..drawLine(o(.16, .5), o(.66, .5), p)
          ..drawLine(o(.16, .72), o(.84, .72), p);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.kind != kind ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.mirror != mirror;
}
