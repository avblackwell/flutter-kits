import 'package:flutter/widgets.dart';

import '../foundation/clay_pressable.dart';
import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// The color role of a clay button.
enum ClayTone {
  /// Plain clay in the surface color.
  neutral,

  /// The theme's primary accent.
  primary,

  /// The theme's secondary accent.
  secondary,

  /// The theme's danger color, for destructive actions.
  danger,
}

/// Resolves a [ClayTone] to a clay color in [theme].
Color clayToneColor(ClayThemeData theme, ClayTone tone) => switch (tone) {
  ClayTone.neutral => theme.surface,
  ClayTone.primary => theme.primary,
  ClayTone.secondary => theme.secondary,
  ClayTone.danger => theme.danger,
};

/// The depth a pressable piece of clay should have in [states].
double clayDepthFor(Set<WidgetState> states, {double rest = 1}) {
  if (states.contains(WidgetState.disabled)) return rest * 0.25;
  if (states.contains(WidgetState.pressed)) return -0.7;
  if (states.contains(WidgetState.hovered)) return rest * 1.25;
  return rest;
}

/// A puffy clay button that sinks into the surface when pressed.
///
/// ```dart
/// ClayButton(
///   tone: ClayTone.primary,
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
class ClayButton extends StatelessWidget {
  /// Creates a clay button.
  const ClayButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tone = ClayTone.neutral,
    this.leading,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.expand = false,
    this.semanticLabel,
  });

  /// Called when tapped or activated with Enter or Space. Null disables it.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// The label, usually a [Text].
  final Widget child;

  /// An optional glyph or icon before the label.
  final Widget? leading;

  /// The color role.
  final ClayTone tone;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Whether to fill the available width.
  final bool expand;

  /// Overrides the label read by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Color color = clayToneColor(theme, tone);
    return ClayPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final Color fg = disabled
            ? theme.onSurfaceMuted
            : theme.foregroundFor(color);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: theme.minTapTarget,
            minWidth: theme.minTapTarget,
          ),
          child: ClaySurface(
            depth: clayDepthFor(states),
            color: disabled ? theme.surface : color,
            outline: states.contains(WidgetState.focused)
                ? theme.focusRing
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: DefaultTextStyle(
              style: theme.labelStyle.copyWith(color: fg),
              textAlign: TextAlign.center,
              child: IconTheme(
                data: IconThemeData(color: fg, size: 20),
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(width: 8),
                    ],
                    Flexible(child: child),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A round clay button holding a single glyph or icon.
///
/// Always give it a [semanticLabel], since it has no visible text.
class ClayIconButton extends StatelessWidget {
  /// Creates a round icon button.
  const ClayIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.semanticLabel,
    this.tone = ClayTone.neutral,
    this.size = 52,
    this.focusNode,
  });

  /// Called when activated. Null disables it.
  final VoidCallback? onPressed;

  /// The glyph or icon.
  final Widget icon;

  /// The label read by screen readers.
  final String semanticLabel;

  /// The color role.
  final ClayTone tone;

  /// Diameter of the button. Kept at least as large as the tap target.
  final double size;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Color color = clayToneColor(theme, tone);
    final double d = size < theme.minTapTarget ? theme.minTapTarget : size;
    return ClayPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        return ClaySurface(
          width: d,
          height: d,
          shape: BoxShape.circle,
          depth: clayDepthFor(states),
          color: disabled ? theme.surface : color,
          outline: states.contains(WidgetState.focused)
              ? theme.focusRing
              : null,
          alignment: Alignment.center,
          child: IconTheme(
            data: IconThemeData(
              color: disabled
                  ? theme.onSurfaceMuted
                  : theme.foregroundFor(color),
              size: d * 0.44,
            ),
            child: icon,
          ),
        );
      },
    );
  }
}

/// A small pill that toggles between puffy (off) and pressed-in, tinted (on).
class ClayChip extends StatelessWidget {
  /// Creates a toggle chip.
  const ClayChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.leading,
    this.tone = ClayTone.secondary,
  });

  /// The chip text.
  final String label;

  /// Whether the chip is on.
  final bool selected;

  /// Called with the new value. Null disables the chip.
  final ValueChanged<bool>? onSelected;

  /// An optional leading glyph.
  final Widget? leading;

  /// The tint used when selected.
  final ClayTone tone;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Color tint = clayToneColor(theme, tone);
    return ClayPressable(
      onPressed: onSelected == null ? null : () => onSelected!(!selected),
      selected: selected,
      isButton: false,
      checked: selected,
      semanticLabel: label,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final double depth = states.contains(WidgetState.pressed)
            ? -0.7
            : selected
            ? -0.55
            : clayDepthFor(states, rest: 0.7);
        final Color fg = disabled
            ? theme.onSurfaceMuted
            : selected
            ? theme.foregroundFor(tint)
            : theme.onSurface;
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.minTapTarget),
          child: Center(
            widthFactor: 1,
            child: ClaySurface(
              depth: depth,
              color: selected ? tint : theme.surface,
              borderRadius: BorderRadius.circular(100),
              outline: states.contains(WidgetState.focused)
                  ? theme.focusRing
                  : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: IconTheme(
                data: IconThemeData(color: fg, size: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: theme.labelStyle.copyWith(
                        color: fg,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
