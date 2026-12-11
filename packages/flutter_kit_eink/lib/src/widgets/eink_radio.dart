import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_labeled.dart';

/// A round radio button with an optional label.
///
/// Place radios under a [RadioGroup] (from `package:flutter/widgets.dart`),
/// which owns the selected value and gives arrow-key navigation within the
/// group:
///
/// ```dart
/// RadioGroup<Font>(
///   groupValue: font,
///   onChanged: (f) => setState(() => font = f!),
///   child: Column(children: [
///     EinkRadio(value: Font.serif, label: 'Serif'),
///     EinkRadio(value: Font.sans, label: 'Sans'),
///   ]),
/// )
/// ```
class EinkRadio<T> extends StatefulWidget {
  /// Creates a radio for [value].
  const EinkRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio selects.
  final T value;

  /// Text beside the dot.
  final String? label;

  /// Whether the radio responds to input.
  final bool enabled;

  /// Whether selecting the selected radio clears the group.
  final bool toggleable;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<EinkRadio<T>> createState() => _EinkRadioState<T>();
}

class _EinkRadioState<T> extends State<EinkRadio<T>> {
  FocusNode? _ownNode;
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'EinkRadio'));

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return Semantics(
      label: widget.label,
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
        ),
        toggleable: widget.toggleable,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: enabled,
        builder: (BuildContext context, ToggleableStateMixin state) {
          final bool selected = state.value ?? false;
          final bool disabled = !enabled;
          final Color line = disabled ? theme.faintInk : theme.ink;
          final Widget dot = Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state.states.contains(WidgetState.pressed)
                  ? theme.wash
                  : theme.paper,
              border: Border.all(color: line, width: theme.hairlineWidth),
            ),
            alignment: Alignment.center,
            child: selected
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: line,
                    ),
                  )
                : null,
          );
          return ExcludeSemantics(
            child: EinkLabeled(
              control: EinkFocusFrame(
                focused: state.states.contains(WidgetState.focused),
                gap: 2,
                child: dot,
              ),
              label: widget.label,
              disabled: disabled,
              hovered: state.states.contains(WidgetState.hovered) && enabled,
            ),
          );
        },
      ),
    );
  }
}
