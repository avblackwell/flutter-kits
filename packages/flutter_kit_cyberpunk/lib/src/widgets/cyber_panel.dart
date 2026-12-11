import 'package:flutter/widgets.dart';

import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';

/// A chamfered HUD frame: the base surface for grouping content.
///
/// Draws a translucent fill, a neon outline with glow, optional corner
/// brackets and an optional tab-style [title] on the top edge.
class CyberPanel extends StatelessWidget {
  /// Creates a panel.
  const CyberPanel({
    super.key,
    required this.child,
    this.title,
    this.tone = CyberTone.primary,
    this.padding = const EdgeInsets.all(16),
    this.corners = ChamferCorners.diagonal,
    this.brackets = true,
    this.raised = false,
    this.glow = true,
  });

  /// Panel contents.
  final Widget child;

  /// Optional header label, drawn in a tab on the top edge. Also used as the
  /// semantic label of the group.
  final String? title;

  /// Outline color role.
  final CyberTone tone;

  /// Inner padding around [child].
  final EdgeInsetsGeometry padding;

  /// Which corners are cut.
  final ChamferCorners corners;

  /// Whether to draw L-shaped brackets just outside the uncut corners.
  final bool brackets;

  /// Whether to use [CyberThemeData.surfaceRaised] instead of
  /// [CyberThemeData.surface].
  final bool raised;

  /// Whether the outline glows.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = tone.resolve(theme);
    final TextDirection dir =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    Widget body = DecoratedBox(
      decoration: ShapeDecoration(
        color: (raised ? theme.surfaceRaised : theme.surface).withValues(
          alpha: 0.92,
        ),
        shape: ChamferBorder(
          side: BorderSide(color: color, width: theme.borderWidth),
          cut: theme.cutSize,
          corners: corners,
        ),
        shadows: glow ? theme.glow(color, strength: 0.6) : null,
      ),
      child: Padding(
        padding: padding.add(EdgeInsets.only(top: title == null ? 0 : 14)),
        child: child,
      ),
    );

    if (brackets) {
      body = CustomPaint(
        foregroundPainter: _BracketPainter(
          color: color,
          width: theme.borderWidth + 0.5,
          corners: dir == TextDirection.rtl ? corners.flipped : corners,
        ),
        child: body,
      );
    }

    if (title != null) {
      body = Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: <Widget>[
          body,
          PositionedDirectional(
            top: -1,
            start: theme.cutSize + 8,
            child: ExcludeSemantics(
              child: _TitleTab(text: title!, color: color, theme: theme),
            ),
          ),
        ],
      );
    }

    return Semantics(
      container: true,
      label: title,
      explicitChildNodes: true,
      child: body,
    );
  }
}

class _TitleTab extends StatelessWidget {
  const _TitleTab({
    required this.text,
    required this.color,
    required this.theme,
  });

  final String text;
  final Color color;
  final CyberThemeData theme;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: const ChamferBorder(
          cut: 6,
          corners: ChamferCorners.antiDiagonal,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Text(
          text.toUpperCase(),
          style: theme.labelStyle(size: 11, color: theme.onPrimary),
        ),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter({
    required this.color,
    required this.width,
    required this.corners,
  });

  final Color color;
  final double width;
  final ChamferCorners corners;

  @override
  void paint(Canvas canvas, Size size) {
    const double len = 10;
    const double gap = 4;
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final double l = -gap,
        t = -gap,
        r = size.width + gap,
        b = size.height + gap;
    void bracket(Offset corner, double dx, double dy) {
      canvas
        ..drawLine(corner, corner + Offset(dx * len, 0), p)
        ..drawLine(corner, corner + Offset(0, dy * len), p);
    }

    if (!corners.topLeft) bracket(Offset(l, t), 1, 1);
    if (!corners.topRight) bracket(Offset(r, t), -1, 1);
    if (!corners.bottomRight) bracket(Offset(r, b), -1, -1);
    if (!corners.bottomLeft) bracket(Offset(l, b), 1, -1);
  }

  @override
  bool shouldRepaint(_BracketPainter old) =>
      old.color != color || old.width != width || old.corners != corners;
}
