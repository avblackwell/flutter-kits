import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Simple line glyphs drawn in code, so the kit needs no icon font.
enum SkeuoGlyph {
  /// A plus sign.
  add,

  /// A minus sign.
  remove,

  /// A check mark.
  check,

  /// A diagonal cross.
  close,

  /// A right-pointing triangle.
  play,

  /// Two vertical bars.
  pause,

  /// A downward chevron.
  chevronDown,

  /// A right chevron.
  chevronRight,

  /// Three horizontal lines.
  menu,

  /// A five-pointed star.
  star,

  /// A circle with a pointer, like a compass.
  compass,

  /// An envelope.
  mail,
}

/// Draws a [SkeuoGlyph].
///
/// Color and size come from the ambient [IconTheme] unless given.
class SkeuoIcon extends StatelessWidget {
  /// Creates a glyph.
  const SkeuoIcon(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The glyph to draw.
  final SkeuoGlyph glyph;

  /// Square size; defaults to the [IconTheme] size or 20.
  final double? size;

  /// Stroke color; defaults to the [IconTheme] color, then the text color.
  final Color? color;

  /// Label for screen readers. Decorative glyphs should leave this null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final double s = size ?? iconTheme.size ?? 20;
    final Color c =
        color ??
        iconTheme.color ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFF000000);
    final Widget painted = CustomPaint(
      size: Size.square(s),
      painter: _GlyphPainter(glyph, c),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final SkeuoGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, s / 11)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset o(double x, double y) => Offset(x * s, y * s);
    final Path path = Path();
    void line(double x1, double y1, double x2, double y2) => path
      ..moveTo(x1 * s, y1 * s)
      ..lineTo(x2 * s, y2 * s);
    switch (glyph) {
      case SkeuoGlyph.add:
        line(0.5, 0.2, 0.5, 0.8);
        line(0.2, 0.5, 0.8, 0.5);
      case SkeuoGlyph.remove:
        line(0.2, 0.5, 0.8, 0.5);
      case SkeuoGlyph.check:
        path
          ..moveTo(0.2 * s, 0.52 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
      case SkeuoGlyph.close:
        line(0.25, 0.25, 0.75, 0.75);
        line(0.75, 0.25, 0.25, 0.75);
      case SkeuoGlyph.play:
        path
          ..moveTo(0.32 * s, 0.2 * s)
          ..lineTo(0.8 * s, 0.5 * s)
          ..lineTo(0.32 * s, 0.8 * s)
          ..close();
        p.style = PaintingStyle.fill;
      case SkeuoGlyph.pause:
        line(0.36, 0.22, 0.36, 0.78);
        line(0.64, 0.22, 0.64, 0.78);
      case SkeuoGlyph.chevronDown:
        path
          ..moveTo(0.25 * s, 0.38 * s)
          ..lineTo(0.5 * s, 0.63 * s)
          ..lineTo(0.75 * s, 0.38 * s);
      case SkeuoGlyph.chevronRight:
        path
          ..moveTo(0.38 * s, 0.25 * s)
          ..lineTo(0.63 * s, 0.5 * s)
          ..lineTo(0.38 * s, 0.75 * s);
      case SkeuoGlyph.menu:
        line(0.2, 0.3, 0.8, 0.3);
        line(0.2, 0.5, 0.8, 0.5);
        line(0.2, 0.7, 0.8, 0.7);
      case SkeuoGlyph.star:
        for (int i = 0; i < 5; i++) {
          final double a = -math.pi / 2 + i * 4 * math.pi / 5;
          final Offset pt = o(0.5, 0.54) + Offset.fromDirection(a, 0.36 * s);
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
      case SkeuoGlyph.compass:
        path
          ..addOval(Rect.fromCircle(center: o(0.5, 0.5), radius: 0.34 * s))
          ..moveTo(0.5 * s, 0.26 * s)
          ..lineTo(0.58 * s, 0.5 * s)
          ..lineTo(0.5 * s, 0.74 * s)
          ..lineTo(0.42 * s, 0.5 * s)
          ..close();
      case SkeuoGlyph.mail:
        path
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(0.15 * s, 0.27 * s, 0.85 * s, 0.73 * s),
              Radius.circular(0.04 * s),
            ),
          )
          ..moveTo(0.15 * s, 0.29 * s)
          ..lineTo(0.5 * s, 0.53 * s)
          ..lineTo(0.85 * s, 0.29 * s);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
