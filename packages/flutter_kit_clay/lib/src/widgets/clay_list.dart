/// @docImport 'clay_toggles.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/clay_pressable.dart';
import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// A row of clay with leading, title, subtitle and trailing slots.
///
/// At rest it is a gentle lump; it lifts on hover, and when [selected] it is
/// pressed in and tinted.
class ClayListTile extends StatelessWidget {
  /// Creates a list tile.
  const ClayListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  /// The main line.
  final Widget title;

  /// An optional second line.
  final Widget? subtitle;

  /// An optional leading widget, such as a [ClayAvatar].
  final Widget? leading;

  /// An optional trailing widget, such as a [ClaySwitch] or chevron.
  final Widget? trailing;

  /// Called when tapped. Null makes the tile static.
  final VoidCallback? onTap;

  /// Whether the tile is the current selection.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    Widget body(Set<WidgetState> states) {
      final bool interactive = onTap != null;
      final double depth = states.contains(WidgetState.pressed)
          ? -0.6
          : selected
          ? -0.55
          : interactive && states.contains(WidgetState.hovered)
          ? 0.9
          : 0.6;
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: theme.minTapTarget + 16),
        child: ClaySurface(
          depth: depth,
          color: selected
              ? Color.lerp(theme.surface, theme.secondary, 0.4)
              : null,
          outline: states.contains(WidgetState.focused)
              ? theme.focusRing
              : null,
          gloss: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      style: theme.labelStyle,
                      child: title,
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 3),
                      DefaultTextStyle.merge(
                        style: theme.captionStyle,
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 12),
                IconTheme.merge(
                  data: IconThemeData(color: theme.onSurfaceMuted, size: 20),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (onTap == null) {
      return Semantics(
        container: true,
        selected: selected ? true : null,
        child: body(<WidgetState>{if (selected) WidgetState.selected}),
      );
    }
    return ClayPressable(
      onPressed: onTap,
      selected: selected,
      builder: (BuildContext context, Set<WidgetState> states) => body(states),
    );
  }
}

/// A round puffy avatar showing [initials] or any [child].
class ClayAvatar extends StatelessWidget {
  /// Creates an avatar.
  const ClayAvatar({
    super.key,
    this.initials,
    this.child,
    this.color,
    this.size = 44,
    this.semanticLabel,
  }) : assert(initials != null || child != null);

  /// One or two letters.
  final String? initials;

  /// Custom content, such as an image clipped to a circle.
  final Widget? child;

  /// Clay color. Defaults to the theme's secondary color.
  final Color? color;

  /// Diameter.
  final double size;

  /// Who this avatar represents, for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Color c = color ?? theme.secondary;
    final Widget avatar = ClaySurface(
      width: size,
      height: size,
      shape: BoxShape.circle,
      depth: 0.8,
      color: c,
      alignment: Alignment.center,
      child:
          child ??
          Text(
            initials!,
            style: theme.labelStyle.copyWith(
              color: theme.foregroundFor(c),
              fontSize: size * 0.38,
            ),
          ),
    );
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel != null,
      child: avatar,
    );
  }
}

/// A small puffy count or status bubble, usually stacked on an icon.
class ClayBadge extends StatelessWidget {
  /// Creates a badge with [label] text.
  const ClayBadge({super.key, required this.label, this.color});

  /// The text, such as a count.
  final String label;

  /// Clay color. Defaults to the theme's danger color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Color c = color ?? theme.danger;
    return ClaySurface(
      depth: 0.6,
      gloss: false,
      color: c,
      borderRadius: BorderRadius.circular(100),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        label,
        style: theme.labelStyle.copyWith(
          fontSize: 12,
          color: theme.foregroundFor(c),
        ),
      ),
    );
  }
}

/// A scrollbar whose thumb is a soft pastel pebble in a debossed groove.
///
/// Wrap a scrollable with it, passing the same [controller] to both.
class ClayScrollbar extends StatelessWidget {
  /// Creates a scrollbar.
  const ClayScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = true,
    this.thickness = 10,
  });

  /// The scrollable.
  final Widget child;

  /// The scroll controller shared with [child].
  final ScrollController? controller;

  /// Whether the thumb stays visible when not scrolling.
  final bool thumbVisibility;

  /// Width of the thumb and groove.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: thumbVisibility,
      thickness: thickness,
      radius: Radius.circular(thickness / 2),
      trackRadius: Radius.circular(thickness / 2),
      thumbColor: theme.secondary,
      trackColor: Color.lerp(theme.surface, theme.shade, 0.45),
      trackBorderColor: Color.lerp(theme.surface, theme.highlight, 0.6),
      crossAxisMargin: 3,
      mainAxisMargin: 6,
      interactive: true,
      child: child,
    );
  }
}
