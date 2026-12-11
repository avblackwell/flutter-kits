import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';

/// The kit's original line glyphs, drawn in code so they stay crisp at any
/// size and on any panel.
enum EinkGlyphs {
  /// A tick mark.
  check,

  /// A diagonal cross, used for close and dismiss.
  close,

  /// A horizontal bar.
  minus,

  /// A plus sign.
  plus,

  /// Points left.
  chevronLeft,

  /// Points right.
  chevronRight,

  /// Points up.
  chevronUp,

  /// Points down.
  chevronDown,

  /// Three stacked lines.
  menu,

  /// Three dots.
  more,

  /// A lens with a handle.
  search,

  /// A ribbon bookmark.
  bookmark,

  /// An open book.
  book,

  /// A sun, for the day palette.
  sun,

  /// A crescent, for the night palette.
  moon,

  /// A small filled square, used as a bullet.
  bullet,
}

/// Paints one of [EinkGlyphs].
///
/// Glyphs are decorative unless [semanticLabel] is set.
class EinkGlyph extends StatelessWidget {
  /// Creates a glyph.
  const EinkGlyph(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final EinkGlyphs glyph;

  /// Edge length; defaults to the ambient [IconTheme] size or 20.
  final double? size;

  /// Stroke colour; defaults to the ambient [IconTheme] colour or ink.
  final Color? color;

  /// Announced by screen readers. Leave null for decorative glyphs.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final theme = EinkTheme.of(context);
    final double s = size ?? iconTheme.size ?? 20;
    final Widget painted = CustomPaint(
      size: Size.square(s),
      painter: _GlyphPainter(
        glyph: glyph,
        color: color ?? iconTheme.color ?? theme.ink,
        stroke: math.max(1.5, s / 12),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.stroke,
  });

  final EinkGlyphs glyph;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    Offset p(double x, double y) => Offset(x * w, y * w);
    final line = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()..color = color;

    void poly(List<Offset> pts, {bool close = false}) {
      final path = Path()..addPolygon(pts, close);
      canvas.drawPath(path, line);
    }

    switch (glyph) {
      case EinkGlyphs.check:
        poly(<Offset>[p(.2, .52), p(.42, .74), p(.82, .28)]);
      case EinkGlyphs.close:
        canvas
          ..drawLine(p(.25, .25), p(.75, .75), line)
          ..drawLine(p(.75, .25), p(.25, .75), line);
      case EinkGlyphs.minus:
        canvas.drawLine(p(.22, .5), p(.78, .5), line);
      case EinkGlyphs.plus:
        canvas
          ..drawLine(p(.22, .5), p(.78, .5), line)
          ..drawLine(p(.5, .22), p(.5, .78), line);
      case EinkGlyphs.chevronLeft:
        poly(<Offset>[p(.62, .22), p(.34, .5), p(.62, .78)]);
      case EinkGlyphs.chevronRight:
        poly(<Offset>[p(.38, .22), p(.66, .5), p(.38, .78)]);
      case EinkGlyphs.chevronUp:
        poly(<Offset>[p(.22, .62), p(.5, .34), p(.78, .62)]);
      case EinkGlyphs.chevronDown:
        poly(<Offset>[p(.22, .38), p(.5, .66), p(.78, .38)]);
      case EinkGlyphs.menu:
        for (final double y in <double>[.28, .5, .72]) {
          canvas.drawLine(p(.2, y), p(.8, y), line);
        }
      case EinkGlyphs.more:
        for (final double x in <double>[.25, .5, .75]) {
          canvas.drawRect(
            Rect.fromCenter(
              center: p(x, .5),
              width: stroke * 1.6,
              height: stroke * 1.6,
            ),
            fill,
          );
        }
      case EinkGlyphs.search:
        canvas
          ..drawCircle(p(.43, .43), w * .22, line)
          ..drawLine(p(.6, .6), p(.8, .8), line);
      case EinkGlyphs.bookmark:
        poly(<Offset>[
          p(.3, .18),
          p(.7, .18),
          p(.7, .82),
          p(.5, .64),
          p(.3, .82),
        ], close: true);
      case EinkGlyphs.book:
        poly(<Offset>[
          p(.5, .3),
          p(.14, .24),
          p(.14, .76),
          p(.5, .82),
          p(.86, .76),
          p(.86, .24),
          p(.5, .3),
        ]);
        canvas.drawLine(p(.5, .3), p(.5, .82), line);
      case EinkGlyphs.sun:
        canvas.drawCircle(p(.5, .5), w * .16, line);
        for (var i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          final Offset d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(
            p(.5, .5) + d * w * .28,
            p(.5, .5) + d * w * .4,
            line,
          );
        }
      case EinkGlyphs.moon:
        final outer = Path()
          ..addOval(Rect.fromCircle(center: p(.5, .5), radius: w * .32));
        final inner = Path()
          ..addOval(Rect.fromCircle(center: p(.64, .4), radius: w * .26));
        canvas.drawPath(
          Path.combine(PathOperation.difference, outer, inner),
          line,
        );
      case EinkGlyphs.bullet:
        canvas.drawRect(
          Rect.fromCenter(center: p(.5, .5), width: w * .28, height: w * .28),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.stroke != stroke;
}
