import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_labeled.dart';

/// An on/off switch drawn as a two-cell plate, the active cell inverted.
///
/// There is no sliding thumb: the state changes in one frame, which reads
/// cleanly on e-ink and needs no motion to understand.
class EinkSwitch extends StatelessWidget {
  /// Creates a switch.
  const EinkSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.offText = 'Off',
    this.onText = 'On',
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Text after the plate.
  final String? label;

  /// Text in the off cell.
  final String offText;

  /// Text in the on cell.
  final String onText;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final VoidCallback? onPressed = onChanged == null
        ? null
        : () => onChanged!(!value);
    return Semantics(
      container: true,
      toggled: value,
      enabled: onChanged != null,
      label: label,
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: onPressed,
        focusNode: focusNode,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final Color line = disabled ? theme.faintInk : theme.ink;
          Widget cell(String text, bool active) {
            return Container(
              constraints: const BoxConstraints(minWidth: 40),
              height: 26,
              padding: EdgeInsets.symmetric(horizontal: theme.unit),
              alignment: Alignment.center,
              color: active ? line : theme.paper,
              child: Text(
                text,
                style: theme.typography.caption.copyWith(
                  color: active ? theme.paper : line,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            );
          }

          final Widget plate = DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: line, width: theme.hairlineWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                cell(offText, !value),
                Container(width: theme.hairlineWidth, height: 26, color: line),
                cell(onText, value),
              ],
            ),
          );
          return EinkLabeled(
            control: EinkFocusFrame(
              focused: states.contains(WidgetState.focused),
              gap: 2,
              child: plate,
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
