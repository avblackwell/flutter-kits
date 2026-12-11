import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The line icons that ship with the glass kit.
///
/// The kit depends only on `package:flutter/widgets.dart`, so it cannot use
/// the Material icon font. These glyphs are original, drawn with paths on a
/// 24×24 grid with rounded 1.8px strokes to match the soft glass look.
enum GlassIcons {
  /// A check mark.
  check,

  /// A cross, for closing and clearing.
  close,

  /// A plus sign.
  plus,

  /// A minus sign.
  minus,

  /// A downward chevron, for expanding and dropdowns.
  chevronDown,

  /// A rightward chevron, for navigation.
  chevronRight,

  /// A leftward chevron, for going back.
  chevronLeft,

  /// A magnifying glass.
  search,

  /// A house.
  home,

  /// A person.
  person,

  /// A heart.
  heart,

  /// A five-pointed star.
  star,

  /// A bell.
  bell,

  /// A cog for settings.
  settings,

  /// A trash can.
  trash,

  /// A pencil.
  edit,

  /// Three stacked lines.
  menu,

  /// Three horizontal dots.
  more,

  /// A letter i in a circle.
  info,

  /// A sun.
  sun,

  /// A crescent moon.
  moon,

  /// An open eye.
  eye,

  /// A paper plane, for sending.
  send,

  /// A cloud.
  cloud,
}

/// Paints one of the kit's [GlassIcons].
///
/// Color and size come from the ambient [IconTheme] unless given, so a
/// [GlassIcon] placed in a glass button automatically picks up the button's
/// foreground color.
class GlassIcon extends StatelessWidget {
  /// Creates a glass icon.
  const GlassIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Which glyph to paint.
  final GlassIcons icon;

  /// The width and height of the icon. Defaults to [IconThemeData.size].
  final double? size;

  /// The stroke color. Defaults to [IconThemeData.color].
  final Color? color;

  /// A description for assistive technology. Leave null for decorative
  /// icons, which are then excluded from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final double resolvedSize = size ?? iconTheme.size ?? 24;
    final Color resolvedColor =
        color ?? iconTheme.color ?? const Color(0xFF000000);
    final Widget painted = SizedBox.square(
      dimension: resolvedSize,
      child: CustomPaint(painter: _GlyphPainter(icon, resolvedColor)),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.icon, this.color);

  final GlassIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()..color = color;

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke);
    void poly(List<double> pts, {bool close = false}) {
      final Path path = Path()..moveTo(pts[0], pts[1]);
      for (int i = 2; i < pts.length; i += 2) {
        path.lineTo(pts[i], pts[i + 1]);
      }
      if (close) {
        path.close();
      }
      canvas.drawPath(path, stroke);
    }

    switch (icon) {
      case GlassIcons.check:
        poly(<double>[5, 12.5, 10, 17.5, 19, 7]);
      case GlassIcons.close:
        line(6, 6, 18, 18);
        line(18, 6, 6, 18);
      case GlassIcons.plus:
        line(12, 5, 12, 19);
        line(5, 12, 19, 12);
      case GlassIcons.minus:
        line(5, 12, 19, 12);
      case GlassIcons.chevronDown:
        poly(<double>[6, 9, 12, 15, 18, 9]);
      case GlassIcons.chevronRight:
        poly(<double>[9, 6, 15, 12, 9, 18]);
      case GlassIcons.chevronLeft:
        poly(<double>[15, 6, 9, 12, 15, 18]);
      case GlassIcons.search:
        canvas.drawCircle(const Offset(10.5, 10.5), 6, stroke);
        line(15, 15, 20, 20);
      case GlassIcons.home:
        poly(<double>[4, 11, 12, 4, 20, 11]);
        poly(<double>[6, 9.5, 6, 20, 18, 20, 18, 9.5]);
        poly(<double>[10, 20, 10, 15, 14, 15, 14, 20]);
      case GlassIcons.person:
        canvas.drawCircle(const Offset(12, 8), 4, stroke);
        canvas.drawArc(
          const Rect.fromLTWH(4.5, 13.5, 15, 13),
          math.pi,
          math.pi,
          false,
          stroke,
        );
      case GlassIcons.heart:
        final Path heart = Path()
          ..moveTo(12, 20)
          ..cubicTo(4, 14.5, 3, 11, 3.5, 8.5)
          ..cubicTo(4.2, 5, 9, 3.8, 12, 7.5)
          ..cubicTo(15, 3.8, 19.8, 5, 20.5, 8.5)
          ..cubicTo(21, 11, 20, 14.5, 12, 20)
          ..close();
        canvas.drawPath(heart, stroke);
      case GlassIcons.star:
        final List<double> pts = <double>[];
        for (int i = 0; i < 10; i++) {
          final double r = i.isEven ? 8.5 : 3.8;
          final double a = -math.pi / 2 + i * math.pi / 5;
          pts
            ..add(12 + r * math.cos(a))
            ..add(12.6 + r * math.sin(a));
        }
        poly(pts, close: true);
      case GlassIcons.bell:
        final Path bell = Path()
          ..moveTo(6, 17)
          ..lineTo(6, 11)
          ..cubicTo(6, 7.5, 8.5, 5, 12, 5)
          ..cubicTo(15.5, 5, 18, 7.5, 18, 11)
          ..lineTo(18, 17);
        canvas.drawPath(bell, stroke);
        line(4.5, 17, 19.5, 17);
        canvas.drawArc(
          const Rect.fromLTWH(10, 18, 4, 3),
          0,
          math.pi,
          false,
          stroke,
        );
      case GlassIcons.settings:
        canvas.drawCircle(const Offset(12, 12), 3, stroke);
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          line(
            12 + 5.5 * math.cos(a),
            12 + 5.5 * math.sin(a),
            12 + 8 * math.cos(a),
            12 + 8 * math.sin(a),
          );
        }
        canvas.drawCircle(const Offset(12, 12), 5.5, stroke);
      case GlassIcons.trash:
        line(4.5, 7, 19.5, 7);
        poly(<double>[9.5, 7, 9.5, 4.5, 14.5, 4.5, 14.5, 7]);
        poly(<double>[6.5, 7, 7.5, 20, 16.5, 20, 17.5, 7]);
        line(10.5, 10.5, 10.5, 16.5);
        line(13.5, 10.5, 13.5, 16.5);
      case GlassIcons.edit:
        poly(<double>[
          5,
          19,
          5.8,
          15.2,
          15.5,
          5.5,
          18.5,
          8.5,
          8.8,
          18.2,
        ], close: true);
        line(13.5, 7.5, 16.5, 10.5);
      case GlassIcons.menu:
        line(5, 7, 19, 7);
        line(5, 12, 19, 12);
        line(5, 17, 19, 17);
      case GlassIcons.more:
        for (final double x in <double>[6, 12, 18]) {
          canvas.drawCircle(Offset(x, 12), 1.6, fill);
        }
      case GlassIcons.info:
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        line(12, 11, 12, 16.5);
        canvas.drawCircle(const Offset(12, 7.8), 1.1, fill);
      case GlassIcons.sun:
        canvas.drawCircle(const Offset(12, 12), 4, stroke);
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          line(
            12 + 6.5 * math.cos(a),
            12 + 6.5 * math.sin(a),
            12 + 8.5 * math.cos(a),
            12 + 8.5 * math.sin(a),
          );
        }
      case GlassIcons.moon:
        final Path moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(11.5, 12.5), radius: 8),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(16.5, 8.5), radius: 6.5),
          ),
        );
        canvas.drawPath(moon, stroke);
      case GlassIcons.eye:
        final Path eye = Path()
          ..moveTo(3, 12)
          ..quadraticBezierTo(12, 3, 21, 12)
          ..quadraticBezierTo(12, 21, 3, 12)
          ..close();
        canvas.drawPath(eye, stroke);
        canvas.drawCircle(const Offset(12, 12), 2.6, stroke);
      case GlassIcons.send:
        poly(<double>[4, 11, 20, 4, 14, 20, 11, 13], close: true);
        line(11, 13, 20, 4);
      case GlassIcons.cloud:
        final Path cloud = Path()
          ..moveTo(7, 18)
          ..arcToPoint(
            const Offset(7.5, 10.5),
            radius: const Radius.circular(3.8),
          )
          ..arcToPoint(
            const Offset(16.5, 9.5),
            radius: const Radius.circular(5),
          )
          ..arcToPoint(const Offset(17, 18), radius: const Radius.circular(4.2))
          ..close();
        canvas.drawPath(cloud, stroke);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
