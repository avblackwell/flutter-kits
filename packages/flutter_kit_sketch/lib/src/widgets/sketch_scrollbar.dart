import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// A hand-drawn vertical scrollbar: a dashed pencil track with a hatched
/// thumb you can drag. Clicking the track pages up or down.
///
/// Give it the same [controller] as the scrollable [child]. The platform's
/// own scrollbar is hidden for that child.
class SketchScrollbar extends StatefulWidget {
  /// Creates a scrollbar.
  const SketchScrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.thickness = 14,
    this.alwaysVisible = true,
  });

  /// Controller shared with the scrollable child.
  final ScrollController controller;

  /// A vertically scrolling widget using [controller].
  final Widget child;

  /// Width of the track.
  final double thickness;

  /// Whether to show the track when content fits without scrolling.
  final bool alwaysVisible;

  @override
  State<SketchScrollbar> createState() => _SketchScrollbarState();
}

class _SketchScrollbarState extends State<SketchScrollbar> {
  ScrollMetrics? _metrics;
  bool _hovered = false;
  bool _dragging = false;

  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) {
      setState(() => _metrics = n.metrics);
    }
    return false;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      setState(() => _metrics = n.metrics);
    }
    return false;
  }

  ({double top, double length})? _thumb(double trackLength) {
    final ScrollMetrics? m = _metrics;
    if (m == null || !m.hasContentDimensions || m.maxScrollExtent <= 0) {
      return null;
    }
    final double content =
        m.maxScrollExtent - m.minScrollExtent + m.viewportDimension;
    final double length = math.max(
      32,
      trackLength * m.viewportDimension / content,
    );
    final double t =
        ((m.pixels - m.minScrollExtent) /
                (m.maxScrollExtent - m.minScrollExtent))
            .clamp(0.0, 1.0);
    return (top: (trackLength - length) * t, length: length);
  }

  void _dragBy(double dy, double trackLength) {
    final ScrollMetrics? m = _metrics;
    final ({double top, double length})? thumb = _thumb(trackLength);
    if (m == null || thumb == null || !widget.controller.hasClients) {
      return;
    }
    final double scrollPerPixel =
        (m.maxScrollExtent - m.minScrollExtent) / (trackLength - thumb.length);
    widget.controller.jumpTo(
      (widget.controller.offset + dy * scrollPerPixel).clamp(
        m.minScrollExtent,
        m.maxScrollExtent,
      ),
    );
  }

  void _page(double localY, double trackLength) {
    final ({double top, double length})? thumb = _thumb(trackLength);
    final ScrollMetrics? m = _metrics;
    if (thumb == null || m == null || !widget.controller.hasClients) {
      return;
    }
    final double dir = localY < thumb.top ? -1 : 1;
    widget.controller.animateTo(
      (widget.controller.offset + dir * m.viewportDimension * 0.9).clamp(
        m.minScrollExtent,
        m.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: widget.child,
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double track = constraints.maxHeight;
                final ({double top, double length})? thumb = _thumb(track);
                if (thumb == null && !widget.alwaysVisible) {
                  return const SizedBox.shrink();
                }
                return ExcludeSemantics(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (TapUpDetails d) =>
                          _page(d.localPosition.dy, track),
                      onVerticalDragStart: (_) =>
                          setState(() => _dragging = true),
                      onVerticalDragUpdate: (DragUpdateDetails d) =>
                          _dragBy(d.delta.dy, track),
                      onVerticalDragEnd: (_) =>
                          setState(() => _dragging = false),
                      child: SizedBox(
                        width: widget.thickness + 6,
                        height: track,
                        child: CustomPaint(
                          painter: _ScrollbarPainter(
                            theme: theme,
                            seed: 101,
                            thumbTop: thumb?.top,
                            thumbLength: thumb?.length,
                            active: _hovered || _dragging,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollbarPainter extends SketchPainter {
  _ScrollbarPainter({
    required super.theme,
    required super.seed,
    required this.thumbTop,
    required this.thumbLength,
    required this.active,
  });

  final double? thumbTop;
  final double? thumbLength;
  final bool active;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final double x = size.width / 2;
    // Dashed pencil track.
    final Path dashes = Path();
    for (double y = 4; y < size.height - 4; y += 12) {
      sketcher.line(
        dashes,
        Offset(x, y),
        Offset(x, math.min(y + 6, size.height - 4)),
      );
    }
    canvas.drawPath(
      dashes,
      inkPaint(theme.mutedInkColor.withValues(alpha: 0.7), widthFactor: 0.8),
    );
    if (thumbTop == null || thumbLength == null) {
      return;
    }
    final Rect thumb = Rect.fromLTWH(
      3,
      thumbTop!,
      size.width - 6,
      thumbLength!,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(thumb.deflate(1), const Radius.circular(5)),
      Paint()..color = theme.surfaceColor,
    );
    SketchDecoration.fromTheme(
      theme,
      color: theme.inkColor,
      strokeWidth: active ? theme.strokeWidth + 0.6 : null,
      fill: active ? SketchFill.crossHatch : SketchFill.hatch,
      fillColor: theme.inkColor.withValues(alpha: 0.35),
      seed: seed + 1,
    ).copyWith(cornerRadius: 6).paintInto(canvas, thumb);
  }

  @override
  bool shouldRepaint(_ScrollbarPainter oldDelegate) =>
      oldDelegate.thumbTop != thumbTop ||
      oldDelegate.thumbLength != thumbLength ||
      oldDelegate.active != active ||
      oldDelegate.theme != theme;
}
