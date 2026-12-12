/// @docImport '../foundation/glass_icon.dart';
/// @docImport 'glass_toggles.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A row in a list with optional [leading], [subtitle] and [trailing]
/// widgets.
///
/// List tiles are meant to sit on a glass panel such as [GlassCard], so they
/// draw no surface of their own until hovered, pressed or [selected].
class GlassListTile extends StatelessWidget {
  /// Creates a list tile.
  const GlassListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.focusNode,
  });

  /// The main text, usually a [Text].
  final Widget title;

  /// Secondary text below [title].
  final Widget? subtitle;

  /// A widget before the text, such as a [GlassIcon] or [GlassAvatar].
  final Widget? leading;

  /// A widget after the text, such as a [GlassSwitch] or chevron.
  final Widget? trailing;

  /// Called when the tile is tapped. The tile is not interactive when null.
  final VoidCallback? onTap;

  /// Whether the tile is the current selection.
  final bool selected;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(theme.radiusMedium - 4);

    Widget tile(Set<WidgetState> states) {
      final bool active =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.focused);
      final Color fill = selected
          ? theme.accentColor.withValues(alpha: 0.18)
          : active
          ? glassStateTint(theme, theme.surfaceColor, states)
          : const Color(0x00000000);
      return GlassFocusRing(
        visible: states.contains(WidgetState.focused),
        borderRadius: radius,
        child: AnimatedContainer(
          duration: GlassTheme.motionOf(context),
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(borderRadius: radius, color: fill),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(
                    color: selected
                        ? theme.accentColor
                        : theme.secondaryForegroundColor,
                    size: 20,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(
                        color: theme.foregroundColor,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: title,
                    ),
                    if (subtitle != null)
                      DefaultTextStyle.merge(
                        style: theme.textTheme.caption.copyWith(
                          color: theme.secondaryForegroundColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        child: subtitle!,
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 12),
                IconTheme.merge(
                  data: IconThemeData(
                    color: theme.secondaryForegroundColor,
                    size: 18,
                  ),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (onTap == null) {
      return MergeSemantics(
        child: Semantics(
          selected: selected,
          child: tile(const <WidgetState>{}),
        ),
      );
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: GlassInteractionBuilder(
          onTap: onTap,
          focusNode: focusNode,
          selected: selected,
          builder: (BuildContext context, Set<WidgetState> states) =>
              tile(states),
        ),
      ),
    );
  }
}

/// A raised glass panel for grouping related content, with an optional
/// [title] header.
class GlassCard extends StatelessWidget {
  /// Creates a glass card.
  const GlassCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    this.elevation = GlassElevation.raised,
  });

  /// The card's content.
  final Widget child;

  /// An optional heading shown above [child].
  final String? title;

  /// An optional widget at the end of the header row.
  final Widget? trailing;

  /// Space around the content.
  final EdgeInsetsGeometry padding;

  /// How far the card floats above the backdrop.
  final GlassElevation elevation;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return GlassSurface(
      elevation: elevation,
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null || trailing != null) ...<Widget>[
            Row(
              children: <Widget>[
                if (title != null)
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!,
                        style: theme.textTheme.title.copyWith(
                          color: theme.foregroundColor,
                        ),
                      ),
                    ),
                  ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

/// A round avatar on glass showing [initials] or a custom [child].
class GlassAvatar extends StatelessWidget {
  /// Creates an avatar.
  const GlassAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.color,
    this.semanticLabel,
  }) : assert(initials != null || child != null);

  /// Up to two letters shown in the avatar.
  final String? initials;

  /// A custom widget, such as an image, shown instead of [initials].
  final Widget? child;

  /// The diameter.
  final double size;

  /// A tint for the avatar. Defaults to the accent color.
  final Color? color;

  /// Who the avatar represents, for assistive technology.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Color tint = color ?? theme.accentColor;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(size / 2),
          tint: tint.withValues(alpha: 0.55),
          child: ClipOval(
            child: Center(
              child:
                  child ??
                  Text(
                    initials!,
                    style: theme.textTheme.label.copyWith(
                      color: theme.onAccentColor,
                      fontSize: size * 0.38,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small glass pill showing a count or short status, such as "New".
class GlassBadge extends StatelessWidget {
  /// Creates a badge.
  const GlassBadge({super.key, required this.label, this.color});

  /// The badge text.
  final String label;

  /// The badge tint. Defaults to the accent color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return GlassSurface(
      borderRadius: BorderRadius.circular(999),
      tint: (color ?? theme.accentColor).withValues(alpha: 0.8),
      blur: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        label,
        style: theme.textTheme.caption.copyWith(
          color: theme.onAccentColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
