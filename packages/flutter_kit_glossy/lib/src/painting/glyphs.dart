import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The set of simple vector glyphs drawn by [GlossyGlyph].
///
/// They are drawn in code so the kit needs no icon font or bitmap assets.
enum GlossyGlyphs {
  /// A diagonal cross.
  close,

  /// A horizontal bar.
  minus,

  /// A plus sign.
  plus,

  /// A check mark.
  check,

  /// A downward chevron.
  chevronDown,

  /// A rightward chevron.
  chevronRight,

  /// A leftward chevron.
  chevronLeft,

  /// A magnifying glass.
  search,

  /// A five-pointed star.
  star,

  /// A musical note.
  note,

  /// A play triangle.
  play,

  /// A heart.
  heart,

  /// A gear-like cog.
  settings,

  /// A folder.
  folder,
}

/// A vector glyph that sizes and colors itself from the ambient [IconTheme].
class GlossyGlyph extends StatelessWidget {
  /// Creates a glyph.
  const GlossyGlyph(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final GlossyGlyphs glyph;

  /// Edge length; defaults to [IconThemeData.size] or 20.
  final double? size;

  /// Stroke and fill color; defaults to [IconThemeData.color].
  final Color? color;

  /// Accessible description. Leave null for decorative glyphs.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final s = size ?? iconTheme.size ?? 20;
    final c = color ?? iconTheme.color ?? const Color(0xFF000000);
    final painted = SizedBox.square(
      dimension: s,
      child: CustomPaint(painter: _GlyphPainter(glyph, c)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painted);
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final GlossyGlyphs glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, w * 0.12)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    Offset p(double x, double y) => Offset(x * w, y * size.height);

    switch (glyph) {
      case GlossyGlyphs.close:
        canvas
          ..drawLine(p(.25, .25), p(.75, .75), stroke)
          ..drawLine(p(.75, .25), p(.25, .75), stroke);
      case GlossyGlyphs.minus:
        canvas.drawLine(p(.22, .5), p(.78, .5), stroke);
      case GlossyGlyphs.plus:
        canvas
          ..drawLine(p(.22, .5), p(.78, .5), stroke)
          ..drawLine(p(.5, .22), p(.5, .78), stroke);
      case GlossyGlyphs.check:
        canvas.drawPath(
          Path()
            ..moveTo(p(.2, .52).dx, p(.2, .52).dy)
            ..lineTo(p(.42, .74).dx, p(.42, .74).dy)
            ..lineTo(p(.8, .28).dx, p(.8, .28).dy),
          stroke,
        );
      case GlossyGlyphs.chevronDown:
        _poly(canvas, stroke, <Offset>[p(.25, .38), p(.5, .64), p(.75, .38)]);
      case GlossyGlyphs.chevronRight:
        _poly(canvas, stroke, <Offset>[p(.38, .25), p(.64, .5), p(.38, .75)]);
      case GlossyGlyphs.chevronLeft:
        _poly(canvas, stroke, <Offset>[p(.62, .25), p(.36, .5), p(.62, .75)]);
      case GlossyGlyphs.search:
        canvas
          ..drawCircle(p(.43, .43), w * 0.24, stroke)
          ..drawLine(p(.61, .61), p(.8, .8), stroke);
      case GlossyGlyphs.star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 0.42 : 0.18;
          final a = -math.pi / 2 + i * math.pi / 5;
          final pt = p(0.5 + r * math.cos(a), 0.53 + r * math.sin(a));
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(path..close(), fill);
      case GlossyGlyphs.note:
        canvas
          ..drawOval(
            Rect.fromCenter(
              center: p(.36, .74),
              width: w * .3,
              height: w * .22,
            ),
            fill,
          )
          ..drawLine(p(.49, .72), p(.49, .2), stroke)
          ..drawLine(p(.49, .2), p(.74, .3), stroke);
      case GlossyGlyphs.play:
        canvas.drawPath(
          Path()
            ..moveTo(p(.32, .2).dx, p(.32, .2).dy)
            ..lineTo(p(.8, .5).dx, p(.8, .5).dy)
            ..lineTo(p(.32, .8).dx, p(.32, .8).dy)
            ..close(),
          fill,
        );
      case GlossyGlyphs.heart:
        final path = Path()
          ..moveTo(p(.5, .82).dx, p(.5, .82).dy)
          ..cubicTo(
            p(.1, .55).dx,
            p(.1, .55).dy,
            p(.12, .18).dx,
            p(.12, .18).dy,
            p(.5, .32).dx,
            p(.5, .32).dy,
          )
          ..cubicTo(
            p(.88, .18).dx,
            p(.88, .18).dy,
            p(.9, .55).dx,
            p(.9, .55).dy,
            p(.5, .82).dx,
            p(.5, .82).dy,
          )
          ..close();
        canvas.drawPath(path, fill);
      case GlossyGlyphs.settings:
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            p(0.5 + 0.22 * math.cos(a), 0.5 + 0.22 * math.sin(a)),
            p(0.5 + 0.38 * math.cos(a), 0.5 + 0.38 * math.sin(a)),
            stroke,
          );
        }
        canvas.drawCircle(p(.5, .5), w * 0.2, stroke);
      case GlossyGlyphs.folder:
        canvas.drawPath(
          Path()
            ..moveTo(p(.15, .3).dx, p(.15, .3).dy)
            ..lineTo(p(.4, .3).dx, p(.4, .3).dy)
            ..lineTo(p(.48, .38).dx, p(.48, .38).dy)
            ..lineTo(p(.85, .38).dx, p(.85, .38).dy)
            ..lineTo(p(.85, .76).dx, p(.85, .76).dy)
            ..lineTo(p(.15, .76).dx, p(.15, .76).dy)
            ..close(),
          fill,
        );
    }
  }

  void _poly(Canvas canvas, Paint paint, List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final pt in points.skip(1)) {
      path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
