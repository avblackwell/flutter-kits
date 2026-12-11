import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A list row: optional leading and trailing widgets around a title and
/// subtitle, separated from the next row by a hairline.
///
/// Selected rows carry a heavy rule on the leading edge; pressed rows
/// invert.
class EinkListTile extends StatelessWidget {
  /// Creates a list tile.
  const EinkListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.divider = true,
    this.enabled = true,
  });

  /// Main text.
  final String title;

  /// Secondary text, in faint italic.
  final String? subtitle;

  /// Widget before the text.
  final Widget? leading;

  /// Widget after the text.
  final Widget? trailing;

  /// Called when tapped. If null the row is not interactive.
  final VoidCallback? onTap;

  /// Marks the row as the current one.
  final bool selected;

  /// Draws a hairline under the row.
  final bool divider;

  /// Whether the row responds to input.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final VoidCallback? handler = enabled ? onTap : null;

    Widget row(Set<WidgetState> states) {
      final bool inverted = states.contains(WidgetState.pressed);
      final Color fg = !enabled
          ? theme.faintInk
          : inverted
          ? theme.paper
          : theme.ink;
      final Color sub = inverted ? theme.paper : theme.faintInk;
      return EinkFocusFrame(
        focused: states.contains(WidgetState.focused),
        gap: -3,
        child: Container(
          constraints: BoxConstraints(minHeight: theme.minTapTarget + 12),
          decoration: BoxDecoration(
            color: inverted
                ? theme.ink
                : states.contains(WidgetState.hovered)
                ? theme.wash
                : null,
            border: BorderDirectional(
              start: BorderSide(
                color: selected ? theme.ink : const Color(0x00000000),
                width: theme.ruleWidth * 2,
              ),
              bottom: divider ? theme.hairline : BorderSide.none,
            ),
          ),
          padding: EdgeInsetsDirectional.only(
            start: theme.unit * 2 - (selected ? 0 : 0),
            end: theme.unit * 2,
            top: theme.unit * 1.25,
            bottom: theme.unit * 1.25,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: fg),
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  SizedBox(width: theme.unit * 2),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.typography.title.copyWith(
                          color: fg,
                          fontSize: theme.typography.body.fontSize,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.typography.caption.copyWith(
                            color: enabled ? sub : theme.faintInk,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  SizedBox(width: theme.unit * 2),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      return MergeSemantics(
        child: row(<WidgetState>{if (!enabled) WidgetState.disabled}),
      );
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: handler != null,
        child: EinkPressable(
          onPressed: handler,
          selected: selected,
          builder: (BuildContext context, Set<WidgetState> states) =>
              row(states),
        ),
      ),
    );
  }
}
