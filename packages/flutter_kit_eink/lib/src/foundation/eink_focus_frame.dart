import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';

/// Draws the kit's keyboard focus indicator around [child]: a solid ink
/// frame offset outside the control, so it never shifts layout or hides the
/// control's own outline.
class EinkFocusFrame extends StatelessWidget {
  /// Wraps [child] with a focus frame shown while [focused] is true.
  const EinkFocusFrame({
    super.key,
    required this.focused,
    required this.child,
    this.gap = 3,
  });

  /// Whether to show the frame.
  final bool focused;

  /// Distance between the child's bounds and the frame.
  final double gap;

  /// The framed control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!focused) {
      return child;
    }
    final theme = EinkTheme.of(context);
    return CustomPaint(
      foregroundPainter: _FramePainter(
        color: theme.ink,
        width: theme.focusWidth,
        gap: gap,
      ),
      child: child,
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.color,
    required this.width,
    required this.gap,
  });

  final Color color;
  final double width;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(gap + width / 2);
    canvas.drawRect(
      rect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.color != color || old.width != width || old.gap != gap;
}
