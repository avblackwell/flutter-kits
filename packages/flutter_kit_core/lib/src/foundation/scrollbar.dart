import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/kit_part.dart';
import 'glyphs.dart';
import 'metrics.dart';
import 'repeat.dart';
import 'surface.dart';

/// A scrollbar painted by the kit, for any scrollable that uses
/// [controller].
///
/// It is [KitMetrics.scrollbarThickness] thick across [axis] and fills the
/// space it is given along it. Place it beside the scrollable (a [Row] for a
/// vertical bar, a [Column] for a horizontal one); it always takes its
/// space, so content does not shift when it starts to overflow. Drag the
/// thumb, or press the track to move a page.
class KitScrollbar extends StatefulWidget {
  /// Creates a scrollbar for [controller].
  const KitScrollbar({
    super.key,
    required this.controller,
    this.axis = Axis.vertical,
    this.showArrows = false,
  });

  /// The controller of the scrollable this bar drives.
  final ScrollController controller;

  /// The scroll direction.
  final Axis axis;

  /// Whether to show arrow buttons at both ends, as classic desktop
  /// scrollbars do. They scroll a line per press and keep going while held.
  /// The bar is then [KitMetrics.classicScrollbarThickness] thick.
  ///
  /// This is the app's choice, not the kit's, because it changes layout.
  final bool showArrows;

  @override
  State<KitScrollbar> createState() => _KitScrollbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

class _KitScrollbarState extends State<KitScrollbar> {
  bool _hovered = false;
  bool _dragging = false;

  ScrollController get _controller => widget.controller;

  /// The scroll extent this bar was last built for, so a bar built before
  /// its scrollable was laid out rebuilds once the extent is known.
  double? _builtFor;

  double? get _extent {
    if (!_controller.hasClients) {
      return null;
    }
    final ScrollPosition p = _controller.position;
    return p.hasContentDimensions && p.hasViewportDimension
        ? p.maxScrollExtent
        : null;
  }

  void _recheckAfterLayout() {
    _builtFor = _extent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _extent != _builtFor) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _recheckAfterLayout();
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool vertical = widget.axis == Axis.vertical;
    final double thickness = widget.showArrows
        ? metrics.classicScrollbarThickness
        : metrics.scrollbarThickness;
    final Widget track = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double track = vertical
            ? constraints.maxHeight
            : constraints.maxWidth;
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            final ScrollPosition? p = _controller.hasClients
                ? _controller.position
                : null;
            final bool scrollable =
                p != null &&
                p.hasContentDimensions &&
                p.hasViewportDimension &&
                p.maxScrollExtent > 0;
            double thumb = track;
            double offset = 0;
            if (scrollable) {
              final double content = p.maxScrollExtent + p.viewportDimension;
              thumb = math.min(
                track,
                math.max(
                  metrics.scrollbarMinThumb,
                  track * p.viewportDimension / content,
                ),
              );
              offset =
                  (track - thumb) *
                  (p.pixels / p.maxScrollExtent).clamp(0.0, 1.0);
            }
            return MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: scrollable
                    ? (TapDownDetails d) {
                        final double at = vertical
                            ? d.localPosition.dy
                            : d.localPosition.dx;
                        final double page = p.viewportDimension * 0.9;
                        _controller.jumpTo(
                          (p.pixels + (at < offset ? -page : page)).clamp(
                            0.0,
                            p.maxScrollExtent,
                          ),
                        );
                      }
                    : null,
                child: Stack(
                  children: <Widget>[
                    const Positioned.fill(
                      child: KitSurface(part: KitPart.scrollbarTrack),
                    ),
                    if (scrollable)
                      Positioned(
                        top: vertical ? offset : 0,
                        left: vertical ? 0 : offset,
                        width: vertical ? thickness : thumb,
                        height: vertical ? thumb : thickness,
                        child: GestureDetector(
                          onVerticalDragStart: vertical
                              ? (_) => setState(() => _dragging = true)
                              : null,
                          onVerticalDragUpdate: vertical
                              ? (DragUpdateDetails d) =>
                                    _drag(d.delta.dy, track, thumb)
                              : null,
                          onVerticalDragEnd: vertical
                              ? (_) => setState(() => _dragging = false)
                              : null,
                          onHorizontalDragStart: vertical
                              ? null
                              : (_) => setState(() => _dragging = true),
                          onHorizontalDragUpdate: vertical
                              ? null
                              : (DragUpdateDetails d) =>
                                    _drag(d.delta.dx, track, thumb),
                          onHorizontalDragEnd: vertical
                              ? null
                              : (_) => setState(() => _dragging = false),
                          child: KitSurface(
                            part: KitPart.scrollbarThumb,
                            states: <WidgetState>{
                              if (_hovered) WidgetState.hovered,
                              if (_dragging) WidgetState.pressed,
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: vertical ? thickness : null,
        height: vertical ? null : thickness,
        child: widget.showArrows
            ? Flex(
                direction: widget.axis,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _arrow(thickness, -1),
                  Expanded(child: track),
                  _arrow(thickness, 1),
                ],
              )
            : track,
      ),
    );
  }

  Widget _arrow(double side, int direction) {
    final bool vertical = widget.axis == Axis.vertical;
    final bool rtl =
        !vertical && Directionality.of(context) == TextDirection.rtl;
    final KitGlyph glyph = vertical
        ? (direction < 0 ? KitGlyph.chevronUp : KitGlyph.chevronDown)
        : ((direction < 0) != rtl
              ? KitGlyph.chevronLeft
              : KitGlyph.chevronRight);
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        final ScrollPosition? p = _controller.hasClients
            ? _controller.position
            : null;
        final bool can =
            p != null &&
            p.hasContentDimensions &&
            (direction < 0
                ? p.pixels > p.minScrollExtent
                : p.pixels < p.maxScrollExtent);
        return SizedBox.square(
          dimension: side,
          child: KitRepeatPressable(
            onStep: can ? () => _line(direction) : null,
            builder: (BuildContext context, Set<WidgetState> states) =>
                KitSurface(
                  part: KitPart.scrollbarButton,
                  states: states,
                  child: Center(child: KitIcon(glyph, size: side - 4)),
                ),
          ),
        );
      },
    );
  }

  void _line(int direction) {
    if (!_controller.hasClients) {
      return;
    }
    final ScrollPosition p = _controller.position;
    final double line = KitMetricsScope.of(context).listItemHeight;
    _controller.jumpTo(
      (p.pixels + direction * line).clamp(p.minScrollExtent, p.maxScrollExtent),
    );
  }

  void _drag(double delta, double track, double thumb) {
    final ScrollPosition p = _controller.position;
    final double travel = track - thumb;
    if (travel <= 0) {
      return;
    }
    _controller.jumpTo(
      (p.pixels + delta * p.maxScrollExtent / travel).clamp(
        0.0,
        p.maxScrollExtent,
      ),
    );
  }
}
