/// @docImport 'mono_common.dart';
/// @docImport 'mono_list.dart';
/// @docImport 'mono_window.dart';
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../painting/mono_icons.dart';
import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';

/// A classic desktop scroll bar placed beside [child]: arrow buttons at
/// both ends, a dithered track and a square thumb.
///
/// [child] must be a scrollable that uses [controller]. The bar draws a
/// line on its inner edge only, so put it inside a framed box (a
/// [MonoWindow], [MonoListBox] or [MonoFrame]) for the outer outline.
/// The platform's default scrollbar is turned off for [child].
///
/// The bar is excluded from semantics because the scrollable itself already
/// exposes scroll actions to assistive technology.
class MonoScrollbar extends StatefulWidget {
  /// Creates a scroll bar.
  const MonoScrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.thickness = 16,
    this.step = 18,
  });

  /// The controller shared with [child].
  final ScrollController controller;

  /// The scrollable content.
  final Widget child;

  /// Scroll direction of [child].
  final Axis axis;

  /// Width of a vertical bar (height of a horizontal one).
  final double thickness;

  /// Distance scrolled by one arrow click.
  final double step;

  @override
  State<MonoScrollbar> createState() => _MonoScrollbarState();
}

class _MonoScrollbarState extends State<MonoScrollbar> {
  @override
  void initState() {
    super.initState();
    // Scroll metrics are only known after the first layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) {
      setState(() {});
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bool vertical = widget.axis == Axis.vertical;
    final Widget content = NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: widget.child,
      ),
    );
    final Widget bar = ExcludeSemantics(
      child: SizedBox(
        width: vertical ? widget.thickness : null,
        height: vertical ? null : widget.thickness,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, Widget? _) => _Bar(
            controller: widget.controller,
            axis: widget.axis,
            thickness: widget.thickness,
            step: widget.step,
          ),
        ),
      ),
    );
    return Flex(
      direction: vertical ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: content),
        bar,
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.controller,
    required this.axis,
    required this.thickness,
    required this.step,
  });

  final ScrollController controller;
  final Axis axis;
  final double thickness;
  final double step;

  ScrollPosition? get _position {
    if (!controller.hasClients) {
      return null;
    }
    final ScrollPosition p = controller.position;
    return p.hasContentDimensions && p.hasViewportDimension ? p : null;
  }

  void _scrollBy(double delta) {
    final ScrollPosition? p = _position;
    if (p == null) {
      return;
    }
    p.jumpTo((p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final bool vertical = axis == Axis.vertical;
    final ScrollPosition? p = _position;
    final bool scrollable = p != null && p.maxScrollExtent > p.minScrollExtent;
    return CustomPaint(
      painter: _EdgePainter(theme, axis),
      child: Padding(
        padding: vertical
            ? EdgeInsets.only(left: theme.stroke)
            : EdgeInsets.only(top: theme.stroke),
        child: Flex(
          direction: axis,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _ArrowButton(
              bitmap: vertical ? MonoIcons.arrowUp : MonoIcons.arrowLeft,
              extent: thickness,
              axis: axis,
              leading: true,
              enabled: scrollable,
              onStep: () => _scrollBy(-step),
            ),
            Expanded(
              child: _Track(
                position: scrollable ? p : null,
                axis: axis,
                thumbExtent: thickness,
                onScrollBy: _scrollBy,
              ),
            ),
            _ArrowButton(
              bitmap: vertical ? MonoIcons.arrowDown : MonoIcons.arrowRight,
              extent: thickness,
              axis: axis,
              leading: false,
              enabled: scrollable,
              onStep: () => _scrollBy(step),
            ),
          ],
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.theme, this.axis);

  final MonoThemeData theme;
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = theme.stroke;
    MonoPainting.fill(canvas, Offset.zero & size, theme.paper);
    MonoPainting.fill(
      canvas,
      axis == Axis.vertical
          ? Rect.fromLTWH(0, 0, s, size.height)
          : Rect.fromLTWH(0, 0, size.width, s),
      theme.ink,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.theme != theme || old.axis != axis;
}

class _ArrowButton extends StatefulWidget {
  const _ArrowButton({
    required this.bitmap,
    required this.extent,
    required this.axis,
    required this.leading,
    required this.enabled,
    required this.onStep,
  });

  final MonoBitmap bitmap;
  final double extent;
  final Axis axis;
  final bool leading;
  final bool enabled;
  final VoidCallback onStep;

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
  Timer? _repeat;
  bool _pressed = false;

  void _start() {
    setState(() => _pressed = true);
    widget.onStep();
    _repeat = Timer(const Duration(milliseconds: 350), () {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => widget.onStep(),
      );
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
    if (mounted) {
      setState(() => _pressed = false);
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => _start() : null,
      onTapUp: widget.enabled ? (_) => _stop() : null,
      onTapCancel: widget.enabled ? _stop : null,
      child: CustomPaint(
        size: Size.square(widget.extent),
        painter: _ArrowPainter(
          theme,
          widget.bitmap,
          widget.axis,
          widget.leading,
          _pressed,
          widget.enabled,
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(
    this.theme,
    this.bitmap,
    this.axis,
    this.leading,
    this.pressed,
    this.enabled,
  );

  final MonoThemeData theme;
  final MonoBitmap bitmap;
  final Axis axis;
  final bool leading;
  final bool pressed;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = theme.stroke;
    final double px = theme.pixel;
    final Rect r = Offset.zero & size;
    final Color bg = pressed ? theme.ink : theme.paper;
    final Color fg = pressed ? theme.paper : theme.ink;
    MonoPainting.fill(canvas, r, bg);
    final Rect edge = switch ((axis, leading)) {
      (Axis.vertical, true) => Rect.fromLTWH(0, size.height - s, size.width, s),
      (Axis.vertical, false) => Rect.fromLTWH(0, 0, size.width, s),
      (Axis.horizontal, true) => Rect.fromLTWH(
        size.width - s,
        0,
        s,
        size.height,
      ),
      (Axis.horizontal, false) => Rect.fromLTWH(0, 0, s, size.height),
    };
    MonoPainting.fill(canvas, edge, theme.ink);
    if (enabled) {
      final Offset o = Offset(
        ((size.width - bitmap.width * px) / 2 / px).floorToDouble() * px,
        ((size.height - bitmap.height * px) / 2 / px).floorToDouble() * px,
      );
      bitmap.paint(canvas, o, ink: fg, paper: bg, scale: px);
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.theme != theme ||
      old.pressed != pressed ||
      old.enabled != enabled ||
      old.bitmap != bitmap;
}

class _Track extends StatefulWidget {
  const _Track({
    required this.position,
    required this.axis,
    required this.thumbExtent,
    required this.onScrollBy,
  });

  final ScrollPosition? position;
  final Axis axis;
  final double thumbExtent;
  final ValueChanged<double> onScrollBy;

  @override
  State<_Track> createState() => _TrackState();
}

class _TrackState extends State<_Track> {
  bool _dragging = false;

  double _main(Offset o) => widget.axis == Axis.vertical ? o.dy : o.dx;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double length = widget.axis == Axis.vertical
            ? c.maxHeight
            : c.maxWidth;
        final ScrollPosition? p = widget.position;
        final double travel = (length - widget.thumbExtent).clamp(
          0.0,
          double.infinity,
        );
        double? thumbStart;
        if (p != null && travel > 0) {
          final double range = p.maxScrollExtent - p.minScrollExtent;
          final double f = ((p.pixels - p.minScrollExtent) / range).clamp(
            0.0,
            1.0,
          );
          thumbStart = (f * travel / theme.pixel).roundToDouble() * theme.pixel;
        }
        double toScroll(double trackDelta) {
          if (p == null || travel <= 0) {
            return 0;
          }
          return trackDelta * (p.maxScrollExtent - p.minScrollExtent) / travel;
        }

        void dragStart(DragStartDetails d) {
          final double at = _main(d.localPosition);
          _dragging =
              thumbStart != null &&
              at >= thumbStart &&
              at <= thumbStart + widget.thumbExtent;
          if (_dragging) {
            setState(() {});
          }
        }

        void dragUpdate(DragUpdateDetails d) {
          if (_dragging) {
            widget.onScrollBy(toScroll(_main(d.delta)));
          }
        }

        void dragEnd([Object? _]) => setState(() => _dragging = false);

        final bool vertical = widget.axis == Axis.vertical;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: p == null || thumbStart == null
              ? null
              : (TapUpDetails d) {
                  final double at = _main(d.localPosition);
                  final double page = p.viewportDimension * 0.9;
                  if (at < thumbStart!) {
                    widget.onScrollBy(-page);
                  } else if (at > thumbStart + widget.thumbExtent) {
                    widget.onScrollBy(page);
                  }
                },
          onVerticalDragStart: vertical ? dragStart : null,
          onVerticalDragUpdate: vertical ? dragUpdate : null,
          onVerticalDragEnd: vertical ? dragEnd : null,
          onHorizontalDragStart: vertical ? null : dragStart,
          onHorizontalDragUpdate: vertical ? null : dragUpdate,
          onHorizontalDragEnd: vertical ? null : dragEnd,
          child: CustomPaint(
            size: Size(c.maxWidth, c.maxHeight),
            painter: _TrackPainter(
              theme,
              widget.axis,
              thumbStart,
              widget.thumbExtent,
              _dragging,
            ),
          ),
        );
      },
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter(
    this.theme,
    this.axis,
    this.thumbStart,
    this.thumbExtent,
    this.dragging,
  );

  final MonoThemeData theme;
  final Axis axis;
  final double? thumbStart;
  final double thumbExtent;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    if (thumbStart == null) {
      MonoPainting.fill(canvas, r, theme.paper);
      return;
    }
    MonoPainting.fillPattern(
      canvas,
      r,
      MonoPattern.gray50,
      ink: theme.ink,
      paper: theme.paper,
      pixel: theme.pixel,
    );
    final double s = theme.stroke;
    final Rect thumb = axis == Axis.vertical
        ? Rect.fromLTWH(0, thumbStart!, size.width, thumbExtent)
        : Rect.fromLTWH(thumbStart!, 0, thumbExtent, size.height);
    MonoPainting.fill(canvas, thumb, dragging ? theme.ink : theme.paper);
    if (axis == Axis.vertical) {
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(thumb.left, thumb.top, thumb.width, s),
        theme.ink,
      );
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(thumb.left, thumb.bottom - s, thumb.width, s),
        theme.ink,
      );
    } else {
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(thumb.left, thumb.top, s, thumb.height),
        theme.ink,
      );
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(thumb.right - s, thumb.top, s, thumb.height),
        theme.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.theme != theme ||
      old.axis != axis ||
      old.thumbStart != thumbStart ||
      old.thumbExtent != thumbExtent ||
      old.dragging != dragging;
}
