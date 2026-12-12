/// @docImport 'sketch_icon.dart';
library;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// Visual weight of a [SketchButton].
enum SketchButtonVariant {
  /// Highlighter-filled with a hatched shadow. For the main action.
  primary,

  /// Outline with a hatched shadow.
  outlined,

  /// Text only, underlined on hover.
  text,

  /// Red-pencil outline for destructive actions.
  danger,
}

/// A hand-drawn push button.
///
/// Pressing it "pushes" the button onto its shadow. Set [onPressed] to null
/// to disable it.
class SketchButton extends StatelessWidget {
  /// Creates a button.
  const SketchButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.variant = SketchButtonVariant.primary,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.expand = false,
  });

  /// Called when tapped or activated with the keyboard.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Label, usually a [Text].
  final Widget child;

  /// Optional leading icon, usually a [SketchIcon].
  final Widget? icon;

  /// Visual weight.
  final SketchButtonVariant variant;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Overrides the label read by screen readers.
  final String? semanticLabel;

  /// Whether to fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      child: SketchInteractive(
        onTap: onPressed,
        onLongPress: onLongPress,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) =>
            _build(context, theme, states),
      ),
    );
  }

  Widget _build(
    BuildContext context,
    SketchThemeData theme,
    Set<WidgetState> states,
  ) {
    final bool disabled = states.contains(WidgetState.disabled);
    final bool pressed = states.contains(WidgetState.pressed);
    final bool hovered = states.contains(WidgetState.hovered);
    final Color ink = disabled
        ? theme.mutedInkColor
        : variant == SketchButtonVariant.danger
        ? theme.dangerColor
        : theme.inkColor;
    final Color labelColor = variant == SketchButtonVariant.primary && !disabled
        ? theme.onHighlightColor
        : ink;
    final bool raised =
        variant != SketchButtonVariant.text && !disabled && !pressed;
    final Widget label0 = child;
    final int seed = Sketcher.seedFor(
      variant,
      label0 is Text ? label0.data : label0.runtimeType,
      key,
    );

    final Widget label = IconTheme.merge(
      data: IconThemeData(color: labelColor, size: theme.fontSize * 1.2),
      child: DefaultTextStyle.merge(
        style: theme.textStyle.copyWith(
          color: labelColor,
          fontWeight: FontWeight.w600,
          decoration: variant == SketchButtonVariant.text && hovered
              ? TextDecoration.underline
              : null,
          decorationColor: ink,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[icon!, const SizedBox(width: 8)],
            Flexible(child: child),
          ],
        ),
      ),
    );

    final SketchDecoration decoration = SketchDecoration.fromTheme(
      theme,
      shape: variant == SketchButtonVariant.text
          ? SketchShape.none
          : SketchShape.roundedRectangle,
      color: ink,
      strokeWidth: hovered ? theme.strokeWidth + 0.7 : theme.strokeWidth,
      fill: switch (variant) {
        SketchButtonVariant.primary when !disabled => SketchFill.solid,
        SketchButtonVariant.danger when hovered => SketchFill.hatch,
        _ => SketchFill.none,
      },
      fillColor: variant == SketchButtonVariant.danger
          ? theme.dangerColor.withValues(alpha: 0.25)
          : theme.highlightColor,
      shadowOffset: raised ? const Offset(3, 4) : Offset.zero,
      seed: seed,
    );

    return SketchFocusRing(
      visible: states.contains(WidgetState.focused),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Transform.translate(
          offset: pressed && variant != SketchButtonVariant.text
              ? const Offset(2, 3)
              : Offset.zero,
          child: DecoratedBox(
            decoration: decoration,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Center(
                widthFactor: expand ? null : 1,
                heightFactor: 1,
                child: label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular hand-drawn button around an icon.
class SketchIconButton extends StatelessWidget {
  /// Creates an icon button. [tooltip] doubles as the screen reader label.
  const SketchIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.size = 48,
    this.outlined = true,
    this.focusNode,
  });

  /// Called when tapped. Null disables.
  final VoidCallback? onPressed;

  /// The icon, usually a [SketchIcon].
  final Widget icon;

  /// Describes the action for screen readers.
  final String tooltip;

  /// Diameter. Keep at least 48 for touch targets.
  final double size;

  /// Whether to draw the circle.
  final bool outlined;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: tooltip,
      child: SketchInteractive(
        onTap: onPressed,
        focusNode: focusNode,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool hovered = states.contains(WidgetState.hovered);
          final bool pressed = states.contains(WidgetState.pressed);
          final Color ink = disabled ? theme.mutedInkColor : theme.inkColor;
          return SketchFocusRing(
            visible: states.contains(WidgetState.focused),
            shape: SketchShape.ellipse,
            child: SizedBox.square(
              dimension: size,
              child: DecoratedBox(
                decoration: SketchDecoration.fromTheme(
                  theme,
                  shape: outlined || hovered
                      ? SketchShape.ellipse
                      : SketchShape.none,
                  color: ink,
                  fill: pressed ? SketchFill.solid : SketchFill.none,
                  fillColor: theme.highlightColor,
                  seed: Sketcher.seedFor(tooltip),
                ),
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: pressed ? theme.onHighlightColor : ink,
                      size: size * 0.5,
                    ),
                    child: ExcludeSemantics(child: icon),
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
