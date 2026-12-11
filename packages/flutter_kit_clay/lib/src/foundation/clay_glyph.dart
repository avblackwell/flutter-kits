import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The built-in set of rounded line glyphs, drawn in code on a 24 by 24 grid.
///
/// They are original shapes made for this kit, so the package needs no icon
/// font. Any [IconData] or widget can be used in their place.
enum ClayGlyphs {
  /// A tick.
  check,

  /// A cross.
  close,

  /// A plus sign.
  plus,

  /// A minus sign.
  minus,

  /// A downward chevron.
  chevronDown,

  /// A rightward chevron.
  chevronRight,

  /// Three stacked bars.
  menu,

  /// A magnifier.
  search,

  /// A heart.
  heart,

  /// A five-point star.
  star,

  /// A sun.
  sun,

  /// A crescent moon.
  moon,

  /// A house.
  home,

  /// A bell.
  bell,

  /// A person.
  person,

  /// A paper plane.
  send,
}

/// Draws one of the [ClayGlyphs].
///
/// Size and color default to the ambient [IconTheme].
class ClayGlyph extends StatelessWidget {
  /// Creates a glyph.
  const ClayGlyph(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final ClayGlyphs glyph;

  /// Edge length. Defaults to the ambient icon size.
  final double? size;

  /// Stroke color. Defaults to the ambient icon color.
  final Color? color;

  /// Stroke width on the 24 unit grid. Defaults to 2.4.
  final double? strokeWidth;

  /// Announced by screen readers. Leave null for decorative glyphs.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData icons = IconTheme.of(context);
    final double s = size ?? icons.size ?? 22;
    final Widget paint = CustomPaint(
      size: Size.square(s),
      painter: _GlyphPainter(
        glyph,
        color ?? icons.color ?? const Color(0xFF4A4250),
        strokeWidth ?? 2.4,
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: paint);
    return Semantics(label: semanticLabel, image: true, child: paint);
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, this.stroke);

  final ClayGlyphs glyph;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path path = Path();
    switch (glyph) {
      case ClayGlyphs.check:
        path
          ..moveTo(5, 12.5)
          ..lineTo(10, 17.5)
          ..lineTo(19, 7);
      case ClayGlyphs.close:
        path
          ..moveTo(6.5, 6.5)
          ..lineTo(17.5, 17.5)
          ..moveTo(17.5, 6.5)
          ..lineTo(6.5, 17.5);
      case ClayGlyphs.plus:
        path
          ..moveTo(12, 5)
          ..lineTo(12, 19)
          ..moveTo(5, 12)
          ..lineTo(19, 12);
      case ClayGlyphs.minus:
        path
          ..moveTo(5, 12)
          ..lineTo(19, 12);
      case ClayGlyphs.chevronDown:
        path
          ..moveTo(6, 9.5)
          ..lineTo(12, 15.5)
          ..lineTo(18, 9.5);
      case ClayGlyphs.chevronRight:
        path
          ..moveTo(9.5, 6)
          ..lineTo(15.5, 12)
          ..lineTo(9.5, 18);
      case ClayGlyphs.menu:
        for (final double y in <double>[7, 12, 17]) {
          path
            ..moveTo(5, y)
            ..lineTo(19, y);
        }
      case ClayGlyphs.search:
        path
          ..addOval(
            Rect.fromCircle(center: const Offset(10.5, 10.5), radius: 5.5),
          )
          ..moveTo(14.8, 14.8)
          ..lineTo(19, 19);
      case ClayGlyphs.heart:
        path
          ..moveTo(12, 19)
          ..cubicTo(4, 13.5, 3.5, 9, 5.5, 6.8)
          ..cubicTo(7.5, 4.6, 10.6, 5.2, 12, 8)
          ..cubicTo(13.4, 5.2, 16.5, 4.6, 18.5, 6.8)
          ..cubicTo(20.5, 9, 20, 13.5, 12, 19)
          ..close();
      case ClayGlyphs.star:
        for (int i = 0; i < 10; i++) {
          final double r = i.isEven ? 8 : 3.6;
          final double a = -math.pi / 2 + i * math.pi / 5;
          final Offset o = Offset(12 + r * math.cos(a), 12.6 + r * math.sin(a));
          i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
        }
        path.close();
      case ClayGlyphs.sun:
        path.addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 4));
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          path
            ..moveTo(12 + 7 * math.cos(a), 12 + 7 * math.sin(a))
            ..lineTo(12 + 9 * math.cos(a), 12 + 9 * math.sin(a));
        }
      case ClayGlyphs.moon:
        path.addPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(
              Rect.fromCircle(center: const Offset(12, 12.5), radius: 7.5),
            ),
            Path()..addOval(
              Rect.fromCircle(center: const Offset(16.5, 8.5), radius: 6),
            ),
          ),
          Offset.zero,
        );
      case ClayGlyphs.home:
        path
          ..moveTo(4.5, 11)
          ..lineTo(12, 4.8)
          ..lineTo(19.5, 11)
          ..moveTo(6.5, 9.5)
          ..lineTo(6.5, 19)
          ..lineTo(17.5, 19)
          ..lineTo(17.5, 9.5)
          ..moveTo(10.2, 19)
          ..lineTo(10.2, 14.5)
          ..lineTo(13.8, 14.5)
          ..lineTo(13.8, 19);
      case ClayGlyphs.bell:
        path
          ..moveTo(6, 16.5)
          ..lineTo(6, 11)
          ..cubicTo(6, 7.4, 8.6, 5, 12, 5)
          ..cubicTo(15.4, 5, 18, 7.4, 18, 11)
          ..lineTo(18, 16.5)
          ..close()
          ..moveTo(10, 19.5)
          ..lineTo(14, 19.5);
      case ClayGlyphs.person:
        path
          ..addOval(Rect.fromCircle(center: const Offset(12, 8.5), radius: 3.6))
          ..moveTo(5.5, 19.5)
          ..cubicTo(6.2, 15.6, 8.8, 13.8, 12, 13.8)
          ..cubicTo(15.2, 13.8, 17.8, 15.6, 18.5, 19.5);
      case ClayGlyphs.send:
        path
          ..moveTo(4.5, 11.5)
          ..lineTo(19.5, 5)
          ..lineTo(14, 19.5)
          ..lineTo(11.2, 13)
          ..close()
          ..moveTo(11.2, 13)
          ..lineTo(19.5, 5);
    }
    canvas
      ..drawPath(path, p)
      ..restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.stroke != stroke;
}
