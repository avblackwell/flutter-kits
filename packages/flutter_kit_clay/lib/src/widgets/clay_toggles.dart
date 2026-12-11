import 'package:flutter/widgets.dart';

import '../foundation/clay_glyph.dart';
import '../foundation/clay_pressable.dart';
import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// Lays out a control next to an optional text label, keeping the whole row
/// at least one tap target tall.
class _LabeledRow extends StatelessWidget {
  const _LabeledRow({required this.control, this.label, this.disabled = false});

  final Widget control;
  final String? label;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: theme.minTapTarget,
        minWidth: theme.minTapTarget,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: theme.minTapTarget,
            height: theme.minTapTarget,
            child: Center(child: control),
          ),
          if (label != null)
            Flexible(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text(
                  label!,
                  style: theme.bodyStyle.copyWith(
                    color: disabled ? theme.onSurfaceMuted : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A debossed clay well that fills with a puffy, ticked pebble when checked.
class ClayCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const ClayCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
  });

  /// Whether the box is checked.
  final bool value;

  /// Called with the new value. Null disables the checkbox.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown beside the box. Tapping it also toggles.
  final String? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Duration duration = ClayTheme.durationOf(context);
    return ClayPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      focusNode: focusNode,
      isButton: false,
      checked: value,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final Widget box = ClaySurface(
          width: 28,
          height: 28,
          depth: -0.8,
          borderRadius: BorderRadius.circular(theme.radiusSmall * 0.75),
          outline: states.contains(WidgetState.focused)
              ? theme.focusRing
              : null,
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: value ? 1 : 0,
            duration: duration,
            curve: value ? Curves.easeOutBack : Curves.easeIn,
            child: ClaySurface(
              width: 22,
              height: 22,
              depth: 0.6,
              gloss: false,
              color: disabled ? theme.disabledFill : theme.primary,
              borderRadius: BorderRadius.circular(theme.radiusSmall * 0.6),
              alignment: Alignment.center,
              child: ClayGlyph(
                ClayGlyphs.check,
                size: 16,
                strokeWidth: 3.2,
                color: theme.onPrimary,
              ),
            ),
          ),
        );
        return _LabeledRow(control: box, label: label, disabled: disabled);
      },
    );
  }
}

/// A debossed clay track with a puffy knob that slides across when on.
class ClaySwitch extends StatelessWidget {
  /// Creates a switch.
  const ClaySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown beside the switch.
  final String? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Duration duration = ClayTheme.durationOf(context);
    const double width = 58;
    const double height = 32;
    const double knob = 26;
    return ClayPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      focusNode: focusNode,
      isButton: false,
      toggled: value,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final Widget track = GestureDetector(
          excludeFromSemantics: true,
          onHorizontalDragEnd: disabled
              ? null
              : (DragEndDetails d) {
                  final double v = d.primaryVelocity ?? 0;
                  if (v.abs() < 50) return;
                  final bool next =
                      (Directionality.of(context) == TextDirection.ltr) ==
                      (v > 0);
                  if (next != value) onChanged!(next);
                },
          child: ClaySurface(
            width: width,
            height: height,
            depth: -0.8,
            color: value && !disabled
                ? Color.lerp(theme.surface, theme.primary, 0.55)
                : theme.surface,
            borderRadius: BorderRadius.circular(height / 2),
            outline: states.contains(WidgetState.focused)
                ? theme.focusRing
                : null,
            child: AnimatedAlign(
              duration: duration,
              curve: Curves.easeOutBack,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all((height - knob) / 2),
                child: ClaySurface(
                  width: knob,
                  height: knob,
                  shape: BoxShape.circle,
                  depth: states.contains(WidgetState.pressed) ? 0.4 : 0.9,
                  color: value && !disabled ? theme.primary : theme.surface,
                ),
              ),
            ),
          ),
        );
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.minTapTarget),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (label != null)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 14),
                    child: Text(
                      label!,
                      style: theme.bodyStyle.copyWith(
                        color: disabled ? theme.onSurfaceMuted : null,
                      ),
                    ),
                  ),
                ),
              track,
            ],
          ),
        );
      },
    );
  }
}

/// A round debossed socket that holds a puffy bead when selected.
///
/// Place radios under a [RadioGroup], which owns the selected value and
/// provides arrow-key navigation between options:
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (Size? v) => setState(() => size = v!),
///   child: const Column(children: <Widget>[
///     ClayRadio<Size>(value: Size.small, label: 'Small'),
///     ClayRadio<Size>(value: Size.large, label: 'Large'),
///   ]),
/// )
/// ```
class ClayRadio<T> extends StatefulWidget {
  /// Creates a radio button for [value].
  const ClayRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
  });

  /// The value this radio selects.
  final T value;

  /// Optional text beside the socket. Tapping it also selects.
  final String? label;

  /// Whether the radio can be selected.
  final bool enabled;

  /// Whether tapping the selected radio clears the group's value.
  final bool toggleable;

  @override
  State<ClayRadio<T>> createState() => _ClayRadioState<T>();
}

class _ClayRadioState<T> extends State<ClayRadio<T>> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'ClayRadio');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Duration duration = ClayTheme.durationOf(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return RawRadio<T>(
      value: widget.value,
      mouseCursor: WidgetStateMouseCursor.clickable,
      toggleable: widget.toggleable,
      focusNode: _focusNode,
      autofocus: false,
      groupRegistry: registry,
      enabled: enabled,
      builder: (BuildContext context, ToggleableStateMixin state) {
        final bool selected = state.value ?? false;
        final Widget socket = ClaySurface(
          width: 28,
          height: 28,
          shape: BoxShape.circle,
          depth: -0.8,
          outline: state.states.contains(WidgetState.focused)
              ? theme.focusRing
              : null,
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: selected ? 1 : 0,
            duration: duration,
            curve: selected ? Curves.easeOutBack : Curves.easeIn,
            child: ClaySurface(
              width: 16,
              height: 16,
              shape: BoxShape.circle,
              depth: 0.7,
              gloss: false,
              color: enabled ? theme.secondary : theme.disabledFill,
            ),
          ),
        );
        return _LabeledRow(
          control: socket,
          label: widget.label,
          disabled: !enabled,
        );
      },
    );
  }
}
