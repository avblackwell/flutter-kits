import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// The color role of a [PixelButton].
enum PixelButtonVariant {
  /// Filled with [PixelThemeData.primary].
  primary,

  /// Filled with [PixelThemeData.secondary].
  secondary,

  /// Filled with [PixelThemeData.danger], for destructive actions.
  danger,

  /// Filled with [PixelThemeData.surface].
  neutral,
}

/// A chunky, beveled button that sinks into its drop shadow when pressed.
///
/// Activates on tap, Enter or Space. Disabled when [onPressed] is null.
class PixelButton extends StatelessWidget {
  /// Creates a button with a text [label] and optional leading [icon].
  const PixelButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.variant = PixelButtonVariant.primary,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Called when the button is activated. The button is disabled if null.
  final VoidCallback? onPressed;

  /// The button's text.
  final String label;

  /// An optional bitmap icon shown before [label].
  final PixelIconData? icon;

  /// The button's color role.
  final PixelButtonVariant variant;

  /// Whether the button fills the available width.
  final bool expand;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      child: PixelTappable(
        excludeChildSemantics: true,
        onTap: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, PixelControlState state) {
          final (Color fill, Color content) = pixelButtonColors(
            theme,
            variant,
            state,
          );
          return PixelPressable(
            state: state,
            fill: fill,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.px(4),
                vertical: theme.px(1),
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    PixelIcon(icon!, color: content),
                    SizedBox(width: theme.px(2)),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: theme.labelStyle.copyWith(color: content),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A square button showing only a bitmap icon.
///
/// [semanticLabel] is required because the button has no visible text.
class PixelIconButton extends StatelessWidget {
  /// Creates an icon button.
  const PixelIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.semanticLabel,
    this.variant = PixelButtonVariant.neutral,
    this.focusNode,
  });

  /// Called when the button is activated. The button is disabled if null.
  final VoidCallback? onPressed;

  /// The icon to show.
  final PixelIconData icon;

  /// What the button does, for screen readers.
  final String semanticLabel;

  /// The button's color role.
  final PixelButtonVariant variant;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      child: PixelTappable(
        excludeChildSemantics: true,
        onTap: onPressed,
        focusNode: focusNode,
        builder: (BuildContext context, PixelControlState state) {
          final (Color fill, Color content) = pixelButtonColors(
            theme,
            variant,
            state,
          );
          return PixelPressable(
            state: state,
            fill: fill,
            child: Padding(
              padding: EdgeInsets.all(theme.px(1)),
              child: PixelIcon(icon, color: content),
            ),
          );
        },
      ),
    );
  }
}

/// Resolves the fill and content colors of a button-like control.
(Color fill, Color content) pixelButtonColors(
  PixelThemeData theme,
  PixelButtonVariant variant,
  PixelControlState state,
) {
  if (!state.enabled) {
    return (theme.disabled, theme.textMuted);
  }
  final (Color base, Color on) = switch (variant) {
    PixelButtonVariant.primary => (theme.primary, theme.onPrimary),
    PixelButtonVariant.secondary => (theme.secondary, theme.onSecondary),
    PixelButtonVariant.danger => (theme.danger, theme.onDanger),
    PixelButtonVariant.neutral => (theme.surface, theme.text),
  };
  if (state.hovered && !state.pressed) {
    return (Color.lerp(base, const Color(0xFFFFFFFF), 0.15)!, on);
  }
  return (base, on);
}

/// The raised frame used by buttons: it reserves one art pixel for its drop
/// shadow and shifts into it while [state] is pressed.
class PixelPressable extends StatelessWidget {
  /// Creates a pressable frame.
  const PixelPressable({
    super.key,
    required this.state,
    required this.fill,
    required this.child,
  });

  /// The current interaction state.
  final PixelControlState state;

  /// The frame's fill color.
  final Color fill;

  /// The frame's content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final double p = theme.pixelSize;
    final bool down = state.pressed;
    PixelDecoration decoration = PixelDecoration.fromTheme(
      theme,
      color: fill,
      shadow: state.enabled,
    );
    if (down) {
      decoration = decoration.copyWith(
        bevel: PixelBevel.sunken,
        removeShadow: true,
      );
    }
    return Padding(
      padding: EdgeInsets.only(
        left: down ? p : 0,
        top: down ? p : 0,
        right: down ? 0 : p,
        bottom: down ? 0 : p,
      ),
      child: PixelFocusOutline(
        visible: state.focused,
        child: DecoratedBox(
          decoration: decoration,
          child: Padding(padding: decoration.padding, child: child),
        ),
      ),
    );
  }
}
