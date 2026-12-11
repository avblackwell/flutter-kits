import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// Glyphs drawn by [SketchIcon]. All are drawn in code, stroke by stroke.
enum SketchIcons {
  /// An ×.
  close,

  /// Three horizontal bars.
  menu,

  /// A plus sign.
  plus,

  /// A minus sign.
  minus,

  /// A check mark.
  check,

  /// A magnifying glass.
  search,

  /// A downward chevron.
  chevronDown,

  /// A rightward chevron.
  chevronRight,

  /// An arrow pointing left.
  arrowLeft,

  /// An arrow pointing right.
  arrowRight,

  /// A house.
  home,

  /// A head-and-shoulders figure.
  user,

  /// A five-pointed star.
  star,

  /// A heart.
  heart,

  /// A pencil.
  pencil,

  /// A trash can.
  trash,

  /// An info "i" in a circle.
  info,

  /// A warning triangle.
  warning,
}

/// A hand-drawn icon.
///
/// Size and colour come from the ambient [IconTheme], like [Icon].
class SketchIcon extends StatelessWidget {
  /// Creates an icon.
  const SketchIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final SketchIcons icon;

  /// Square size. Defaults to the [IconTheme] size.
  final double? size;

  /// Stroke colour. Defaults to the [IconTheme] colour.
  final Color? color;

  /// Label read by screen readers. Null hides the icon from them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final SketchThemeData theme = SketchTheme.of(context);
    final double s = size ?? iconTheme.size ?? 20;
    final Widget paint = SizedBox.square(
      dimension: s,
      child: CustomPaint(
        painter: _IconPainter(
          theme: theme,
          seed: icon.index * 31 + 7,
          icon: icon,
          color: color ?? iconTheme.color ?? theme.inkColor,
        ),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: paint);
    }
    return Semantics(label: semanticLabel, image: true, child: paint);
  }
}

class _IconPainter extends SketchPainter {
  _IconPainter({
    required super.theme,
    required super.seed,
    required this.icon,
    required this.color,
  });

  final SketchIcons icon;
  final Color color;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    // Draw on a 24 × 24 grid.
    final double k = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(k);
    final Sketcher s = Sketcher(seed: seed, roughness: theme.roughness * 0.6);
    final Path p = Path();
    Offset o(double x, double y) => Offset(x, y);
    switch (icon) {
      case SketchIcons.close:
        p.addPath(s.cross(const Rect.fromLTRB(6, 6, 18, 18)), Offset.zero);
      case SketchIcons.menu:
        s
          ..line(p, o(4, 7), o(20, 7))
          ..line(p, o(4, 12), o(20, 12))
          ..line(p, o(4, 17), o(20, 17));
      case SketchIcons.plus:
        s
          ..line(p, o(12, 4), o(12, 20), overshoot: 1)
          ..line(p, o(4, 12), o(20, 12), overshoot: 1);
      case SketchIcons.minus:
        s.line(p, o(4, 12), o(20, 12), overshoot: 1);
      case SketchIcons.check:
        p.addPath(s.checkMark(const Rect.fromLTRB(3, 4, 21, 20)), Offset.zero);
      case SketchIcons.search:
        p.addPath(
          s.roughen(Path()..addOval(const Rect.fromLTRB(4, 4, 16, 16))),
          Offset.zero,
        );
        s.line(p, o(14.5, 14.5), o(20, 20), overshoot: 1);
      case SketchIcons.chevronDown:
        s.polyline(p, <Offset>[o(6, 9), o(12, 15), o(18, 9)]);
      case SketchIcons.chevronRight:
        s.polyline(p, <Offset>[o(9, 6), o(15, 12), o(9, 18)]);
      case SketchIcons.arrowLeft:
        p.addPath(s.arrow(o(20, 12), o(4, 12), headLength: 7), Offset.zero);
      case SketchIcons.arrowRight:
        p.addPath(s.arrow(o(4, 12), o(20, 12), headLength: 7), Offset.zero);
      case SketchIcons.home:
        s.polyline(p, <Offset>[o(3, 12), o(12, 4), o(21, 12)], overshoot: 0.5);
        s.polyline(p, <Offset>[o(6, 10), o(6, 20), o(18, 20), o(18, 10)]);
        s.polyline(p, <Offset>[o(10, 20), o(10, 14), o(14, 14), o(14, 20)]);
      case SketchIcons.user:
        p.addPath(
          s.roughen(Path()..addOval(const Rect.fromLTRB(8, 3, 16, 11))),
          Offset.zero,
        );
        p.addPath(
          s.roughen(
            Path()
              ..moveTo(4, 21)
              ..quadraticBezierTo(4, 13, 12, 13)
              ..quadraticBezierTo(20, 13, 20, 21),
          ),
          Offset.zero,
        );
      case SketchIcons.star:
        final List<Offset> pts = <Offset>[];
        for (int i = 0; i < 6; i++) {
          final double a = -math.pi / 2 + i * 4 * math.pi / 5;
          pts.add(o(12 + 9 * math.cos(a), 12.5 + 9 * math.sin(a)));
        }
        s.polyline(p, pts, overshoot: 0.5);
      case SketchIcons.heart:
        p.addPath(
          s.roughen(
            Path()
              ..moveTo(12, 20)
              ..cubicTo(2, 13, 3, 4, 8.5, 4.5)
              ..cubicTo(11, 4.7, 12, 7, 12, 8)
              ..cubicTo(12, 7, 13, 4.7, 15.5, 4.5)
              ..cubicTo(21, 4, 22, 13, 12, 20)
              ..close(),
          ),
          Offset.zero,
        );
      case SketchIcons.pencil:
        s.polyline(p, <Offset>[
          o(4, 20),
          o(5, 15),
          o(16, 4),
          o(20, 8),
          o(9, 19),
          o(4, 20),
        ]);
        s.line(p, o(14, 6), o(18, 10));
      case SketchIcons.trash:
        s
          ..line(p, o(4, 7), o(20, 7), overshoot: 1)
          ..polyline(p, <Offset>[o(9, 7), o(10, 4), o(14, 4), o(15, 7)])
          ..polyline(p, <Offset>[o(6, 7), o(7, 21), o(17, 21), o(18, 7)])
          ..line(p, o(10, 10), o(10.5, 18))
          ..line(p, o(14, 10), o(13.5, 18));
      case SketchIcons.info:
        p.addPath(
          s.roughen(Path()..addOval(const Rect.fromLTRB(3, 3, 21, 21))),
          Offset.zero,
        );
        s
          ..line(p, o(12, 11), o(12, 17))
          ..line(p, o(12, 7.5), o(12, 8));
      case SketchIcons.warning:
        s.polyline(p, <Offset>[
          o(12, 3),
          o(22, 20),
          o(2, 20),
          o(12, 3),
        ], overshoot: 0.5);
        s
          ..line(p, o(12, 9), o(12, 14))
          ..line(p, o(12, 16.5), o(12, 17));
    }
    canvas
      ..drawPath(p, inkPaint(color, widthFactor: 1.6 / math.max(k, 0.5)))
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      oldDelegate.icon != icon ||
      oldDelegate.color != color ||
      oldDelegate.theme != theme;
}
