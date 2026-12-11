import 'package:flutter/widgets.dart';

import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';

/// A ledger row written on paper, with a ruled line beneath it. Selected rows
/// are marked with a highlighter stroke.
///
/// Place inside a `SkeuoPaper` for the intended look.
class SkeuoListTile extends StatelessWidget {
  /// Creates a list row.
  const SkeuoListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.showRule = true,
  });

  /// Primary text.
  final Widget title;

  /// Secondary text below [title].
  final Widget? subtitle;

  /// Widget before the text, such as a `SkeuoLamp` or `SkeuoIcon`.
  final Widget? leading;

  /// Widget after the text, such as a value or chevron.
  final Widget? trailing;

  /// Called when the row is tapped. When null the row is not interactive.
  final VoidCallback? onTap;

  /// Whether the row is marked as selected.
  final bool selected;

  /// Whether to draw the ruled line under the row.
  final bool showRule;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    Widget row(Set<WidgetState> states) {
      final bool hovered = states.contains(WidgetState.hovered);
      final bool focused = states.contains(WidgetState.focused);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? theme.highlighter
              : hovered || focused
              ? theme.highlighter.withValues(alpha: 0.18)
              : theme.highlighter.withValues(alpha: 0),
          border: Border(
            left: BorderSide(
              color: focused ? theme.focus : const Color(0x00000000),
              width: 3,
            ),
            bottom: showRule
                ? BorderSide(color: theme.paperRule.withValues(alpha: 0.8))
                : BorderSide.none,
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: theme.ink, size: 20),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DefaultTextStyle.merge(
                      style: theme.bodyStyle.copyWith(
                        color: theme.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      child: title,
                    ),
                    if (subtitle != null)
                      DefaultTextStyle.merge(
                        style: theme.captionStyle.copyWith(
                          color: theme.inkMuted,
                        ),
                        child: subtitle!,
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 12),
                DefaultTextStyle.merge(
                  style: theme.captionStyle.copyWith(color: theme.inkMuted),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      child: onTap == null
          ? row(const <WidgetState>{})
          : SkeuoPressable(
              onPressed: onTap,
              builder: (
                BuildContext context,
                Set<WidgetState> states,
                Widget? _,
              ) => row(states),
            ),
    );
  }
}
