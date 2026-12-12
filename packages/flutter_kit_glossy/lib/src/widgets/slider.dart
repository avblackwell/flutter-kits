import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';
import 'toggles.dart';

/// A horizontal slider with a recessed track, a gel fill and a glossy
/// teardrop-free round thumb.
///
/// Supports dragging, tapping the track, arrow keys, Home and End, and
/// screen-reader increase and decrease actions.
class GlossySlider extends StatefulWidget {
  /// Creates a slider.
  const GlossySlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// The current value.
  final double value;

  /// Called while the value changes; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Number of discrete steps, or null for a continuous slider.
  final int? divisions;

  /// Accessible name of the slider.
  final String? semanticLabel;

  /// Formats [value] for screen readers; defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  State<GlossySlider> createState() => _GlossySliderState();
}

class _GlossySliderState extends State<GlossySlider> {
  static const double _thumb = 22;
  bool _focused = false;
  bool _hovered = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _t => (widget.value - widget.min) / (widget.max - widget.min);

  double get _step => widget.divisions != null
      ? (widget.max - widget.min) / widget.divisions!
      : (widget.max - widget.min) / 20;

  double _snap(double value) {
    final double v = value.clamp(widget.min, widget.max);
    if (widget.divisions == null) return v;
    final steps = ((v - widget.min) / _step).round();
    return widget.min + steps * _step;
  }

  void _emit(double v) {
    final snapped = _snap(v);
    if (snapped != widget.value) widget.onChanged?.call(snapped);
  }

  void _fromLocal(Offset local, double width) {
    final usable = width - _thumb;
    final t = ((local.dx - _thumb / 2) / usable).clamp(0.0, 1.0);
    _emit(widget.min + t * (widget.max - widget.min));
  }

  String _format(double v) =>
      widget.semanticFormatterCallback?.call(v) ??
      '${(((v - widget.min) / (widget.max - widget.min)) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final trackRadius = BorderRadius.circular(4);
    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      enabled: _enabled,
      focused: _focused,
      value: _format(widget.value),
      increasedValue: _format(_snap(widget.value + _step)),
      decreasedValue: _format(_snap(widget.value - _step)),
      onIncrease: _enabled ? () => _emit(widget.value + _step) : null,
      onDecrease: _enabled ? () => _emit(widget.value - _step) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _Nudge(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _Nudge(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _Nudge(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _Nudge(-1),
          SingleActivator(LogicalKeyboardKey.home): _Nudge.toMin(),
          SingleActivator(LogicalKeyboardKey.end): _Nudge.toMax(),
        },
        actions: <Type, Action<Intent>>{
          _Nudge: CallbackAction<_Nudge>(
            onInvoke: (intent) {
              if (intent.toEnd != 0) {
                _emit(intent.toEnd < 0 ? widget.min : widget.max);
              } else {
                _emit(widget.value + intent.direction * _step);
              }
              return null;
            },
          ),
        },
        child: Opacity(
          opacity: _enabled ? 1 : theme.disabledOpacity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 200.0;
              final usable = width - _thumb;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: _enabled
                    ? (d) => _fromLocal(d.localPosition, width)
                    : null,
                onHorizontalDragStart: _enabled
                    ? (d) {
                        setState(() => _dragging = true);
                        _fromLocal(d.localPosition, width);
                      }
                    : null,
                onHorizontalDragUpdate: _enabled
                    ? (d) => _fromLocal(d.localPosition, width)
                    : null,
                onHorizontalDragEnd: _enabled
                    ? (_) => setState(() => _dragging = false)
                    : null,
                child: SizedBox(
                  width: width,
                  height: _thumb + 8,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: <Widget>[
                      Positioned(
                        left: _thumb / 2,
                        right: _thumb / 2,
                        child: SizedBox(
                          height: 8,
                          child: GlossyWell(borderRadius: trackRadius),
                        ),
                      ),
                      Positioned(
                        left: _thumb / 2,
                        width: usable * _t,
                        child: SizedBox(
                          height: 8,
                          child: GelSurface(
                            color: theme.accent,
                            borderRadius: trackRadius,
                            glossStrength: theme.glossStrength,
                          ),
                        ),
                      ),
                      Positioned(
                        left: usable * _t,
                        child: GlossyFocusGlow(
                          visible: _focused,
                          color: theme.focusRing,
                          borderRadius: BorderRadius.circular(_thumb),
                          child: SizedBox.square(
                            dimension: _thumb,
                            child: GelSurface(
                              color: _hovered || _dragging
                                  ? Color.lerp(
                                      theme.metalLight,
                                      theme.accent,
                                      0.25,
                                    )!
                                  : theme.metalLight,
                              borderRadius: BorderRadius.circular(_thumb),
                              glossStrength: 1,
                              pressed: _dragging,
                              shadowColor: theme.shadow,
                              shadowBlur: 4,
                              outlineColor: theme.border,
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

class _Nudge extends Intent {
  const _Nudge(this.direction) : toEnd = 0;
  const _Nudge.toMin() : direction = 0, toEnd = -1;
  const _Nudge.toMax() : direction = 0, toEnd = 1;

  final int direction;
  final int toEnd;
}
