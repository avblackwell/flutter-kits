import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../foundation/glyphs.dart';
import '../theme/retro95_theme.dart';
import 'button.dart';

/// A classic scrollbar with arrow buttons, a dithered track and a draggable
/// thumb, attached to a scrollable [child] through [controller].
///
/// ```dart
/// Retro95Scrollbar(
///   controller: _controller,
///   child: ListView(controller: _controller, children: ...),
/// )
/// ```
///
/// The framework's own platform scrollbar is suppressed for [child]. The
/// scrollbar itself is excluded from semantics because the scrollable already
/// exposes scroll actions to assistive technology.
class Retro95Scrollbar extends StatefulWidget {
  /// Creates a scrollbar for [controller].
  const Retro95Scrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = true,
    this.lineStep = 16,
  });

  /// The controller shared with [child]'s scroll view.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The scroll direction of [child].
  final Axis axis;

  /// Show a disabled bar when content fits. When false the bar is hidden.
  final bool alwaysShown;

  /// Distance moved by one click on an arrow button.
  final double lineStep;

  @override
  State<Retro95Scrollbar> createState() => _Retro95ScrollbarState();
}

class _Retro95ScrollbarState extends State<Retro95Scrollbar> {
  ScrollMetrics? _metrics;
  Timer? _repeat;

  bool get _vertical => widget.axis == Axis.vertical;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(Retro95Scrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_sync);
      widget.controller.addListener(_sync);
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    widget.controller.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    if (!mounted || !widget.controller.hasClients) {
      return;
    }
    final ScrollPosition p = widget.controller.position;
    if (!p.hasContentDimensions || !p.hasViewportDimension) {
      return;
    }
    final ScrollMetrics m = p.copyWith();
    if (_metrics == null ||
        m.pixels != _metrics!.pixels ||
        m.maxScrollExtent != _metrics!.maxScrollExtent ||
        m.viewportDimension != _metrics!.viewportDimension) {
      setState(() => _metrics = m);
    }
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
    return false;
  }

  void _jumpBy(double delta) {
    if (!widget.controller.hasClients) {
      return;
    }
    final ScrollPosition p = widget.controller.position;
    p.jumpTo((p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  void _startRepeat(double delta) {
    _jumpBy(delta);
    _repeat?.cancel();
    _repeat = Timer(const Duration(milliseconds: 350), () {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => _jumpBy(delta),
      );
    });
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  Widget build(BuildContext context) {
    final Widget scrollable = NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: widget.child,
      ),
    );
    final ScrollMetrics? m = _metrics;
    final bool canScroll = m != null && m.maxScrollExtent > m.minScrollExtent;
    if (!widget.alwaysShown && !canScroll) {
      return scrollable;
    }
    final Widget bar = ExcludeSemantics(
      child: SizedBox(
        width: _vertical ? Retro95Metrics.scrollbarThickness : null,
        height: _vertical ? null : Retro95Metrics.scrollbarThickness,
        child: Flex(
          direction: widget.axis,
          children: <Widget>[
            _arrow(
              _vertical ? Retro95Glyph.arrowUp : Retro95Glyph.arrowLeft,
              -widget.lineStep,
              canScroll,
            ),
            Expanded(child: _track(m, canScroll)),
            _arrow(
              _vertical ? Retro95Glyph.arrowDown : Retro95Glyph.arrowRight,
              widget.lineStep,
              canScroll,
            ),
          ],
        ),
      ),
    );
    return Flex(
      direction: _vertical ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: scrollable),
        bar,
      ],
    );
  }

  Widget _arrow(Retro95Glyph glyph, double delta, bool enabled) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return Listener(
      onPointerDown: enabled ? (_) => _startRepeat(delta) : null,
      onPointerUp: (_) => _stopRepeat(),
      onPointerCancel: (_) => _stopRepeat(),
      child: Retro95Button(
        // Movement is driven by the Listener so press-and-hold repeats.
        onPressed: enabled ? () {} : null,
        focusable: false,
        minSize: const Size.square(Retro95Metrics.scrollbarThickness),
        padding: EdgeInsets.zero,
        child: Retro95GlyphIcon(
          glyph,
          color: enabled ? theme.text : theme.disabledText,
          size: const Size(7, 7),
        ),
      ),
    );
  }

  Widget _track(ScrollMetrics? m, bool canScroll) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double trackLen = _vertical ? c.maxHeight : c.maxWidth;
        Widget? thumb;
        double thumbLen = 0;
        double thumbPos = 0;
        if (canScroll && m != null) {
          final double content =
              m.maxScrollExtent - m.minScrollExtent + m.viewportDimension;
          thumbLen = math
              .max(
                Retro95Metrics.scrollbarMinThumb,
                trackLen * m.viewportDimension / content,
              )
              .clamp(0.0, trackLen);
          final double travel = trackLen - thumbLen;
          final double fraction =
              (m.pixels - m.minScrollExtent) /
              (m.maxScrollExtent - m.minScrollExtent);
          thumbPos = (travel * fraction.clamp(0.0, 1.0)).roundToDouble();
          final double pxPerTrack = travel <= 0
              ? 0
              : (m.maxScrollExtent - m.minScrollExtent) / travel;
          void drag(DragUpdateDetails d) =>
              _jumpBy((_vertical ? d.delta.dy : d.delta.dx) * pxPerTrack);
          thumb = GestureDetector(
            onVerticalDragUpdate: _vertical ? drag : null,
            onHorizontalDragUpdate: _vertical ? null : drag,
            child: const Retro95Bevel(style: Retro95BevelStyle.raised),
          );
        }
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Clicking the track pages towards the click.
          onTapUp: canScroll && m != null
              ? (TapUpDetails d) {
                  final double at = _vertical
                      ? d.localPosition.dy
                      : d.localPosition.dx;
                  final double page = m.viewportDimension * 0.9;
                  _jumpBy(at < thumbPos ? -page : page);
                }
              : null,
          child: CustomPaint(
            painter: _DitherPainter(theme.face, theme.highlight),
            child: Stack(
              children: <Widget>[
                if (thumb != null)
                  Positioned(
                    left: _vertical ? 0 : thumbPos,
                    right: _vertical ? 0 : null,
                    top: _vertical ? thumbPos : 0,
                    bottom: _vertical ? null : 0,
                    width: _vertical ? null : thumbLen,
                    height: _vertical ? thumbLen : null,
                    child: thumb,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The 50% checkerboard of face and highlight pixels used by scroll tracks.
class _DitherPainter extends CustomPainter {
  _DitherPainter(this.a, this.b);

  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, p..color = a);
    p.color = b;
    // Draw the checkerboard one row at a time with a dashed pattern.
    for (double y = 0; y < size.height; y++) {
      for (double x = y % 2; x < size.width; x += 2) {
        canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DitherPainter old) => old.a != a || old.b != b;
}
