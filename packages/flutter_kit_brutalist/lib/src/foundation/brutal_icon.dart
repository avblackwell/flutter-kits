import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The glyphs drawn by [BrutalIcon]. They are painted in code with thick,
/// square-capped strokes so the kit needs no icon font or image assets.
enum BrutalIcons {
  /// A check mark.
  check,

  /// An X.
  close,

  /// A plus sign.
  plus,

  /// A minus sign.
  minus,

  /// A downward chevron.
  chevronDown,

  /// A rightward chevron.
  chevronRight,

  /// A leftward chevron.
  chevronLeft,

  /// A right-pointing arrow.
  arrowRight,

  /// Three stacked bars.
  menu,

  /// A magnifying glass.
  search,

  /// A five-point star.
  star,

  /// A heart.
  heart,

  /// A lightning bolt.
  bolt,

  /// An "i" in a square.
  info,

  /// An exclamation mark in a triangle.
  warning,

  /// Three dots in a row.
  more,
}

/// Draws one of the [BrutalIcons].
///
/// Size and color default to the ambient [IconTheme]. Give a
/// [semanticLabel] when the icon carries meaning on its own; otherwise it is
/// excluded from the semantics tree.
class BrutalIcon extends StatelessWidget {
  /// Creates an icon.
  const BrutalIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The glyph to draw.
  final BrutalIcons icon;

  /// The edge length of the square icon.
  final double? size;

  /// The stroke and fill color.
  final Color? color;

  /// A description for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final double s = size ?? iconTheme.size ?? 22;
    final Color c = color ?? iconTheme.color ?? const Color(0xFF000000);
    final Widget painted = SizedBox.square(
      dimension: s,
      child: CustomPaint(painter: _IconPainter(icon, c)),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  final BrutalIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, u * 0.15)
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()..color = color;
    Offset p(double x, double y) => Offset(x * u, y * u);
    Path poly(List<Offset> points, {bool close = false}) {
      final path = Path()..addPolygon(points, close);
      return path;
    }

    switch (icon) {
      case BrutalIcons.check:
        canvas.drawPath(
          poly(<Offset>[p(.18, .52), p(.4, .74), p(.82, .28)]),
          stroke,
        );
      case BrutalIcons.close:
        canvas
          ..drawLine(p(.24, .24), p(.76, .76), stroke)
          ..drawLine(p(.76, .24), p(.24, .76), stroke);
      case BrutalIcons.plus:
        canvas
          ..drawLine(p(.5, .2), p(.5, .8), stroke)
          ..drawLine(p(.2, .5), p(.8, .5), stroke);
      case BrutalIcons.minus:
        canvas.drawLine(p(.2, .5), p(.8, .5), stroke);
      case BrutalIcons.chevronDown:
        canvas.drawPath(
          poly(<Offset>[p(.22, .38), p(.5, .66), p(.78, .38)]),
          stroke,
        );
      case BrutalIcons.chevronRight:
        canvas.drawPath(
          poly(<Offset>[p(.38, .22), p(.66, .5), p(.38, .78)]),
          stroke,
        );
      case BrutalIcons.chevronLeft:
        canvas.drawPath(
          poly(<Offset>[p(.62, .22), p(.34, .5), p(.62, .78)]),
          stroke,
        );
      case BrutalIcons.arrowRight:
        canvas
          ..drawLine(p(.16, .5), p(.78, .5), stroke)
          ..drawPath(
            poly(<Offset>[p(.54, .26), p(.8, .5), p(.54, .74)]),
            stroke,
          );
      case BrutalIcons.menu:
        for (final double y in <double>[.26, .5, .74]) {
          canvas.drawLine(p(.18, y), p(.82, y), stroke);
        }
      case BrutalIcons.search:
        canvas
          ..drawRect(Rect.fromPoints(p(.16, .16), p(.58, .58)), stroke)
          ..drawLine(p(.62, .62), p(.84, .84), stroke);
      case BrutalIcons.star:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final double r = i.isEven ? .46 : .2;
          final double a = -math.pi / 2 + i * math.pi / 5;
          final Offset pt = p(.5 + r * math.cos(a), .54 + r * math.sin(a));
          i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(star..close(), fill);
      case BrutalIcons.heart:
        final heart = Path()
          ..moveTo(.5 * u, .86 * u)
          ..lineTo(.1 * u, .46 * u)
          ..lineTo(.1 * u, .26 * u)
          ..lineTo(.26 * u, .12 * u)
          ..lineTo(.4 * u, .12 * u)
          ..lineTo(.5 * u, .24 * u)
          ..lineTo(.6 * u, .12 * u)
          ..lineTo(.74 * u, .12 * u)
          ..lineTo(.9 * u, .26 * u)
          ..lineTo(.9 * u, .46 * u)
          ..close();
        canvas.drawPath(heart, fill);
      case BrutalIcons.bolt:
        canvas.drawPath(
          poly(<Offset>[
            p(.58, .06),
            p(.18, .56),
            p(.46, .56),
            p(.38, .94),
            p(.82, .4),
            p(.52, .4),
          ], close: true),
          fill,
        );
      case BrutalIcons.info:
        canvas
          ..drawRect(Rect.fromPoints(p(.12, .12), p(.88, .88)), stroke)
          ..drawRect(Rect.fromPoints(p(.43, .26), p(.57, .38)), fill)
          ..drawRect(Rect.fromPoints(p(.43, .46), p(.57, .74)), fill);
      case BrutalIcons.warning:
        canvas
          ..drawPath(
            poly(<Offset>[p(.5, .1), p(.92, .86), p(.08, .86)], close: true),
            stroke,
          )
          ..drawRect(Rect.fromPoints(p(.44, .36), p(.56, .6)), fill)
          ..drawRect(Rect.fromPoints(p(.44, .67), p(.56, .77)), fill);
      case BrutalIcons.more:
        for (final double x in <double>[.2, .5, .8]) {
          canvas.drawRect(
            Rect.fromCenter(center: p(x, .5), width: u * .16, height: u * .16),
            fill,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}
