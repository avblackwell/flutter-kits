import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

const PixelIconData _tick = PixelIconData(<String>[
  '......#',
  '.....##',
  '#...##.',
  '##.##..',
  '.###...',
  '..#....',
]);

const PixelIconData _radioRing = PixelIconData(<String>[
  '..#####..',
  '.#+++++#.',
  '#+++++++#',
  '#+++++++#',
  '#+++++++#',
  '#+++++++#',
  '#+++++++#',
  '.#+++++#.',
  '..#####..',
]);

const PixelIconData _radioDot = PixelIconData(<String>[
  '.###.',
  '#####',
  '#####',
  '#####',
  '.###.',
]);

/// A label placed after a control, with a gap of two art pixels.
class _Labeled extends StatelessWidget {
  const _Labeled({
    required this.control,
    required this.label,
    required this.enabled,
  });

  final Widget control;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return control;
    }
    final PixelThemeData theme = PixelTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        control,
        SizedBox(width: theme.px(3)),
        Flexible(
          child: Text(
            label!,
            style: theme.labelStyle.copyWith(
              color: enabled ? theme.text : theme.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// A square, sunken checkbox with a chunky tick.
///
/// Tapping the box or its [label] toggles it. Disabled when [onChanged] is
/// null.
class PixelCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const PixelCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
  });

  /// Whether the box is checked.
  final bool value;

  /// Called with the new value when toggled.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown after the box.
  final String? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final bool enabled = onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: PixelTappable(
          onTap: enabled ? () => onChanged!(!value) : null,
          focusNode: focusNode,
          builder: (BuildContext context, PixelControlState state) {
            final Widget box = PixelFocusOutline(
              visible: state.focused,
              child: Container(
                width: theme.px(11),
                height: theme.px(11),
                decoration: PixelDecoration.fromTheme(
                  theme,
                  bevel: PixelBevel.sunken,
                  color: enabled
                      ? (state.hovered ? theme.surface : null)
                      : theme.disabled,
                ),
                alignment: Alignment.center,
                child: value
                    ? PixelIcon(
                        _tick,
                        color: enabled ? theme.success : theme.textMuted,
                      )
                    : null,
              ),
            );
            return _Labeled(control: box, label: label, enabled: enabled);
          },
        ),
      ),
    );
  }
}

/// A round pixel radio button that joins the nearest [RadioGroup] of type
/// [T].
///
/// Wrap a set of radios in a [RadioGroup] that holds the selected value and
/// handles changes; the group also provides arrow-key navigation.
class PixelRadio<T> extends StatefulWidget {
  /// Creates a radio button for [value].
  const PixelRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.focusNode,
  });

  /// The value this radio represents.
  final T value;

  /// Optional text shown after the radio.
  final String? label;

  /// Whether the radio can be selected.
  final bool enabled;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  State<PixelRadio<T>> createState() => _PixelRadioState<T>();
}

class _PixelRadioState<T> extends State<PixelRadio<T>> {
  FocusNode? _ownFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
        ),
        toggleable: false,
        focusNode: _focusNode,
        autofocus: false,
        groupRegistry: registry,
        enabled: enabled,
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool selected = state.value ?? false;
          final Color well = !enabled
              ? theme.disabled
              : state.states.contains(WidgetState.hovered)
              ? theme.surface
              : theme.surfaceSunken;
          final Widget control = PixelFocusOutline(
            visible: state.states.contains(WidgetState.focused),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                PixelIcon(_radioRing, color: theme.outline, accent: well),
                if (selected)
                  PixelIcon(
                    _radioDot,
                    color: enabled ? theme.primary : theme.textMuted,
                  ),
              ],
            ),
          );
          return _Labeled(
            control: control,
            label: widget.label,
            enabled: enabled,
          );
        },
      ),
    );
  }
}

/// An on/off lever: a sunken track with a raised block that jumps across.
class PixelSwitch extends StatelessWidget {
  /// Creates a switch.
  const PixelSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when toggled. Disabled when null.
  final ValueChanged<bool>? onChanged;

  /// Optional text shown after the switch.
  final String? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final bool enabled = onChanged != null;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: PixelTappable(
          onTap: enabled ? () => onChanged!(!value) : null,
          focusNode: focusNode,
          builder: (BuildContext context, PixelControlState state) {
            final Color track = !enabled
                ? theme.disabled
                : value
                ? theme.secondary
                : theme.surfaceSunken;
            final Widget lever = PixelFocusOutline(
              visible: state.focused,
              child: Container(
                width: theme.px(20),
                height: theme.px(10),
                decoration: PixelDecoration.fromTheme(
                  theme,
                  bevel: PixelBevel.sunken,
                  color: track,
                ),
                child: AnimatedAlign(
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 120),
                  curve: const PixelSteppedCurve(3),
                  child: Container(
                    width: theme.px(8),
                    height: theme.px(6),
                    decoration: PixelDecoration.fromTheme(
                      theme,
                      color: enabled
                          ? (state.hovered
                                ? Color.lerp(
                                    theme.surface,
                                    const Color(0xFFFFFFFF),
                                    0.15,
                                  )
                                : theme.surface)
                          : theme.disabled,
                      shadow: false,
                      notched: false,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: theme.px(2),
                      height: theme.px(2),
                      color: value && enabled ? theme.success : theme.shade,
                    ),
                  ),
                ),
              ),
            );
            return _Labeled(control: lever, label: label, enabled: enabled);
          },
        ),
      ),
    );
  }
}
