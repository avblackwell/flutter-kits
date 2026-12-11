import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../foundation/glyphs.dart';
import '../theme/retro95_theme.dart';

/// A sunken check box with an optional text label.
///
/// The label is part of the hit target and of the accessible name.
class Retro95Checkbox extends StatefulWidget {
  /// Creates a check box. Pass a null [onChanged] to disable it.
  const Retro95Checkbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
    this.autofocus = false,
    this.focusNode,
  }) : assert(tristate || value != null);

  /// Whether the box is checked. Null means "mixed" and requires [tristate].
  final bool? value;

  /// Called with the next value when toggled. Null disables the control.
  final ValueChanged<bool?>? onChanged;

  /// Optional label shown to the right of the box.
  final Widget? label;

  /// Whether the control cycles through a third, mixed (null) state.
  final bool tristate;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  @override
  State<Retro95Checkbox> createState() => _Retro95CheckboxState();
}

class _Retro95CheckboxState extends State<Retro95Checkbox> {
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onChanged != null;

  void _toggle() {
    final bool? next = switch (widget.value) {
      false => true,
      true => widget.tristate ? null : false,
      null => false,
    };
    widget.onChanged?.call(next);
  }

  void _setPressed(bool v) {
    if (v != _pressed) {
      setState(() => _pressed = v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool? value = widget.value;
    final Color boxColor = (_enabled && !_pressed)
        ? theme.fieldBackground
        : theme.face;
    final Color checkColor = (_enabled && value != null)
        ? theme.text
        : theme.disabledText;

    final Widget box = SizedBox.square(
      dimension: Retro95Metrics.checkboxSize,
      child: Retro95Bevel(
        style: Retro95BevelStyle.field,
        color: boxColor,
        child: value ?? true
            ? Center(
                child: Retro95GlyphIcon(
                  Retro95Glyph.check,
                  color: checkColor,
                  size: const Size(7, 7),
                ),
              )
            : null,
      ),
    );

    return MergeSemantics(
      child: Semantics(
        checked: value ?? false,
        mixed: value == null ? true : null,
        enabled: _enabled,
        child: FocusableActionDetector(
          enabled: _enabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _toggle(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: !_enabled,
            onTapDown: _enabled ? (_) => _setPressed(true) : null,
            onTapUp: _enabled ? (_) => _setPressed(false) : null,
            onTapCancel: _enabled ? () => _setPressed(false) : null,
            onTap: _enabled ? _toggle : null,
            child: _LabeledControl(
              control: box,
              label: widget.label,
              enabled: _enabled,
              focused: _focused,
            ),
          ),
        ),
      ),
    );
  }
}

/// A round option button. Place several inside a [RadioGroup] that owns the
/// selected value:
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (s) => setState(() => size = s!),
///   child: Column(children: [
///     Retro95Radio(value: Size.small, label: Text('Small')),
///     Retro95Radio(value: Size.large, label: Text('Large')),
///   ]),
/// )
/// ```
///
/// Built on the framework's [RawRadio], so it gets the standard radio
/// semantics and keyboard handling.
class Retro95Radio<T> extends StatefulWidget {
  /// Creates an option button for [value].
  const Retro95Radio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
  });

  /// The value this button represents.
  final T value;

  /// Optional label shown to the right of the button.
  final Widget? label;

  /// Whether the button can be selected.
  final bool enabled;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  @override
  State<Retro95Radio<T>> createState() => _Retro95RadioState<T>();
}

class _Retro95RadioState<T> extends State<Retro95Radio<T>> {
  FocusNode? _internalNode;
  FocusNode get _node =>
      widget.focusNode ??
      (_internalNode ??= FocusNode(debugLabel: 'Retro95Radio'));

  @override
  void dispose() {
    _internalNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    final Retro95ThemeData theme = Retro95Theme.of(context);

    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        groupRegistry: registry,
        enabled: enabled,
        toggleable: false,
        autofocus: widget.autofocus,
        focusNode: _node,
        mouseCursor: const WidgetStatePropertyAll<MouseCursor>(
          SystemMouseCursors.basic,
        ),
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool selected = state.value ?? false;
          final bool pressed = state.downPosition != null;
          return _LabeledControl(
            enabled: enabled,
            focused: state.states.contains(WidgetState.focused),
            label: widget.label,
            control: CustomPaint(
              size: const Size.square(Retro95Metrics.radioSize),
              painter: _RadioPainter(
                theme: theme,
                selected: selected,
                fill: (enabled && !pressed)
                    ? theme.fieldBackground
                    : theme.face,
                dot: enabled ? theme.text : theme.disabledText,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter({
    required this.theme,
    required this.selected,
    required this.fill,
    required this.dot,
  });

  final Retro95ThemeData theme;
  final bool selected;
  final Color fill;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const double topLeftStart = 3 * 3.14159265 / 4; // 135deg
    const double half = 3.14159265;

    void ring(double radius, Color topLeft, Color bottomRight) {
      final Rect rect = Rect.fromCircle(center: c, radius: radius);
      canvas
        ..drawArc(rect, topLeftStart, half, false, stroke..color = topLeft)
        ..drawArc(
          rect,
          topLeftStart + half,
          half,
          false,
          stroke..color = bottomRight,
        );
    }

    canvas.drawCircle(c, r - 1.5, Paint()..color = fill);
    ring(r - 0.5, theme.shadow, theme.highlight);
    ring(r - 1.5, theme.darkShadow, theme.light);
    if (selected) {
      canvas.drawCircle(c, 2, Paint()..color = dot);
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.selected != selected ||
      old.fill != fill ||
      old.dot != dot ||
      old.theme != theme;
}

/// Lays out a check box / radio next to its label with the dotted focus ring
/// around the label, matching classic desktop behaviour.
class _LabeledControl extends StatelessWidget {
  const _LabeledControl({
    required this.control,
    required this.label,
    required this.enabled,
    required this.focused,
  });

  final Widget control;
  final Widget? label;
  final bool enabled;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final Widget? label = this.label;
    if (label == null) {
      return Retro95FocusRing(
        visible: focused,
        child: Padding(padding: const EdgeInsets.all(2), child: control),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        control,
        const SizedBox(width: 6),
        Flexible(
          child: Retro95FocusRing(
            visible: focused,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
              child: Retro95Label(enabled: enabled, child: label),
            ),
          ),
        ),
      ],
    );
  }
}
