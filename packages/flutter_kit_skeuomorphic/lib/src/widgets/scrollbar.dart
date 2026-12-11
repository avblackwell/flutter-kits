import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';

/// A vertical scrollbar made of a recessed groove and a brass thumb.
///
/// Give it the same [controller] as the scrollable [child]. Drag the thumb to
/// scroll, or click the groove to page. The child's platform scrollbar is
/// turned off. Screen readers use the scrollable's own semantics, so the
/// scrollbar itself is excluded from them.
class SkeuoScrollbar extends StatefulWidget {
  /// Creates a scrollbar.
  const SkeuoScrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.thickness = 14,
    this.minThumbLength = 36,
  });

  /// The controller shared with [child].
  final ScrollController controller;

  /// A vertical scrollable, such as a `ListView`, using [controller].
  final Widget child;

  /// Width of the groove.
  final double thickness;

  /// Shortest the thumb can get.
  final double minThumbLength;

  @override
  State<SkeuoScrollbar> createState() => _SkeuoScrollbarState();
}

class _SkeuoScrollbarState extends State<SkeuoScrollbar> {
  ScrollMetrics? _metrics;
  bool _dragging = false;

  bool _onMetrics(int depth, ScrollMetrics metrics) {
    if (depth != 0 || metrics.axis != Axis.vertical) {
      return false;
    }
    if (_metrics != metrics) {
      setState(() => _metrics = metrics);
    }
    return false;
  }

  ({double top, double length})? _thumb(double track) {
    final ScrollMetrics? m = _metrics;
    if (m == null || !m.hasContentDimensions || m.maxScrollExtent <= 0) {
      return null;
    }
    final double content = m.maxScrollExtent - m.minScrollExtent;
    final double length = math
        .max(
          widget.minThumbLength,
          track * m.viewportDimension / (content + m.viewportDimension),
        )
        .clamp(0, track)
        .toDouble();
    final double f = ((m.pixels - m.minScrollExtent) / content).clamp(0, 1);
    return (top: (track - length) * f, length: length);
  }

  void _dragBy(double dy, double track, double length) {
    final ScrollMetrics? m = _metrics;
    if (m == null || !widget.controller.hasClients) {
      return;
    }
    final double content = m.maxScrollExtent - m.minScrollExtent;
    final double perPixel = content / math.max(1, track - length);
    widget.controller.jumpTo(
      (widget.controller.offset + dy * perPixel).clamp(
        m.minScrollExtent,
        m.maxScrollExtent,
      ),
    );
  }

  void _page(double localY, double thumbTop) {
    final ScrollMetrics? m = _metrics;
    if (m == null || !widget.controller.hasClients) {
      return;
    }
    final double delta =
        m.viewportDimension * 0.9 * (localY < thumbTop ? -1 : 1);
    widget.controller.animateTo(
      (widget.controller.offset + delta).clamp(
        m.minScrollExtent,
        m.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final double gutter = widget.thickness + 6;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (ScrollMetricsNotification n) =>
          _onMetrics(n.depth, n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification n) =>
            _onMetrics(n.depth, n.metrics),
        child: Stack(
          children: <Widget>[
            Padding(
              padding: EdgeInsetsDirectional.only(end: gutter),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: widget.child,
              ),
            ),
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              width: widget.thickness,
              child: ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final double track = c.maxHeight - 4;
                    final ({double top, double length})? thumb = _thumb(track);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: thumb == null
                          ? null
                          : (TapUpDetails d) =>
                                _page(d.localPosition.dy - 2, thumb.top),
                      onVerticalDragStart: thumb == null
                          ? null
                          : (_) => setState(() => _dragging = true),
                      onVerticalDragUpdate: thumb == null
                          ? null
                          : (DragUpdateDetails d) =>
                                _dragBy(d.delta.dy, track, thumb.length),
                      onVerticalDragEnd: (_) =>
                          setState(() => _dragging = false),
                      child: CustomPaint(
                        painter: _ScrollbarPainter(
                          theme: theme,
                          thumbTop: thumb?.top,
                          thumbLength: thumb?.length,
                          active: _dragging,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollbarPainter extends CustomPainter {
  const _ScrollbarPainter({
    required this.theme,
    required this.thumbTop,
    required this.thumbLength,
    required this.active,
  });

  final SkeuoThemeData theme;
  final double? thumbTop;
  final double? thumbLength;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect groove = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    canvas.drawRRect(
      groove,
      Paint()..color = Color.lerp(theme.leatherShade, theme.shadow, 0.5)!,
    );
    paintInnerShadow(
      canvas,
      groove,
      color: theme.shadow.withValues(alpha: 0.8),
      blurRadius: 3,
    );
    final double? top = thumbTop;
    final double? length = thumbLength;
    if (top == null || length == null) {
      return;
    }
    final Rect thumb = Rect.fromLTWH(2, top + 2, size.width - 4, length);
    final RRect rthumb = RRect.fromRectAndRadius(
      thumb,
      Radius.circular(thumb.width / 2),
    );
    canvas
      ..drawRRect(
        rthumb.shift(const Offset(0, 1.5)),
        Paint()..color = theme.shadow.withValues(alpha: 0.5),
      )
      ..drawRRect(
        rthumb,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              theme.brassDark,
              active ? theme.sheen : theme.brassLight,
              theme.brassDark,
            ],
            stops: const <double>[0, 0.4, 1],
          ).createShader(thumb),
      );
    // Grip lines.
    final Paint grip = Paint()..strokeWidth = 1;
    final double cy = thumb.center.dy;
    for (int i = -1; i <= 1; i++) {
      final double y = cy + i * 4;
      canvas
        ..drawLine(
          Offset(thumb.left + 3, y),
          Offset(thumb.right - 3, y),
          grip..color = theme.shadow.withValues(alpha: 0.45),
        )
        ..drawLine(
          Offset(thumb.left + 3, y + 1),
          Offset(thumb.right - 3, y + 1),
          grip..color = theme.sheen.withValues(alpha: 0.5),
        );
    }
  }

  @override
  bool shouldRepaint(_ScrollbarPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.thumbTop != thumbTop ||
      oldDelegate.thumbLength != thumbLength ||
      oldDelegate.active != active;
}
