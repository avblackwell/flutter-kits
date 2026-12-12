/// @docImport '../foundation/glass_icon.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// The visual weight of a glass button.
enum GlassButtonVariant {
  /// Frosted glass, the default. For most actions.
  glass,

  /// Glass tinted with the accent (or danger) color. For the primary action
  /// on a screen.
  tinted,

  /// No surface until hovered or pressed. For low-emphasis actions.
  plain,
}

class _ButtonColors {
  const _ButtonColors(this.fill, this.foreground, this.border);

  final Color fill;
  final Color foreground;
  final Color? border;

  static _ButtonColors resolve(
    GlassThemeData theme,
    GlassButtonVariant variant,
    bool destructive,
    Set<WidgetState> states,
  ) {
    final Color accent = destructive ? theme.dangerColor : theme.accentColor;
    switch (variant) {
      case GlassButtonVariant.glass:
        return _ButtonColors(
          glassStateTint(theme, theme.surfaceColor, states),
          destructive ? theme.dangerColor : theme.foregroundColor,
          null,
        );
      case GlassButtonVariant.tinted:
        return _ButtonColors(
          glassStateTint(theme, accent.withValues(alpha: 0.92), states),
          theme.onAccentColor,
          theme.highlightColor,
        );
      case GlassButtonVariant.plain:
        final bool active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused);
        return _ButtonColors(
          active
              ? glassStateTint(theme, theme.surfaceColor, states)
              : const Color(0x00000000),
          destructive ? theme.dangerColor : accent,
          active ? null : const Color(0x00000000),
        );
    }
  }
}

/// A frosted glass push button with an optional leading [icon].
///
/// ```dart
/// GlassButton(
///   onPressed: save,
///   variant: GlassButtonVariant.tinted,
///   icon: const GlassIcon(GlassIcons.check),
///   child: const Text('Save'),
/// )
/// ```
class GlassButton extends StatelessWidget {
  /// Creates a glass button.
  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.variant = GlassButtonVariant.glass,
    this.destructive = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Called when the button is activated. The button is disabled when null.
  final VoidCallback? onPressed;

  /// The button's label, usually a [Text].
  final Widget child;

  /// An optional widget shown before [child], usually a [GlassIcon].
  final Widget? icon;

  /// The visual weight of the button.
  final GlassButtonVariant variant;

  /// Whether the button performs a destructive action, which colors it with
  /// [GlassThemeData.dangerColor].
  final bool destructive;

  /// An optional focus node for the button.
  final FocusNode? focusNode;

  /// Whether the button focuses itself when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(theme.radiusMedium);
    final Duration motion = GlassTheme.motionOf(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: GlassInteractionBuilder(
          onTap: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (BuildContext context, Set<WidgetState> states) {
            final _ButtonColors colors = _ButtonColors.resolve(
              theme,
              variant,
              destructive,
              states,
            );
            return GlassFocusRing(
              visible: states.contains(WidgetState.focused),
              borderRadius: radius,
              child: AnimatedScale(
                scale: states.contains(WidgetState.pressed) ? 0.97 : 1,
                duration: motion,
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: glassOpacityFor(states),
                  duration: motion,
                  child: GlassSurface(
                    borderRadius: radius,
                    tint: colors.fill,
                    borderColor: colors.border,
                    blur: variant == GlassButtonVariant.plain ? false : null,
                    sheen: variant == GlassButtonVariant.tinted ? 0.35 : 1,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.label.copyWith(
                        color: colors.foreground,
                      ),
                      textAlign: TextAlign.center,
                      child: IconTheme.merge(
                        data: IconThemeData(color: colors.foreground, size: 18),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (icon != null) ...<Widget>[
                              icon!,
                              const SizedBox(width: 8),
                            ],
                            Flexible(child: child),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A round glass button that shows a single [icon].
///
/// [semanticLabel] is required because an icon alone tells screen reader
/// users nothing.
class GlassIconButton extends StatelessWidget {
  /// Creates a round glass icon button.
  const GlassIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.semanticLabel,
    this.variant = GlassButtonVariant.glass,
    this.size = 44,
    this.focusNode,
  });

  /// Called when the button is activated. The button is disabled when null.
  final VoidCallback? onPressed;

  /// The icon to show, usually a [GlassIcon].
  final Widget icon;

  /// A description of the action for assistive technology.
  final String semanticLabel;

  /// The visual weight of the button.
  final GlassButtonVariant variant;

  /// The diameter of the button. Keep it at least 44 for touch targets.
  final double size;

  /// An optional focus node for the button.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(size / 2);
    final Duration motion = GlassTheme.motionOf(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: GlassInteractionBuilder(
        onTap: onPressed,
        focusNode: focusNode,
        builder: (BuildContext context, Set<WidgetState> states) {
          final _ButtonColors colors = _ButtonColors.resolve(
            theme,
            variant,
            false,
            states,
          );
          return GlassFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: radius,
            child: AnimatedScale(
              scale: states.contains(WidgetState.pressed) ? 0.92 : 1,
              duration: motion,
              child: AnimatedOpacity(
                opacity: glassOpacityFor(states),
                duration: motion,
                child: SizedBox.square(
                  dimension: size,
                  child: GlassSurface(
                    borderRadius: radius,
                    tint: colors.fill,
                    borderColor: colors.border,
                    blur: variant == GlassButtonVariant.plain ? false : null,
                    sheen: variant == GlassButtonVariant.tinted ? 0.35 : 1,
                    child: Center(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: colors.foreground,
                          size: size * 0.45,
                        ),
                        child: icon,
                      ),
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
