import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../foundation/cyber_interactive.dart';
import '../foundation/cyber_motion.dart';
import '../theme/cyber_theme.dart';

/// A list row with a selection bar on the leading edge.
class CyberListTile extends StatelessWidget {
  /// Creates a list row. It is interactive only when [onTap] is set.
  const CyberListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.tone = CyberTone.primary,
  });

  /// Primary text.
  final String title;

  /// Secondary text below [title].
  final String? subtitle;

  /// Widget before the text, such as a `CyberGlyph`.
  final Widget? leading;

  /// Widget after the text, such as a `CyberTag`.
  final Widget? trailing;

  /// Called when the row is activated.
  final VoidCallback? onTap;

  /// Whether the row is the current selection.
  final bool selected;

  /// Color role of the selection bar and hover tint.
  final CyberTone tone;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final Color color = tone.resolve(theme);

    Widget row(Set<WidgetState> states) {
      final bool hot =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused);
      return AnimatedContainer(
        duration: duration,
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.14)
              : (hot ? color.withValues(alpha: 0.07) : null),
          border: BorderDirectional(
            start: BorderSide(
              color: selected
                  ? color
                  : (hot
                        ? color.withValues(alpha: 0.5)
                        : const Color(0x00000000)),
              width: 3,
            ),
            bottom: BorderSide(color: theme.gridLine),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.labelStyle(
                      size: 14,
                      color: selected ? color : theme.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: theme.labelStyle(
                          size: 11,
                          weight: FontWeight.w400,
                          color: theme.onSurfaceMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 14),
              trailing!,
            ],
          ],
        ),
      );
    }

    if (onTap == null) {
      return Semantics(
        selected: selected,
        container: true,
        child: row(const <WidgetState>{}),
      );
    }
    return CyberInteractive(
      semantics: SemanticsProperties(
        button: true,
        selected: selected,
        onTap: onTap,
        label: subtitle == null ? title : '$title\n$subtitle',
      ),
      onTap: onTap,
      selected: selected,
      builder: (BuildContext context, Set<WidgetState> states) =>
          CyberFocusBrackets(
            visible: states.contains(WidgetState.focused),
            color: theme.accent,
            child: row(states),
          ),
    );
  }
}
