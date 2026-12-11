import 'package:flutter/widgets.dart';

import '../theme/cyber_theme.dart';

/// Draws the kit's keyboard focus indicator around [child] when [visible].
class CyberFocusBrackets extends StatelessWidget {
  /// Creates focus brackets.
  const CyberFocusBrackets({
    super.key,
    required this.visible,
    required this.color,
    required this.child,
  });

  /// Whether the brackets are shown.
  final bool visible;

  /// Bracket color, usually [CyberThemeData.accent].
  final Color color;

  /// The focused widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: visible ? CyberFocusPainter(color: color) : null,
      child: child,
    );
  }
}

/// Paints the kit's keyboard focus indicator: four corner brackets drawn just
/// outside the widget bounds.
class CyberFocusPainter extends CustomPainter {
  /// Creates a focus painter.
  const CyberFocusPainter({required this.color, this.gap = 4, this.length = 8});

  /// Bracket color.
  final Color color;

  /// Distance outside the bounds.
  final double gap;

  /// Bracket arm length.
  final double length;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final Rect r = (Offset.zero & size).inflate(gap);
    final Path path = Path()
      ..moveTo(r.left, r.top + length)
      ..lineTo(r.left, r.top)
      ..lineTo(r.left + length, r.top)
      ..moveTo(r.right - length, r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.right, r.top + length)
      ..moveTo(r.right, r.bottom - length)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.right - length, r.bottom)
      ..moveTo(r.left + length, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..lineTo(r.left, r.bottom - length);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(CyberFocusPainter old) =>
      old.color != color || old.gap != gap || old.length != length;
}
