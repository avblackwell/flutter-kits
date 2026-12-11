import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A row for lists: optional leading and trailing widgets around a title
/// and subtitle, inside an outlined block.
///
/// Tappable tiles lift on hover and sink when pressed. Selected tiles take
/// the [selectedTone] fill. Stack tiles in a [Column] or [ListView] with a
/// gap of at least the theme's shadow offset so shadows do not collide.
class BrutalListTile extends StatelessWidget {
  /// Creates a list tile.
  const BrutalListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.selectedTone = BrutalTone.accent,
    this.enabled = true,
  });

  /// The main text.
  final Widget title;

  /// Secondary text under [title].
  final Widget? subtitle;

  /// A widget before the text, such as an icon or avatar.
  final Widget? leading;

  /// A widget after the text, such as a chevron or switch.
  final Widget? trailing;

  /// Called on tap. Null makes the tile static.
  final VoidCallback? onTap;

  /// Whether the tile is the current selection.
  final bool selected;

  /// The fill color role when selected.
  final BrutalTone selectedTone;

  /// Whether the tile responds to input.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool interactive = enabled && onTap != null;
    final Color fg = selected
        ? theme.colors.onToneOf(selectedTone)
        : enabled
        ? theme.colors.ink
        : theme.colors.ink.withValues(alpha: 0.5);

    Widget content(Set<WidgetState> states) {
      return BrutalFocusRing(
        visible: states.contains(WidgetState.focused),
        gap: 3,
        child: BrutalBox(
          color: selected
              ? theme.colors.tone(selectedTone)
              : enabled
              ? theme.colors.surface
              : theme.colors.muted,
          shadowScale: 0.8,
          depth: !enabled
              ? BrutalDepth.flat
              : interactive
              ? BrutalPressable.depthFor(states)
              : BrutalDepth.raised,
          constraints: BoxConstraints(minHeight: theme.controlHeight + 8),
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing * 2,
            vertical: theme.spacing,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: fg),
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  SizedBox(width: theme.spacing * 2),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DefaultTextStyle.merge(
                        style: theme.textStyles.label.copyWith(
                          color: fg,
                          fontSize: 16,
                        ),
                        child: title,
                      ),
                      if (subtitle != null)
                        DefaultTextStyle.merge(
                          style: theme.textStyles.caption.copyWith(color: fg),
                          child: subtitle!,
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  SizedBox(width: theme.spacing * 2),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      );
    }

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        selected: selected,
        enabled: enabled,
        child: onTap == null
            ? content(const <WidgetState>{})
            : BrutalPressable(
                onPressed: interactive ? onTap : null,
                selected: selected,
                builder: (BuildContext context, Set<WidgetState> states) =>
                    content(states),
              ),
      ),
    );
  }
}
