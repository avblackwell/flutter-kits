import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A slider with a thick outlined track and a block thumb.
///
/// Drag or tap the track, or focus it and use the arrow keys, Page Up/Down,
/// Home and End. Screen readers can step it up and down.
class BrutalSlider extends StatefulWidget {
  /// Creates a slider.
  const BrutalSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.tone = BrutalTone.primary,
    this.semanticFormatterCallback,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// The current value, between [min] and [max].
  final double value;

  /// Called while the value changes. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when the user starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user finishes changing the value.
  final ValueChanged<double>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of discrete steps, or null for a continuous slider.
  final int? divisions;

  /// The fill color role of the active part of the track.
  final BrutalTone tone;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// A label for screen readers, such as "Volume".
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<BrutalSlider> createState() => _BrutalSliderState();
}

class _BrutalSliderState extends State<BrutalSlider> {
  bool _focused = false;
  bool _hovered = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;
  double get _span => widget.max - widget.min;
  double get _t => (widget.value - widget.min) / _span;
  double get _step =>
      widget.divisions == null ? _span / 20 : _span / widget.divisions!;

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    if (widget.divisions == null) {
      return clamped;
    }
    final double steps = ((clamped - widget.min) / _step).roundToDouble();
    return (widget.min + steps * _step).clamp(widget.min, widget.max);
  }

  void _emit(double v) {
    final double next = _snap(v);
    if (next != widget.value) {
      widget.onChanged!(next);
    }
  }

  double _valueAt(double dx, double width, double thumb) {
    final double usable = (width - thumb).clamp(1, double.infinity);
    final double t = ((dx - thumb / 2) / usable).clamp(0, 1);
    return widget.min + t * _span;
  }

  String _format(double v) =>
      widget.semanticFormatterCallback?.call(v) ??
      '${((v - widget.min) / _span * 100).round()}%';

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double big = widget.divisions == null ? _span / 5 : _step * 2;
    final LogicalKeyboardKey key = event.logicalKey;
    double? next;
    if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      next = widget.value + _step;
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      next = widget.value - _step;
    } else if (key == LogicalKeyboardKey.pageUp) {
      next = widget.value + big;
    } else if (key == LogicalKeyboardKey.pageDown) {
      next = widget.value - big;
    } else if (key == LogicalKeyboardKey.home) {
      next = widget.min;
    } else if (key == LogicalKeyboardKey.end) {
      next = widget.max;
    }
    if (next == null) {
      return KeyEventResult.ignored;
    }
    _emit(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    const double thumbWidth = 26;
    const double thumbHeight = 38;
    const double trackHeight = 18;

    final double up = _snap(widget.value + _step);
    final double down = _snap(widget.value - _step);

    return Semantics(
      slider: true,
      enabled: _enabled,
      focusable: _enabled,
      label: widget.semanticLabel,
      value: _format(widget.value),
      increasedValue: _format(up),
      decreasedValue: _format(down),
      onIncrease: _enabled && up != widget.value ? () => _emit(up) : null,
      onDecrease: _enabled && down != widget.value ? () => _emit(down) : null,
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: _enabled,
        onKeyEvent: _onKey,
        onFocusChange: (bool f) => setState(() => _focused = f),
        child: MouseRegion(
          cursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 240;
              double local(double dx) => rtl ? width - dx : dx;
              final double thumbLeft = _t * (width - thumbWidth);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: _enabled
                    ? (TapDownDetails d) {
                        widget.onChangeStart?.call(widget.value);
                        final double v = _valueAt(
                          local(d.localPosition.dx),
                          width,
                          thumbWidth,
                        );
                        _emit(v);
                        widget.onChangeEnd?.call(_snap(v));
                      }
                    : null,
                onHorizontalDragStart: _enabled
                    ? (DragStartDetails d) {
                        setState(() => _dragging = true);
                        widget.onChangeStart?.call(widget.value);
                      }
                    : null,
                onHorizontalDragUpdate: _enabled
                    ? (DragUpdateDetails d) => _emit(
                        _valueAt(local(d.localPosition.dx), width, thumbWidth),
                      )
                    : null,
                onHorizontalDragEnd: _enabled
                    ? (DragEndDetails d) {
                        setState(() => _dragging = false);
                        widget.onChangeEnd?.call(widget.value);
                      }
                    : null,
                child: SizedBox(
                  width: width,
                  height: theme.controlHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    textDirection: TextDirection.ltr,
                    children: <Widget>[
                      Positioned(
                        left: 0,
                        right: 0,
                        child: _Track(
                          t: rtl ? 1 - _t : _t,
                          fromRight: rtl,
                          height: trackHeight,
                          fill: _enabled
                              ? theme.colors.tone(widget.tone)
                              : theme.colors.muted,
                        ),
                      ),
                      Positioned(
                        left: rtl ? width - thumbWidth - thumbLeft : thumbLeft,
                        child: BrutalFocusRing(
                          visible: _focused,
                          gap: 3,
                          child: BrutalBox(
                            color: _enabled
                                ? theme.colors.surface
                                : theme.colors.muted,
                            shadowScale: 0.6,
                            depth: !_enabled
                                ? BrutalDepth.flat
                                : _dragging
                                ? BrutalDepth.pressed
                                : _hovered
                                ? BrutalDepth.lifted
                                : BrutalDepth.raised,
                            constraints: BoxConstraints.tight(
                              const Size(thumbWidth, thumbHeight),
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: theme.borderWidth,
                              height: thumbHeight / 2.4,
                              color: theme.colors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.t,
    required this.fromRight,
    required this.height,
    required this.fill,
  });

  final double t;
  final bool fromRight;
  final double height;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return BrutalBox(
      color: theme.colors.surface,
      depth: BrutalDepth.flat,
      clip: Clip.antiAlias,
      constraints: BoxConstraints.tightFor(height: height),
      child: Align(
        alignment: fromRight ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: t.clamp(0, 1),
          heightFactor: 1,
          child: ColoredBox(color: fill),
        ),
      ),
    );
  }
}
