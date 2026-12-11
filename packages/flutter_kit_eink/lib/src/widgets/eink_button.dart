import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_glyph.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// The visual weight of an [EinkButton].
enum EinkButtonVariant {
  /// Solid ink with paper text. One per screen, for the main action.
  filled,

  /// Hairline outline. The default.
  outlined,

  /// Underlined text only, for tertiary actions.
  text,
}

/// A rectangular button. Pressing inverts it for one frame instead of
/// animating.
class EinkButton extends StatelessWidget {
  /// Creates a button with a text [label].
  const EinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = EinkButtonVariant.outlined,
    this.leading,
    this.trailing,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Creates a [EinkButtonVariant.filled] button.
  const EinkButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = EinkButtonVariant.filled;

  /// Creates a [EinkButtonVariant.text] button.
  const EinkButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = EinkButtonVariant.text;

  /// The button text.
  final String label;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Visual weight.
  final EinkButtonVariant variant;

  /// Optional glyph before the label.
  final EinkGlyphs? leading;

  /// Optional glyph after the label.
  final EinkGlyphs? trailing;

  /// Whether to fill the available width.
  final bool expand;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides [label] for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? label,
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool pressed = states.contains(WidgetState.pressed);
          final bool hovered = states.contains(WidgetState.hovered);
          final bool inverted =
              (variant == EinkButtonVariant.filled) != pressed;

          final Color fg = disabled
              ? theme.faintInk
              : inverted
              ? theme.paper
              : theme.ink;
          final Color bg = disabled
              ? (variant == EinkButtonVariant.filled ? theme.wash : theme.paper)
              : inverted
              ? theme.ink
              : hovered
              ? theme.wash
              : theme.paper;

          final Border? border = switch (variant) {
            EinkButtonVariant.text => null,
            _ => Border.all(
              color: disabled ? theme.faintInk : theme.ink,
              width: theme.hairlineWidth,
            ),
          };

          final TextStyle style = theme.typography.label.copyWith(
            color: fg,
            decoration: variant == EinkButtonVariant.text
                ? TextDecoration.underline
                : null,
            decorationColor: fg,
            decorationThickness: hovered ? 2 : 1,
          );

          final Widget content = Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (leading != null) ...<Widget>[
                EinkGlyph(leading!, size: 16, color: fg),
                SizedBox(width: theme.unit),
              ],
              Flexible(
                child: Text(
                  label,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...<Widget>[
                SizedBox(width: theme.unit),
                EinkGlyph(trailing!, size: 16, color: fg),
              ],
            ],
          );

          return EinkFocusFrame(
            focused: states.contains(WidgetState.focused),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: theme.controlHeight,
                minWidth: theme.minTapTarget,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: bg, border: border),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: variant == EinkButtonVariant.text
                        ? theme.unit
                        : theme.unit * 2.5,
                  ),
                  child: Center(widthFactor: 1, child: content),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A square button holding a single glyph.
class EinkIconButton extends StatelessWidget {
  /// Creates an icon button. [semanticLabel] is required because the glyph
  /// alone says nothing to a screen reader.
  const EinkIconButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    this.outlined = false,
    this.selected = false,
    this.focusNode,
  });

  /// The glyph to show.
  final EinkGlyphs glyph;

  /// What the button does, for screen readers.
  final String semanticLabel;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Draws a hairline box around the glyph.
  final bool outlined;

  /// Shows the button inverted, for toggles such as a bookmark.
  final bool selected;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      selected: selected,
      label: semanticLabel,
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: onPressed,
        focusNode: focusNode,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool inverted =
              states.contains(WidgetState.selected) !=
              states.contains(WidgetState.pressed);
          final Color fg = disabled
              ? theme.faintInk
              : inverted
              ? theme.paper
              : theme.ink;
          final Color bg = inverted && !disabled
              ? theme.ink
              : states.contains(WidgetState.hovered)
              ? theme.wash
              : theme.paper;
          return EinkFocusFrame(
            focused: states.contains(WidgetState.focused),
            gap: 1,
            child: Container(
              width: theme.minTapTarget,
              height: theme.minTapTarget,
              decoration: BoxDecoration(
                color: bg,
                border: outlined || inverted
                    ? Border.all(
                        color: disabled ? theme.faintInk : theme.ink,
                        width: theme.hairlineWidth,
                      )
                    : null,
              ),
              alignment: Alignment.center,
              child: EinkGlyph(glyph, size: 20, color: fg),
            ),
          );
        },
      ),
    );
  }
}
