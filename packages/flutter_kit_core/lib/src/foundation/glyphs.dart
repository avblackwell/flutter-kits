import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/kit_theme.dart';

/// The small line glyphs the shared widgets draw.
///
/// Glyphs are drawn in code in the current icon color, with the stroke
/// width and cap the active skin asks for, so they match each kit.
enum KitGlyph {
  /// A check mark.
  check,

  /// A downward chevron, for selects and accordions.
  chevronDown,

  /// A left chevron, for "previous".
  chevronLeft,

  /// A right chevron, for "next", breadcrumbs and submenus.
  chevronRight,

  /// An upward chevron.
  chevronUp,

  /// Up and down arrows, for sortable table columns.
  sort,

  /// A magnifying glass, for search fields.
  search,

  /// Three dots, for "more" and truncated lists.
  ellipsis,

  /// A calendar page, for date pickers.
  calendar,

  /// Two columns of dots, for drag handles.
  grip,

  /// A filled dot, for the chosen item in a radio-style menu.
  dot,

  /// A cross, for close buttons.
  close,

  /// A plus sign.
  plus,

  /// A minus sign, for indeterminate checkboxes.
  minus,

  /// A circled "i", for informational alerts.
  info,

  /// A warning triangle, for destructive alerts.
  warning,
}

/// Draws a [KitGlyph] in the ambient icon color and size.
class KitIcon extends StatelessWidget {
  /// Draws [glyph].
  const KitIcon(this.glyph, {super.key, this.size, this.color});

  /// The glyph.
  final KitGlyph glyph;

  /// The size. Defaults to the ambient [IconTheme] size.
  final double? size;

  /// The color. Defaults to the ambient [IconTheme] color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IconThemeData icons = IconTheme.of(context);
    final double side = size ?? icons.size ?? 16;
    final skin = KitTheme.of(context).skin;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: _GlyphPainter(
            glyph: glyph,
            color: color ?? icons.color ?? const Color(0xFF000000),
            strokeWidth: skin.glyphStrokeWidth,
            cap: skin.glyphStrokeCap,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<KitGlyph>('glyph', glyph));
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.strokeWidth,
    required this.cap,
  });

  final KitGlyph glyph;
  final Color color;
  final double strokeWidth;
  final StrokeCap cap;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    canvas.scale(s / 24);
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 24 / math.max(s, 1)
      ..strokeCap = cap
      ..strokeJoin = cap == StrokeCap.square
          ? StrokeJoin.miter
          : StrokeJoin.round;
    final Path path = Path();
    switch (glyph) {
      case KitGlyph.check:
        path
          ..moveTo(5, 12.5)
          ..lineTo(10, 17.5)
          ..lineTo(19, 7);
      case KitGlyph.chevronDown:
        path
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
      case KitGlyph.chevronLeft:
        path
          ..moveTo(15, 6)
          ..lineTo(9, 12)
          ..lineTo(15, 18);
      case KitGlyph.chevronRight:
        path
          ..moveTo(9, 6)
          ..lineTo(15, 12)
          ..lineTo(9, 18);
      case KitGlyph.chevronUp:
        path
          ..moveTo(6, 15)
          ..lineTo(12, 9)
          ..lineTo(18, 15);
      case KitGlyph.sort:
        path
          ..moveTo(8, 9)
          ..lineTo(12, 5)
          ..lineTo(16, 9)
          ..moveTo(8, 15)
          ..lineTo(12, 19)
          ..lineTo(16, 15);
      case KitGlyph.search:
        path
          ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 6.5))
          ..moveTo(16, 16)
          ..lineTo(20, 20);
      case KitGlyph.ellipsis:
        for (final double x in <double>[6, 12, 18]) {
          path.addOval(Rect.fromCircle(center: Offset(x, 12), radius: 0.6));
        }
      case KitGlyph.calendar:
        path
          ..addRect(const Rect.fromLTRB(4, 6, 20, 20))
          ..moveTo(4, 10.5)
          ..lineTo(20, 10.5)
          ..moveTo(8.5, 3.5)
          ..lineTo(8.5, 7.5)
          ..moveTo(15.5, 3.5)
          ..lineTo(15.5, 7.5);
      case KitGlyph.grip:
        for (final double x in <double>[9.5, 14.5]) {
          for (final double y in <double>[6, 12, 18]) {
            path.addOval(Rect.fromCircle(center: Offset(x, y), radius: 0.6));
          }
        }
      case KitGlyph.dot:
        canvas.drawCircle(const Offset(12, 12), 4, Paint()..color = color);
        return;
      case KitGlyph.close:
        path
          ..moveTo(6, 6)
          ..lineTo(18, 18)
          ..moveTo(18, 6)
          ..lineTo(6, 18);
      case KitGlyph.plus:
        path
          ..moveTo(12, 5)
          ..lineTo(12, 19)
          ..moveTo(5, 12)
          ..lineTo(19, 12);
      case KitGlyph.minus:
        path
          ..moveTo(6, 12)
          ..lineTo(18, 12);
      case KitGlyph.info:
        path
          ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9))
          ..moveTo(12, 11)
          ..lineTo(12, 16.5)
          ..moveTo(12, 7.5)
          ..lineTo(12, 7.6);
      case KitGlyph.warning:
        path
          ..moveTo(12, 3.5)
          ..lineTo(21, 19.5)
          ..lineTo(3, 19.5)
          ..close()
          ..moveTo(12, 10)
          ..lineTo(12, 14)
          ..moveTo(12, 16.8)
          ..lineTo(12, 16.9);
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.cap != cap;
}
