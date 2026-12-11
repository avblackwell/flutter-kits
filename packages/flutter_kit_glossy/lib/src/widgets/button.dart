import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';

/// Visual weight of a [GlossyButton].
enum GlossyButtonVariant {
  /// A saturated gel in the theme accent: the default action.
  primary,

  /// A pale neutral gel for secondary actions.
  secondary,
}

/// A candy-gel push button with a specular highlight and soft drop shadow.
class GlossyButton extends StatelessWidget {
  /// Creates a button with a text [label].
  const GlossyButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.variant = GlossyButtonVariant.primary,
    this.color,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Called when the button is activated; null disables it.
  final VoidCallback? onPressed;

  /// The button text.
  final String label;

  /// Optional widget shown before [label], usually an icon or glyph.
  final Widget? icon;

  /// Visual weight of the button.
  final GlossyButtonVariant variant;

  /// Overrides the gel color chosen by [variant].
  final Color? color;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides [label] for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final gel =
        color ??
        switch (variant) {
          GlossyButtonVariant.primary => theme.accent,
          GlossyButtonVariant.secondary => theme.neutral,
        };
    final foreground = variant == GlossyButtonVariant.primary || color != null
        ? theme.onAccent
        : theme.text;
    final radius = BorderRadius.circular(theme.controlHeight / 2);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? label,
      container: true,
      child: GlossyPressable(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, states) {
          final pressed = states.contains(WidgetState.pressed);
          final hovered = states.contains(WidgetState.hovered);
          final disabled = states.contains(WidgetState.disabled);
          final hsl = HSLColor.fromColor(gel);
          final shown = hovered && !pressed
              ? hsl.withLightness((hsl.lightness + 0.05).clamp(0, 1)).toColor()
              : gel;
          return AnimatedOpacity(
            opacity: disabled ? theme.disabledOpacity : 1,
            duration: theme.animationDuration,
            child: GlossyFocusGlow(
              visible: states.contains(WidgetState.focused),
              color: theme.focusRing,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: theme.controlHeight,
                  minWidth: theme.controlHeight * 2.5,
                ),
                child: GelSurface(
                  color: shown,
                  borderRadius: radius,
                  glossStrength: theme.glossStrength,
                  pressed: pressed,
                  shadowColor: disabled ? null : theme.shadow,
                  shadowBlur: theme.shadowBlur,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.controlHeight * 0.6,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (icon != null) ...<Widget>[
                          IconTheme.merge(
                            data: IconThemeData(color: foreground, size: 16),
                            child: icon!,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.labelStyle.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w600,
                              shadows: <Shadow>[
                                Shadow(
                                  color: const Color(
                                    0xFF000000,
                                  ).withValues(alpha: 0.25),
                                  offset: const Offset(0, 1),
                                  blurRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A round gel "orb" button holding a single glyph, such as a toolbar or
/// window control.
class GlossyOrbButton extends StatelessWidget {
  /// Creates an orb button. [semanticLabel] is required because the button
  /// has no visible text.
  const GlossyOrbButton({
    super.key,
    required this.onPressed,
    required this.child,
    required this.semanticLabel,
    this.color,
    this.size = 28,
    this.focusNode,
  });

  /// Called when activated; null disables it.
  final VoidCallback? onPressed;

  /// The glyph, usually an [Icon] or a small [CustomPaint].
  final Widget child;

  /// Accessible name of the button.
  final String semanticLabel;

  /// Gel color; defaults to the theme accent.
  final Color? color;

  /// Diameter of the orb.
  final double size;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = BorderRadius.circular(size / 2);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      container: true,
      child: GlossyPressable(
        onPressed: onPressed,
        focusNode: focusNode,
        builder: (context, states) {
          final disabled = states.contains(WidgetState.disabled);
          return Opacity(
            opacity: disabled ? theme.disabledOpacity : 1,
            child: GlossyFocusGlow(
              visible: states.contains(WidgetState.focused),
              color: theme.focusRing,
              borderRadius: radius,
              child: SizedBox.square(
                dimension: size,
                child: GelSurface(
                  color: color ?? theme.accent,
                  borderRadius: radius,
                  glossStrength: theme.glossStrength,
                  pressed: states.contains(WidgetState.pressed),
                  shadowColor: disabled ? null : theme.shadow,
                  shadowBlur: theme.shadowBlur / 2,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: theme.onAccent,
                        size: size * 0.55,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
