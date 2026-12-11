import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// Returns the first [fraction] of [path], for draw-on animations.
Path _partial(Path path, double fraction) {
  if (fraction >= 1) {
    return path;
  }
  final Path out = Path();
  if (fraction <= 0) {
    return out;
  }
  final List<PathMetric> metrics = path.computeMetrics().toList();
  final double total = metrics.fold(
    0,
    (double sum, PathMetric m) => sum + m.length,
  );
  double remaining = total * fraction;
  for (final PathMetric m in metrics) {
    if (remaining <= 0) {
      break;
    }
    out.addPath(m.extractPath(0, math.min(remaining, m.length)), Offset.zero);
    remaining -= m.length;
  }
  return out;
}

Widget _withLabel(
  Widget control,
  Widget? label,
  SketchThemeData theme,
  bool enabled,
) {
  if (label == null) {
    return control;
  }
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      control,
      const SizedBox(width: 10),
      Flexible(
        child: DefaultTextStyle.merge(
          style: theme.textStyle.copyWith(
            color: enabled ? theme.inkColor : theme.mutedInkColor,
          ),
          child: label,
        ),
      ),
    ],
  );
}

Color _ink(SketchThemeData theme, Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? theme.mutedInkColor
    : theme.inkColor;

/// A hand-drawn checkbox whose tick is drawn on when checked.
///
/// With [tristate], a null [value] shows a scribbled dash.
class SketchCheckbox extends StatefulWidget {
  /// Creates a checkbox.
  const SketchCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether checked. Null means mixed, only with [tristate].
  final bool? value;

  /// Called with the new value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Whether the checkbox cycles through a mixed state.
  final bool tristate;

  /// Optional label shown beside the box. Tapping it toggles too.
  final Widget? label;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SketchCheckbox> createState() => _SketchCheckboxState();
}

class _SketchCheckboxState extends State<SketchCheckbox>
    with TickerProviderStateMixin, ToggleableStateMixin {
  @override
  bool? get value => widget.value;

  @override
  ValueChanged<bool?>? get onChanged => widget.onChanged;

  @override
  bool get tristate => widget.tristate;

  @override
  void didUpdateWidget(SketchCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      animateToValue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final Set<WidgetState> s = states;
    final Widget box = SketchFocusRing(
      visible: s.contains(WidgetState.focused),
      outset: 3,
      child: SizedBox.square(
        dimension: 24,
        child: CustomPaint(
          painter: _CheckboxPainter(
            theme: theme,
            seed: Sketcher.seedFor('checkbox', widget.key),
            position: position,
            value: widget.value,
            ink: _ink(theme, s),
            hovered: s.contains(WidgetState.hovered),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        checked: widget.value ?? false,
        mixed: widget.tristate && widget.value == null,
        child: buildToggleableWithChild(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          mouseCursor: WidgetStateMouseCursor.clickable,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            child: _withLabel(box, widget.label, theme, isInteractive),
          ),
        ),
      ),
    );
  }
}

class _CheckboxPainter extends SketchPainter {
  _CheckboxPainter({
    required super.theme,
    required super.seed,
    required this.position,
    required this.value,
    required this.ink,
    required this.hovered,
  }) : super(repaint: position);

  final Animation<double> position;
  final bool? value;
  final Color ink;
  final bool hovered;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect rect = Offset.zero & size;
    SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.rectangle,
      color: ink,
      fill: hovered ? SketchFill.hatch : SketchFill.none,
      fillColor: ink.withValues(alpha: 0.25),
      seed: seed,
    ).paintInto(canvas, rect);
    final Sketcher mark = Sketcher(seed: seed + 1, roughness: theme.roughness);
    if (value == null) {
      final Path dash = Path();
      mark.line(
        dash,
        Offset(5, size.height / 2),
        Offset(size.width - 5, size.height / 2),
      );
      canvas.drawPath(dash, inkPaint(ink, widthFactor: 1.6));
      return;
    }
    final Path check = mark.checkMark(rect.inflate(2).translate(1, -2));
    canvas.drawPath(
      _partial(check, position.value),
      inkPaint(ink, widthFactor: 1.8),
    );
  }

  @override
  bool shouldRepaint(_CheckboxPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.ink != ink ||
      oldDelegate.hovered != hovered ||
      oldDelegate.theme != theme;
}

/// A hand-drawn radio button.
///
/// Must sit below a [RadioGroup] that holds the selected value, which gives
/// you arrow-key navigation between the radios for free:
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (Size? v) => setState(() => size = v!),
///   child: Column(children: [
///     SketchRadio(value: Size.small, label: Text('Small')),
///     SketchRadio(value: Size.large, label: Text('Large')),
///   ]),
/// )
/// ```
class SketchRadio<T> extends StatefulWidget {
  /// Creates a radio button.
  const SketchRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio represents.
  final T value;

  /// Optional label beside the circle.
  final Widget? label;

  /// Whether the radio can be selected.
  final bool enabled;

  /// Whether selecting it again clears the group value.
  final bool toggleable;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SketchRadio<T>> createState() => _SketchRadioState<T>();
}

class _SketchRadioState<T> extends State<SketchRadio<T>> {
  FocusNode? _internalFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(debugLabel: 'SketchRadio'));

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: widget.toggleable,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: enabled,
        builder: (BuildContext context, ToggleableStateMixin state) {
          final Set<WidgetState> s = state.states;
          final Widget circle = SketchFocusRing(
            visible: s.contains(WidgetState.focused),
            shape: SketchShape.ellipse,
            outset: 3,
            child: SizedBox.square(
              dimension: 24,
              child: CustomPaint(
                painter: _RadioPainter(
                  theme: theme,
                  seed: Sketcher.seedFor('radio', widget.value),
                  position: state.position,
                  ink: _ink(theme, s),
                  dot: s.contains(WidgetState.disabled)
                      ? theme.mutedInkColor
                      : theme.accentColor,
                  hovered: s.contains(WidgetState.hovered),
                ),
              ),
            ),
          );
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            child: _withLabel(circle, widget.label, theme, enabled),
          );
        },
      ),
    );
  }
}

class _RadioPainter extends SketchPainter {
  _RadioPainter({
    required super.theme,
    required super.seed,
    required this.position,
    required this.ink,
    required this.dot,
    required this.hovered,
  }) : super(repaint: position);

  final Animation<double> position;
  final Color ink;
  final Color dot;
  final bool hovered;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect rect = Offset.zero & size;
    SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.ellipse,
      color: ink,
      fill: hovered ? SketchFill.hatch : SketchFill.none,
      fillColor: ink.withValues(alpha: 0.25),
      seed: seed,
    ).paintInto(canvas, rect);
    final double t = position.value;
    if (t > 0) {
      final Rect inner = Rect.fromCenter(
        center: rect.center,
        width: size.width * 0.62 * t,
        height: size.height * 0.62 * t,
      );
      SketchDecoration.fromTheme(
        theme,
        shape: SketchShape.ellipse,
        color: dot,
        fill: SketchFill.solid,
        fillColor: dot,
        seed: seed + 3,
      ).copyWith(doubleStroke: false).paintInto(canvas, inner);
    }
  }

  @override
  bool shouldRepaint(_RadioPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.hovered != hovered ||
      oldDelegate.theme != theme;
}

/// A hand-drawn on/off switch: a pill with a knob that slides across and
/// scribbles in the track when on.
class SketchSwitch extends StatefulWidget {
  /// Creates a switch.
  const SketchSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional label beside the switch.
  final Widget? label;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SketchSwitch> createState() => _SketchSwitchState();
}

class _SketchSwitchState extends State<SketchSwitch>
    with TickerProviderStateMixin, ToggleableStateMixin {
  @override
  bool? get value => widget.value;

  @override
  ValueChanged<bool?>? get onChanged =>
      widget.onChanged == null ? null : (bool? v) => widget.onChanged!(v!);

  @override
  bool get tristate => false;

  @override
  void didUpdateWidget(SketchSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      animateToValue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final Set<WidgetState> s = states;
    final Widget track = SketchFocusRing(
      visible: s.contains(WidgetState.focused),
      shape: SketchShape.roundedRectangle,
      outset: 3,
      child: SizedBox(
        width: 52,
        height: 28,
        child: CustomPaint(
          painter: _SwitchPainter(
            theme: theme,
            seed: Sketcher.seedFor('switch', widget.key),
            position: position,
            ink: _ink(theme, s),
            hovered: s.contains(WidgetState.hovered),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        toggled: widget.value,
        child: buildToggleableWithChild(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          mouseCursor: WidgetStateMouseCursor.clickable,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: _withLabel(track, widget.label, theme, isInteractive),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends SketchPainter {
  _SwitchPainter({
    required super.theme,
    required super.seed,
    required this.position,
    required this.ink,
    required this.hovered,
  }) : super(repaint: position);

  final Animation<double> position;
  final Color ink;
  final bool hovered;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final double t = position.value;
    final Rect rect = Offset.zero & size;
    final SketchDecoration track = SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.roundedRectangle,
      color: ink,
      seed: seed,
    ).copyWith(cornerRadius: size.height / 2);
    // Scribble in the track behind the knob as it moves right.
    if (t > 0) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTWH(
            0,
            0,
            size.height / 2 + (size.width - size.height) * t + 4,
            size.height,
          ),
        );
      track
          .copyWith(
            shape: SketchShape.none,
            fill: SketchFill.scribble,
            fillColor: theme.accentColor.withValues(alpha: 0.7),
          )
          .paintInto(canvas, rect);
      canvas.restore();
    }
    track.paintInto(canvas, rect);
    final double d = size.height - 6;
    final Offset c = Offset(
      3 + d / 2 + (size.width - d - 6) * t,
      size.height / 2,
    );
    final Rect knob = Rect.fromCircle(center: c, radius: d / 2);
    canvas.drawOval(knob.deflate(2), Paint()..color = theme.surfaceColor);
    SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.ellipse,
      color: ink,
      strokeWidth: hovered ? theme.strokeWidth + 0.6 : null,
      seed: seed + 2,
    ).paintInto(canvas, knob);
  }

  @override
  bool shouldRepaint(_SwitchPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.hovered != hovered ||
      oldDelegate.theme != theme;
}
