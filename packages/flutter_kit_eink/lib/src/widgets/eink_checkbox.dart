import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_glyph.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_labeled.dart';

/// A square checkbox with an optional label. The whole row is the touch
/// target.
///
/// When [tristate] is true, [value] may be null, which draws a bar for a
/// mixed state.
class EinkCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const EinkCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
    this.focusNode,
  }) : assert(tristate || value != null);

  /// Whether the box is checked; null for mixed when [tristate].
  final bool? value;

  /// Called with the next value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Text beside the box.
  final String? label;

  /// Whether null is a valid value.
  final bool tristate;

  /// Optional focus node.
  final FocusNode? focusNode;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final VoidCallback? onPressed = onChanged == null
        ? null
        : () => onChanged!(_next);
    return Semantics(
      container: true,
      checked: value ?? false,
      mixed: tristate && value == null,
      enabled: onChanged != null,
      label: label,
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: onPressed,
        focusNode: focusNode,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool pressed = states.contains(WidgetState.pressed);
          final Color line = disabled ? theme.faintInk : theme.ink;
          final bool filled = (value != false) != pressed;
          final Widget box = Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: filled && !disabled ? theme.ink : theme.paper,
              border: Border.all(color: line, width: theme.hairlineWidth),
            ),
            child: switch (value) {
              true => EinkGlyph(
                EinkGlyphs.check,
                size: 18,
                color: disabled ? line : theme.paper,
              ),
              null => EinkGlyph(
                EinkGlyphs.minus,
                size: 18,
                color: disabled ? line : theme.paper,
              ),
              false => null,
            },
          );
          return EinkLabeled(
            control: EinkFocusFrame(
              focused: states.contains(WidgetState.focused),
              gap: 2,
              child: box,
            ),
            label: label,
            disabled: disabled,
            hovered: states.contains(WidgetState.hovered),
          );
        },
      ),
    );
  }
}
