import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/terminal_control.dart';
import '../theme/terminal_theme.dart';

/// A text-mode checkbox: `[X] Label`, `[ ] Label`, or `[-] Label` when
/// [tristate] is true and [value] is null.
class TerminalCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const TerminalCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether the box is checked. Null means mixed when [tristate] is true.
  final bool? value;

  /// Called with the new value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Text shown after the box.
  final String label;

  /// Whether the checkbox cycles through a mixed (null) state.
  final bool tristate;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final String mark = switch (value) {
      true => 'X',
      false => ' ',
      null => '-',
    };
    return Semantics(
      checked: value ?? false,
      mixed: tristate && value == null,
      enabled: onChanged != null,
      label: label,
      child: TerminalControl(
        onActivate: onChanged == null ? null : () => onChanged!(_next),
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) =>
            TerminalInk.resolve(theme, states).paint(
              theme,
              ExcludeSemantics(child: Text('[$mark] $label', maxLines: 1)),
            ),
      ),
    );
  }
}

/// A text-mode radio button: `(*) Label` / `( ) Label`.
///
/// Place radios inside a [RadioGroup] which owns the selected value and
/// provides arrow-key navigation between options, as in the framework's own
/// radio widgets.
class TerminalRadio<T> extends StatefulWidget {
  /// Creates a radio button.
  const TerminalRadio({
    super.key,
    required this.value,
    required this.label,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio represents.
  final T value;

  /// Text shown after the marker.
  final String label;

  /// Whether the radio can be selected.
  final bool enabled;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<TerminalRadio<T>> createState() => _TerminalRadioState<T>();
}

class _TerminalRadioState<T> extends State<TerminalRadio<T>> {
  FocusNode? _ownNode;
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  static final WidgetStateProperty<MouseCursor> _cursor =
      WidgetStateProperty.resolveWith<MouseCursor>(
        (Set<WidgetState> s) => s.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      );

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    assert(
      registry != null,
      'TerminalRadio must be placed inside a RadioGroup<$T>.',
    );
    return Semantics(
      label: widget.label,
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: _cursor,
        toggleable: false,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: widget.enabled,
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool on = state.value ?? false;
          // Selection is shown by the marker; inverse video means focus.
          final Set<WidgetState> states = state.states.difference(
            const <WidgetState>{WidgetState.selected},
          );
          return TerminalInk.resolve(theme, states).paint(
            theme,
            ExcludeSemantics(
              child: Text('(${on ? '*' : ' '}) ${widget.label}', maxLines: 1),
            ),
          );
        },
      ),
    );
  }
}

/// A text-mode on/off switch: `Label [ON |off]`.
///
/// The active side is drawn in inverse video. Toggles on tap, Enter or Space;
/// the left and right arrow keys set it off and on.
class TerminalSwitch extends StatelessWidget {
  /// Creates a switch.
  const TerminalSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.onLabel = 'ON',
    this.offLabel = 'OFF',
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Text shown before the switch.
  final String label;

  /// Text of the on side.
  final String onLabel;

  /// Text of the off side.
  final String offLabel;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final bool enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label,
      child: TerminalControl(
        onActivate: enabled ? () => onChanged!(!value) : null,
        focusNode: focusNode,
        autofocus: autofocus,
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowLeft): _SetSwitchIntent(
            false,
          ),
          SingleActivator(LogicalKeyboardKey.arrowRight): _SetSwitchIntent(
            true,
          ),
        },
        actions: <Type, Action<Intent>>{
          _SetSwitchIntent: CallbackAction<_SetSwitchIntent>(
            onInvoke: (_SetSwitchIntent i) {
              if (enabled && i.value != value) onChanged!(i.value);
              return null;
            },
          ),
        },
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final Color on = disabled ? theme.dim : theme.foreground;
          final TerminalInk labelInk = TerminalInk.resolve(theme, states);
          final TerminalInk active = TerminalInk(
            text: theme.background,
            fill: on,
            glow: false,
          );
          final TerminalInk inactive = TerminalInk(
            text: theme.dim,
            fill: null,
            glow: false,
          );
          final int width = onLabel.length > offLabel.length
              ? onLabel.length
              : offLabel.length;
          Widget side(String text, bool isActive) =>
              (isActive ? active : inactive).paint(
                theme,
                Text(' ${text.toUpperCase().padRight(width)} '),
              );
          return ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                labelInk.paint(theme, Text(label)),
                Text(' [', style: theme.styleFor(on)),
                side(onLabel, value),
                Text('|', style: theme.styleFor(on)),
                side(offLabel, !value),
                Text(']', style: theme.styleFor(on)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SetSwitchIntent extends Intent {
  const _SetSwitchIntent(this.value);
  final bool value;
}
