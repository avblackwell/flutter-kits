import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A horizontal slider: a hairline track with tick marks and a solid
/// rectangular thumb.
///
/// Supports drag, tap-to-jump, arrow keys, Home and End, and screen reader
/// increase and decrease actions.
class EinkSlider extends StatefulWidget {
  /// Creates a slider.
  const EinkSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.semanticFormatterCallback,
    this.focusNode,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Current value.
  final double value;

  /// Called while the value changes. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when a drag or key press finishes.
  final ValueChanged<double>? onChangeEnd;

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Number of discrete steps; null for continuous.
  final int? divisions;

  /// Accessible name, for example "Font size".
  final String? label;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  State<EinkSlider> createState() => _EinkSliderState();
}

class _EinkSliderState extends State<EinkSlider> {
  static const double _thumbWidth = 10;
  static const double _thumbHeight = 24;

  bool _focused = false;

  bool get _enabled => widget.onChanged != null;

  double get _step {
    final int? d = widget.divisions;
    return d != null
        ? (widget.max - widget.min) / d
        : (widget.max - widget.min) / 20;
  }

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    final int? d = widget.divisions;
    if (d == null) {
      return clamped;
    }
    final double t = (clamped - widget.min) / (widget.max - widget.min);
    return widget.min + (t * d).round() / d * (widget.max - widget.min);
  }

  String _format(double v) {
    final f = widget.semanticFormatterCallback;
    if (f != null) {
      return f(v);
    }
    return '${((v - widget.min) / (widget.max - widget.min) * 100).round()}%';
  }

  void _setFromDx(double dx, double width) {
    final double usable = width - _thumbWidth;
    final double t = ((dx - _thumbWidth / 2) / usable).clamp(0.0, 1.0);
    final double v = _snap(widget.min + t * (widget.max - widget.min));
    if (v != widget.value) {
      widget.onChanged?.call(v);
    }
  }

  void _nudge(double delta) {
    final double v = _snap(widget.value + delta);
    widget.onChanged?.call(v);
    widget.onChangeEnd?.call(v);
  }

  void _jump(double v) {
    widget.onChanged?.call(v);
    widget.onChangeEnd?.call(v);
  }

  late final Map<ShortcutActivator, Intent>
  _shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(LogicalKeyboardKey.arrowRight): const _NudgeIntent(1),
    const SingleActivator(LogicalKeyboardKey.arrowUp): const _NudgeIntent(1),
    const SingleActivator(LogicalKeyboardKey.arrowLeft): const _NudgeIntent(-1),
    const SingleActivator(LogicalKeyboardKey.arrowDown): const _NudgeIntent(-1),
    const SingleActivator(LogicalKeyboardKey.pageUp): const _NudgeIntent(5),
    const SingleActivator(LogicalKeyboardKey.pageDown): const _NudgeIntent(-5),
    const SingleActivator(LogicalKeyboardKey.home): const _EdgeIntent(
      start: true,
    ),
    const SingleActivator(LogicalKeyboardKey.end): const _EdgeIntent(
      start: false,
    ),
  };

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    _NudgeIntent: CallbackAction<_NudgeIntent>(
      onInvoke: (_NudgeIntent i) => _nudge(_step * i.steps),
    ),
    _EdgeIntent: CallbackAction<_EdgeIntent>(
      onInvoke: (_EdgeIntent i) => _jump(i.start ? widget.min : widget.max),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double t = (widget.value - widget.min) / (widget.max - widget.min);
    final Color line = _enabled ? theme.ink : theme.faintInk;

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.label,
      value: _format(widget.value),
      increasedValue: _format(_snap(widget.value + _step)),
      decreasedValue: _format(_snap(widget.value - _step)),
      onIncrease: _enabled ? () => _nudge(_step) : null,
      onDecrease: _enabled ? () => _nudge(-_step) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        shortcuts: _shortcuts,
        actions: _actions,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 240;
            double local(double dx) => rtl ? width - dx : dx;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _enabled
                  ? (TapDownDetails d) =>
                        _setFromDx(local(d.localPosition.dx), width)
                  : null,
              onTapUp: _enabled
                  ? (_) => widget.onChangeEnd?.call(widget.value)
                  : null,
              onHorizontalDragUpdate: _enabled
                  ? (DragUpdateDetails d) =>
                        _setFromDx(local(d.localPosition.dx), width)
                  : null,
              onHorizontalDragEnd: _enabled
                  ? (_) => widget.onChangeEnd?.call(widget.value)
                  : null,
              child: EinkFocusFrame(
                focused: _focused,
                gap: 2,
                child: SizedBox(
                  width: width,
                  height: theme.minTapTarget,
                  child: CustomPaint(
                    painter: _SliderPainter(
                      t: t,
                      divisions: widget.divisions,
                      line: line,
                      paper: theme.paper,
                      hairline: theme.hairlineWidth,
                      rule: theme.ruleWidth,
                      rtl: rtl,
                      thumb: const Size(_thumbWidth, _thumbHeight),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NudgeIntent extends Intent {
  const _NudgeIntent(this.steps);
  final int steps;
}

class _EdgeIntent extends Intent {
  const _EdgeIntent({required this.start});
  final bool start;
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.t,
    required this.divisions,
    required this.line,
    required this.paper,
    required this.hairline,
    required this.rule,
    required this.rtl,
    required this.thumb,
  });

  final double t;
  final int? divisions;
  final Color line;
  final Color paper;
  final double hairline;
  final double rule;
  final bool rtl;
  final Size thumb;

  @override
  void paint(Canvas canvas, Size size) {
    final double cy = size.height / 2;
    final double left = thumb.width / 2;
    final double right = size.width - thumb.width / 2;
    double x(double f) =>
        rtl ? right - f * (right - left) : left + f * (right - left);

    final thin = Paint()
      ..color = line
      ..strokeWidth = hairline;
    final thick = Paint()
      ..color = line
      ..strokeWidth = rule * 1.5;

    canvas
      ..drawLine(Offset(left, cy), Offset(right, cy), thin)
      ..drawLine(Offset(x(0), cy), Offset(x(t), cy), thick);

    final int ticks = divisions ?? 10;
    for (var i = 0; i <= ticks; i++) {
      final double tx = x(i / ticks);
      final double h = (i == 0 || i == ticks || (divisions == null && i == 5))
          ? 8
          : 5;
      canvas.drawLine(Offset(tx, cy + 6), Offset(tx, cy + 6 + h), thin);
    }

    final Rect r = Rect.fromCenter(
      center: Offset(x(t), cy),
      width: thumb.width,
      height: thumb.height,
    );
    canvas
      ..drawRect(r.inflate(2), Paint()..color = paper)
      ..drawRect(r, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.t != t ||
      old.divisions != divisions ||
      old.line != line ||
      old.paper != paper ||
      old.rtl != rtl ||
      old.hairline != hairline ||
      old.rule != rule;
}
