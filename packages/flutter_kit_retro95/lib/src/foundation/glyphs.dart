import 'package:flutter/widgets.dart';

/// Small monochrome glyphs used inside controls (caption buttons, arrows,
/// check marks). All are drawn in code on a pixel grid.
enum Retro95Glyph {
  /// An "x" for close buttons.
  close,

  /// A bar for minimize buttons.
  minimize,

  /// A box with a thick top for maximize buttons.
  maximize,

  /// Two overlapping boxes for restore buttons.
  restore,

  /// A solid triangle pointing up.
  arrowUp,

  /// A solid triangle pointing down.
  arrowDown,

  /// A solid triangle pointing left.
  arrowLeft,

  /// A solid triangle pointing right.
  arrowRight,

  /// A 7x7 check mark.
  check,

  /// A question mark for help buttons.
  help,
}

/// Paints a [Retro95Glyph] centred in a box of [size].
class Retro95GlyphIcon extends StatelessWidget {
  /// Creates a glyph.
  const Retro95GlyphIcon(
    this.glyph, {
    super.key,
    this.color,
    this.size = const Size(8, 8),
  });

  /// Which glyph to paint.
  final Retro95Glyph glyph;

  /// Glyph color. Defaults to the ambient [IconTheme] color.
  final Color? color;

  /// Box the glyph is centred in.
  final Size size;

  @override
  Widget build(BuildContext context) {
    final Color c =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return ExcludeSemantics(
      child: CustomPaint(size: size, painter: _GlyphPainter(glyph, c)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final Retro95Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..isAntiAlias = false;
    // Snap the origin to whole pixels so glyphs stay crisp.
    void px(double x, double y, [double w = 1, double h = 1]) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p);

    final double cx = (size.width / 2).floorToDouble();
    final double cy = (size.height / 2).floorToDouble();

    switch (glyph) {
      case Retro95Glyph.close:
        // 8x7 "x" made of 2px-wide diagonal strokes.
        final double ox = cx - 4;
        final double oy = cy - 3.5.floorToDouble();
        for (int i = 0; i < 7; i++) {
          px(ox + i, oy + i, 2);
          px(ox + 6 - i, oy + i, 2);
        }
      case Retro95Glyph.minimize:
        px(cx - 3, cy + 2, 6, 2);
      case Retro95Glyph.maximize:
        final double ox = cx - 4.5.floorToDouble();
        final double oy = cy - 4.5.floorToDouble();
        px(ox, oy, 9, 2);
        px(ox, oy + 8, 9, 1);
        px(ox, oy, 1, 9);
        px(ox + 8, oy, 1, 9);
      case Retro95Glyph.restore:
        final double ox = cx - 4;
        final double oy = cy - 5;
        // back window
        px(ox + 2, oy, 6, 2);
        px(ox + 7, oy, 1, 5);
        px(ox + 5, oy + 5, 3, 1);
        px(ox + 2, oy, 1, 3);
        // front window
        px(ox, oy + 3, 6, 2);
        px(ox, oy + 3, 1, 6);
        px(ox + 5, oy + 3, 1, 6);
        px(ox, oy + 8, 6, 1);
      case Retro95Glyph.arrowUp:
      case Retro95Glyph.arrowDown:
      case Retro95Glyph.arrowLeft:
      case Retro95Glyph.arrowRight:
        _arrow(px, cx, cy);
      case Retro95Glyph.check:
        // 7x7 tick.
        final double ox = cx - 3;
        final double oy = cy - 3;
        const List<int> tops = <int>[2, 3, 4, 3, 2, 1, 0];
        for (int col = 0; col < 7; col++) {
          px(ox + col, oy + tops[col], 1, 3);
        }
      case Retro95Glyph.help:
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: '?',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
        tp.dispose();
    }
  }

  void _arrow(
    void Function(double x, double y, [double w, double h]) px,
    double cx,
    double cy,
  ) {
    // A 7-wide, 4-tall solid triangle.
    for (int i = 0; i < 4; i++) {
      final double len = (7 - i * 2).toDouble();
      switch (glyph) {
        case Retro95Glyph.arrowUp:
          px(cx - 3 + i, cy + 1 - i, len, 1);
        case Retro95Glyph.arrowDown:
          px(cx - 3 + i, cy - 2 + i, len, 1);
        case Retro95Glyph.arrowLeft:
          px(cx + 1 - i, cy - 3 + i, 1, len);
        case Retro95Glyph.arrowRight:
          px(cx - 2 + i, cy - 3 + i, 1, len);
        case Retro95Glyph.close ||
            Retro95Glyph.minimize ||
            Retro95Glyph.maximize ||
            Retro95Glyph.restore ||
            Retro95Glyph.check ||
            Retro95Glyph.help:
          break;
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
