import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// A debossed groove filled with pastel clay up to a puffy, draggable knob.
///
/// Supports tap, drag, arrow keys (and Home/End), and screen reader
/// increase and decrease actions.
class ClaySlider extends StatefulWidget {
  /// Creates a slider.
  const ClaySlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticFormatterCallback,
    this.semanticLabel,
    this.focusNode,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// The current value.
  final double value;

  /// Called while the user changes the value. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Snaps to this many equal steps, if set.
  final int? divisions;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// The label read by screen readers.
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  State<ClaySlider> createState() => _ClaySliderState();
}

class _ClaySliderState extends State<ClaySlider> {
  static const double _knob = 30;
  static const double _groove = 14;

  bool _focused = false;
  bool _hovered = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _t => (widget.value - widget.min) / (widget.max - widget.min);

  double get _step {
    final int? div = widget.divisions;
    return div != null ? 1 / div : 0.05;
  }

  double _snap(double fraction) {
    double t = fraction.clamp(0.0, 1.0);
    final int? div = widget.divisions;
    if (div != null) t = (t * div).round() / div;
    return widget.min + t * (widget.max - widget.min);
  }

  String _format(double v) =>
      widget.semanticFormatterCallback?.call(v) ??
      '${((v - widget.min) / (widget.max - widget.min) * 100).round()}%';

  void _emit(double v) {
    if (v != widget.value) widget.onChanged?.call(v);
  }

  void _nudge(double dt) => _emit(_snap(_t + dt));

  double _tFor(Offset local, double width) {
    final double usable = width - _knob;
    double t = (local.dx - _knob / 2) / usable;
    if (Directionality.of(context) == TextDirection.rtl) t = 1 - t;
    return t;
  }

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    _NudgeIntent: CallbackAction<_NudgeIntent>(
      onInvoke: (_NudgeIntent i) {
        if (i.toEnd != null) {
          _emit(i.toEnd! ? widget.max : widget.min);
        } else {
          final bool rtl = Directionality.of(context) == TextDirection.rtl;
          _nudge(_step * i.direction * (rtl && i.horizontal ? -1 : 1));
        }
        return null;
      },
    ),
  };

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowRight): _NudgeIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _NudgeIntent(
          1,
          horizontal: false,
        ),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _NudgeIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _NudgeIntent(
          -1,
          horizontal: false,
        ),
        SingleActivator(LogicalKeyboardKey.home): _NudgeIntent.end(false),
        SingleActivator(LogicalKeyboardKey.end): _NudgeIntent.end(true),
      };

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final bool enabled = _enabled;
    final double t = _t.clamp(0.0, 1.0);
    final double up = _snap(t + _step);
    final double down = _snap(t - _step);

    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      label: widget.semanticLabel,
      value: _format(widget.value),
      increasedValue: _format(up),
      decreasedValue: _format(down),
      onIncrease: enabled ? () => _emit(up) : null,
      onDecrease: enabled ? () => _emit(down) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        shortcuts: _shortcuts,
        actions: _actions,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        child: SizedBox(
          height: theme.minTapTarget,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double width = c.maxWidth.isFinite ? c.maxWidth : 240;
              final double usable = width - _knob;
              final double fill = _knob / 2 + usable * t;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: enabled
                    ? (TapUpDetails d) =>
                          _emit(_snap(_tFor(d.localPosition, width)))
                    : null,
                onHorizontalDragStart: enabled
                    ? (DragStartDetails d) {
                        setState(() => _dragging = true);
                        widget.onChangeStart?.call(widget.value);
                      }
                    : null,
                onHorizontalDragUpdate: enabled
                    ? (DragUpdateDetails d) =>
                          _emit(_snap(_tFor(d.localPosition, width)))
                    : null,
                onHorizontalDragEnd: enabled
                    ? (DragEndDetails d) {
                        setState(() => _dragging = false);
                        widget.onChangeEnd?.call(widget.value);
                      }
                    : null,
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: <Widget>[
                    ClaySurface(
                      height: _groove,
                      depth: -0.8,
                      borderRadius: BorderRadius.circular(_groove / 2),
                      outline: _focused ? theme.focusRing : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ClaySurface(
                        width: (fill - 2).clamp(0.0, width),
                        duration: Duration.zero,
                        height: _groove - 4,
                        depth: 0.25,
                        gloss: false,
                        color: enabled ? theme.primary : theme.disabledFill,
                        borderRadius: BorderRadius.circular(_groove / 2),
                      ),
                    ),
                    PositionedDirectional(
                      start: usable * t,
                      child: ClaySurface(
                        width: _knob,
                        height: _knob,
                        shape: BoxShape.circle,
                        depth: !enabled
                            ? 0.3
                            : _dragging
                            ? 0.6
                            : _hovered
                            ? 1.25
                            : 1,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NudgeIntent extends Intent {
  const _NudgeIntent(this.direction, {this.horizontal = true}) : toEnd = null;
  const _NudgeIntent.end(bool end)
    : toEnd = end,
      direction = 0,
      horizontal = false;

  final int direction;
  final bool horizontal;
  final bool? toEnd;
}
