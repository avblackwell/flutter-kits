import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// Lays out a control and its optional label, keeping the whole row at
/// least the theme's control height so it is easy to hit.
class _LabeledControl extends StatelessWidget {
  const _LabeledControl({
    required this.control,
    this.label,
    this.enabled = true,
  });

  final Widget control;
  final Widget? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    if (label == null) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: theme.controlHeight,
          minWidth: theme.controlHeight,
        ),
        child: Center(widthFactor: 1, child: control),
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          control,
          SizedBox(width: theme.spacing * 1.5),
          Flexible(
            child: DefaultTextStyle.merge(
              style: theme.textStyles.label.copyWith(
                color: enabled ? null : theme.colors.ink.withValues(alpha: 0.5),
              ),
              child: label!,
            ),
          ),
        ],
      ),
    );
  }
}

/// A chunky square checkbox, with an optional tappable label.
///
/// When [tristate] is true, [value] may be null, which is drawn as a dash
/// and reported to screen readers as mixed.
class BrutalCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const BrutalCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.tone = BrutalTone.success,
    this.label,
    this.focusNode,
  }) : assert(tristate || value != null);

  /// Whether the box is checked. Null means mixed and needs [tristate].
  final bool? value;

  /// Called with the next value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Whether null is an allowed value.
  final bool tristate;

  /// The fill color role when checked.
  final BrutalTone tone;

  /// An optional label drawn to the right and merged into the semantics.
  final Widget? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool enabled = onChanged != null;
    final bool on = value ?? true;
    return MergeSemantics(
      child: Semantics(
        checked: value ?? false,
        mixed: tristate && value == null,
        enabled: enabled,
        child: BrutalPressable(
          onPressed: enabled ? () => onChanged!(_next) : null,
          focusNode: focusNode,
          builder: (BuildContext context, Set<WidgetState> states) {
            final Color fill = !enabled
                ? theme.colors.muted
                : on
                ? theme.colors.tone(tone)
                : theme.colors.surface;
            return _LabeledControl(
              enabled: enabled,
              label: label,
              control: BrutalFocusRing(
                visible: states.contains(WidgetState.focused),
                gap: 3,
                child: BrutalBox(
                  color: fill,
                  shadowScale: 0.6,
                  depth: BrutalPressable.depthFor(states),
                  constraints: BoxConstraints.tight(const Size.square(30)),
                  alignment: Alignment.center,
                  child: value == false
                      ? null
                      : BrutalIcon(
                          value == null ? BrutalIcons.minus : BrutalIcons.check,
                          size: 22,
                          color: theme.colors.onToneOf(tone),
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

/// A radio button for use inside a [RadioGroup].
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (Size? v) => setState(() => size = v!),
///   child: const Column(children: [
///     BrutalRadio(value: Size.small, label: Text('Small')),
///     BrutalRadio(value: Size.large, label: Text('Large')),
///   ]),
/// )
/// ```
///
/// Arrow keys move the selection within the group.
class BrutalRadio<T> extends StatefulWidget {
  /// Creates a radio button.
  const BrutalRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
    this.tone = BrutalTone.accent,
    this.autofocus = false,
  });

  /// The value this button selects.
  final T value;

  /// An optional label, also tappable.
  final Widget? label;

  /// Whether the button can be selected.
  final bool enabled;

  /// Whether tapping the selected button clears the group value.
  final bool toggleable;

  /// The fill color role of the selected dot.
  final BrutalTone tone;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<BrutalRadio<T>> createState() => _BrutalRadioState<T>();
}

class _BrutalRadioState<T> extends State<BrutalRadio<T>> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'BrutalRadio');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: const WidgetStateProperty.fromMap(
          <WidgetStatesConstraint, MouseCursor>{
            WidgetState.disabled: SystemMouseCursors.basic,
            WidgetState.any: SystemMouseCursors.click,
          },
        ),
        toggleable: widget.toggleable,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: enabled,
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool selected = state.value ?? false;
          final Set<WidgetState> states = state.states;
          return _LabeledControl(
            enabled: enabled,
            label: widget.label,
            control: BrutalFocusRing(
              visible: states.contains(WidgetState.focused),
              gap: 3,
              child: BrutalBox(
                color: enabled ? theme.colors.surface : theme.colors.muted,
                shadowScale: 0.6,
                borderRadius: BorderRadius.circular(15),
                depth: !enabled
                    ? BrutalDepth.flat
                    : states.contains(WidgetState.pressed)
                    ? BrutalDepth.pressed
                    : states.contains(WidgetState.hovered)
                    ? BrutalDepth.lifted
                    : BrutalDepth.raised,
                constraints: BoxConstraints.tight(const Size.square(30)),
                alignment: Alignment.center,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: BrutalistTheme.motionOf(context),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: theme.colors.tone(widget.tone),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colors.ink,
                        width: theme.borderWidth - 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// An on/off switch: a block-shaped thumb that slams from one end of an
/// outlined track to the other.
class BrutalSwitch extends StatelessWidget {
  /// Creates a switch.
  const BrutalSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.tone = BrutalTone.success,
    this.label,
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// The track fill color role when on.
  final BrutalTone tone;

  /// An optional label, also tappable.
  final Widget? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  static const double _trackWidth = 62;
  static const double _trackHeight = 34;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool enabled = onChanged != null;
    final Duration motion = BrutalistTheme.motionOf(context) * 2;
    final double thumb = _trackHeight - theme.borderWidth * 2 - 8;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        child: BrutalPressable(
          onPressed: enabled ? () => onChanged!(!value) : null,
          focusNode: focusNode,
          builder: (BuildContext context, Set<WidgetState> states) {
            return _LabeledControl(
              enabled: enabled,
              label: label,
              control: BrutalFocusRing(
                visible: states.contains(WidgetState.focused),
                gap: 3,
                child: BrutalBox(
                  color: !enabled
                      ? theme.colors.muted
                      : value
                      ? theme.colors.tone(tone)
                      : theme.colors.surface,
                  shadowScale: 0.6,
                  borderRadius: BorderRadius.circular(
                    theme.radius == 0 ? 0 : _trackHeight / 2,
                  ),
                  depth: BrutalPressable.depthFor(states),
                  constraints: BoxConstraints.tight(
                    const Size(_trackWidth, _trackHeight),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: AnimatedAlign(
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    duration: motion,
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: thumb,
                      height: thumb,
                      decoration: BoxDecoration(
                        color: enabled
                            ? theme.colors.ink
                            : theme.colors.ink.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(
                          theme.radius == 0 ? 0 : thumb / 2,
                        ),
                      ),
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
