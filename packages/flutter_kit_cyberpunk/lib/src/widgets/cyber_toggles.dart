import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../foundation/cyber_interactive.dart';
import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../painting/cyber_glyph.dart';
import '../theme/cyber_theme.dart';

/// A chamfered checkbox with an optional trailing [label].
///
/// Tapping the label toggles the box too. Disabled when [onChanged] is null.
class CyberCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const CyberCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tone = CyberTone.primary,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the box is checked.
  final bool value;

  /// Called with the new value. Null disables the checkbox.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown after the box and used as the semantic label.
  final String? label;

  /// Color role when checked.
  final CyberTone tone;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final VoidCallback? onTap = onChanged == null
        ? null
        : () => onChanged!(!value);

    return CyberInteractive(
      semantics: SemanticsProperties(
        checked: value,
        enabled: onChanged != null,
        label: label,
        onTap: onTap,
      ),
      onTap: onTap,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final bool hot =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        final Color color = disabled
            ? theme.onSurfaceMuted
            : tone.resolve(theme);
        final Widget box = AnimatedContainer(
          duration: duration,
          width: 22,
          height: 22,
          decoration: ShapeDecoration(
            color: value ? color : color.withValues(alpha: hot ? 0.14 : 0.04),
            shape: ChamferBorder(
              side: BorderSide(color: color, width: theme.borderWidth),
              cut: 6,
              corners: ChamferCorners.topRightOnly,
            ),
            shadows: theme.glow(color, strength: value || hot ? 0.8 : 0),
          ),
          child: value
              ? CyberGlyph(
                  CyberGlyphKind.check,
                  size: 22,
                  color: theme.onPrimary,
                  strokeWidth: 2.5,
                )
              : null,
        );
        return CyberFocusBrackets(
          visible: states.contains(WidgetState.focused),
          color: theme.accent,
          child: _Labeled(
            label: label,
            disabled: disabled,
            theme: theme,
            control: box,
          ),
        );
      },
    );
  }
}

/// An on/off switch with a sliding chamfered block.
class CyberSwitch extends StatelessWidget {
  /// Creates a switch.
  const CyberSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tone = CyberTone.primary,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown after the switch and used as the semantic label.
  final String? label;

  /// Color role when on.
  final CyberTone tone;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  static const double _width = 56;
  static const double _height = 26;
  static const double _knob = 22;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final VoidCallback? onTap = onChanged == null
        ? null
        : () => onChanged!(!value);

    return CyberInteractive(
      semantics: SemanticsProperties(
        toggled: value,
        enabled: onChanged != null,
        label: label,
        onTap: onTap,
      ),
      onTap: onTap,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final Color on = disabled ? theme.onSurfaceMuted : tone.resolve(theme);
        final Color color = value ? on : theme.onSurfaceMuted;
        final Widget track = AnimatedContainer(
          duration: duration,
          width: _width,
          height: _height,
          padding: const EdgeInsets.all(2),
          decoration: ShapeDecoration(
            color: color.withValues(alpha: value ? 0.22 : 0.06),
            shape: ChamferBorder(
              side: BorderSide(color: color, width: theme.borderWidth),
              cut: 7,
            ),
            shadows: theme.glow(color, strength: value ? 0.7 : 0),
          ),
          child: Stack(
            children: <Widget>[
              Align(
                alignment: value
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    value ? 'ON' : 'OFF',
                    style: theme.labelStyle(size: 8, color: color),
                  ),
                ),
              ),
              AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: _knob,
                  height: _knob - 4,
                  decoration: ShapeDecoration(
                    color: color,
                    shape: const ChamferBorder(cut: 5),
                  ),
                ),
              ),
            ],
          ),
        );
        return CyberFocusBrackets(
          visible: states.contains(WidgetState.focused),
          color: theme.accent,
          child: _Labeled(
            label: label,
            disabled: disabled,
            theme: theme,
            control: track,
          ),
        );
      },
    );
  }
}

/// A diamond-shaped radio button.
///
/// Place radios inside a [RadioGroup] from `package:flutter/widgets.dart`,
/// which owns the selected value and handles arrow-key navigation:
///
/// ```dart
/// RadioGroup<Mode>(
///   groupValue: mode,
///   onChanged: (Mode? m) => setState(() => mode = m!),
///   child: Column(children: [
///     CyberRadio<Mode>(value: Mode.stealth, label: 'Stealth'),
///     CyberRadio<Mode>(value: Mode.assault, label: 'Assault'),
///   ]),
/// )
/// ```
class CyberRadio<T> extends StatefulWidget {
  /// Creates a radio button for [value].
  const CyberRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.tone = CyberTone.primary,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio represents.
  final T value;

  /// Optional text shown after the diamond and used as the semantic label.
  final String? label;

  /// Whether the radio can be selected. It is also disabled when there is no
  /// enclosing [RadioGroup].
  final bool enabled;

  /// Color role when selected.
  final CyberTone tone;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<CyberRadio<T>> createState() => _CyberRadioState<T>();
}

class _CyberRadioState<T> extends State<CyberRadio<T>> {
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'CyberRadio'));

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;

    return Semantics(
      label: widget.label,
      child: RawRadio<T>(
        value: widget.value,
        groupRegistry: registry,
        enabled: enabled,
        toggleable: false,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        mouseCursor: WidgetStateProperty.resolveWith<MouseCursor>(
          (Set<WidgetState> s) => s.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
        ),
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool selected = state.value ?? false;
          final bool disabled = !enabled;
          final bool hot =
              state.states.contains(WidgetState.hovered) ||
              state.states.contains(WidgetState.focused);
          final Color color = disabled
              ? theme.onSurfaceMuted
              : (selected ? widget.tone.resolve(theme) : theme.onSurfaceMuted);
          final Widget diamond = SizedBox.square(
            dimension: 24,
            child: Center(
              child: Transform.rotate(
                angle: 0.785398,
                child: AnimatedContainer(
                  duration: duration,
                  width: 16,
                  height: 16,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: hot ? 0.16 : 0.04),
                    border: Border.all(
                      color: hot && !selected
                          ? widget.tone.resolve(theme)
                          : color,
                      width: theme.borderWidth,
                    ),
                    boxShadow: theme.glow(color, strength: selected ? 0.8 : 0),
                  ),
                  child: AnimatedOpacity(
                    duration: duration,
                    opacity: selected ? 1 : 0,
                    child: ColoredBox(color: color),
                  ),
                ),
              ),
            ),
          );
          return CyberFocusBrackets(
            visible: state.states.contains(WidgetState.focused),
            color: theme.accent,
            child: _Labeled(
              label: widget.label,
              disabled: disabled,
              theme: theme,
              control: diamond,
            ),
          );
        },
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({
    required this.label,
    required this.disabled,
    required this.theme,
    required this.control,
  });

  final String? label;
  final bool disabled;
  final CyberThemeData theme;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      // Keep a 48x48 hit area around small controls.
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Align(widthFactor: 1, heightFactor: 1, child: control),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          control,
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label!,
              style: theme.labelStyle(
                size: 13,
                weight: FontWeight.w500,
                color: disabled ? theme.onSurfaceMuted : theme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
