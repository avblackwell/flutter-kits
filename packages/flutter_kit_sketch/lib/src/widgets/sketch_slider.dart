import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

class _StepIntent extends Intent {
  const _StepIntent(this.direction);
  final int direction;
}

/// A hand-drawn slider: a pencil track, a scribbled filled portion and a
/// hatched knob.
///
/// Supports dragging, tapping the track, arrow keys and screen reader
/// increase/decrease actions.
class SketchSlider extends StatefulWidget {
  /// Creates a slider.
  const SketchSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Current value.
  final double value;

  /// Called while the user changes the value. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Minimum value.
  final double min;

  /// Maximum value.
  final double max;

  /// Number of discrete steps, or null for continuous.
  final int? divisions;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SketchSlider> createState() => _SketchSliderState();
}

class _SketchSliderState extends State<SketchSlider> {
  static const double _knobRadius = 11;
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _t => (widget.value - widget.min) / (widget.max - widget.min);

  double get _step => widget.divisions != null
      ? (widget.max - widget.min) / widget.divisions!
      : (widget.max - widget.min) / 20;

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
      };

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    _StepIntent: CallbackAction<_StepIntent>(
      onInvoke: (_StepIntent intent) {
        _nudge(intent.direction);
        return null;
      },
    ),
  };

  double _snap(double value) {
    final double v = value.clamp(widget.min, widget.max);
    if (widget.divisions != null) {
      final double step = (widget.max - widget.min) / widget.divisions!;
      return widget.min + ((v - widget.min) / step).round() * step;
    }
    return v;
  }

  void _nudge(int direction) {
    if (!_enabled) {
      return;
    }
    final double next = _snap(widget.value + _step * direction);
    if (next != widget.value) {
      widget.onChanged!(next);
    }
  }

  void _updateFromPosition(Offset local, double width) {
    final double usable = width - _knobRadius * 2;
    double t = ((local.dx - _knobRadius) / usable).clamp(0.0, 1.0);
    if (Directionality.of(context) == TextDirection.rtl) {
      t = 1 - t;
    }
    final double v = _snap(widget.min + t * (widget.max - widget.min));
    if (v != widget.value) {
      widget.onChanged!(v);
    }
  }

  String _format(double v) =>
      widget.semanticFormatterCallback?.call(v) ??
      '${(((v - widget.min) / (widget.max - widget.min)) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      slider: true,
      enabled: _enabled,
      value: _format(widget.value),
      increasedValue: _format(_snap(widget.value + _step)),
      decreasedValue: _format(_snap(widget.value - _step)),
      onIncrease: _enabled ? () => _nudge(1) : null,
      onDecrease: _enabled ? () => _nudge(-1) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        shortcuts: _shortcuts,
        actions: _actions,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : 200;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: _enabled
                  ? (TapDownDetails d) =>
                        _updateFromPosition(d.localPosition, width)
                  : null,
              onHorizontalDragStart: _enabled
                  ? (DragStartDetails d) {
                      setState(() => _dragging = true);
                      widget.onChangeStart?.call(widget.value);
                      _updateFromPosition(d.localPosition, width);
                    }
                  : null,
              onHorizontalDragUpdate: _enabled
                  ? (DragUpdateDetails d) =>
                        _updateFromPosition(d.localPosition, width)
                  : null,
              onHorizontalDragEnd: _enabled
                  ? (DragEndDetails d) {
                      setState(() => _dragging = false);
                      widget.onChangeEnd?.call(widget.value);
                    }
                  : null,
              child: SketchFocusRing(
                visible: _focused,
                outset: 2,
                child: SizedBox(
                  width: width,
                  height: 48,
                  child: CustomPaint(
                    painter: _SliderPainter(
                      theme: theme,
                      seed: Sketcher.seedFor('slider', widget.key),
                      t: rtl ? 1 - _t : _t,
                      rtl: rtl,
                      enabled: _enabled,
                      active: _hovered || _dragging,
                      divisions: widget.divisions,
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

class _SliderPainter extends SketchPainter {
  _SliderPainter({
    required super.theme,
    required super.seed,
    required this.t,
    required this.rtl,
    required this.enabled,
    required this.active,
    required this.divisions,
  });

  final double t;
  final bool rtl;
  final bool enabled;
  final bool active;
  final int? divisions;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    const double r = _SketchSliderState._knobRadius;
    final Color ink = enabled ? theme.inkColor : theme.mutedInkColor;
    final double y = size.height / 2;
    const double left = r;
    final double right = size.width - r;
    final double knobX = left + (right - left) * t;

    // Filled portion: a thick highlighter scribble.
    final Rect filled = rtl
        ? Rect.fromLTRB(knobX, y - 5, right, y + 5)
        : Rect.fromLTRB(left, y - 5, knobX, y + 5);
    if (filled.width > 1) {
      canvas
        ..save()
        ..clipRect(filled.inflate(1))
        ..drawPath(
          Sketcher(
            seed: seed + 9,
            roughness: theme.roughness,
          ).hatch(filled, gap: 3, angle: math.pi / 2.4, zigzag: true),
          inkPaint(
            enabled ? theme.accentColor : theme.mutedInkColor,
            widthFactor: 1.1,
          ),
        )
        ..restore();
    }
    final Path track = Path();
    sketcher
      ..line(track, Offset(left, y - 4), Offset(right, y - 4), overshoot: 2)
      ..line(track, Offset(left, y + 4), Offset(right, y + 4), overshoot: 2);
    if (divisions != null && divisions! <= 20) {
      for (int i = 0; i <= divisions!; i++) {
        final double x = left + (right - left) * i / divisions!;
        sketcher.line(track, Offset(x, y + 8), Offset(x, y + 13));
      }
    }
    canvas.drawPath(track, inkPaint(ink));

    final Rect knob = Rect.fromCircle(center: Offset(knobX, y), radius: r);
    canvas.drawOval(knob.deflate(1.5), Paint()..color = theme.surfaceColor);
    SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.ellipse,
      color: ink,
      strokeWidth: active ? theme.strokeWidth + 0.7 : null,
      fill: SketchFill.crossHatch,
      fillColor: ink.withValues(alpha: 0.35),
      seed: seed + 1,
    ).paintInto(canvas, knob);
  }

  @override
  bool shouldRepaint(_SliderPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.enabled != enabled ||
      oldDelegate.active != active ||
      oldDelegate.theme != theme ||
      oldDelegate.divisions != divisions;
}
