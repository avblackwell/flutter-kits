import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// The size presets for [BrutalButton].
enum BrutalButtonSize {
  /// Compact, for toolbars and dense layouts. Still at least 40 tall.
  small,

  /// The default. Height is the theme's control height.
  medium,

  /// For the one action that matters most on a screen.
  large,
}

/// A loud, outlined button with a hard shadow that sinks onto its shadow
/// when pressed.
///
/// ```dart
/// BrutalButton(
///   onPressed: save,
///   leading: BrutalIcons.check,
///   child: const Text('Save'),
/// )
/// ```
class BrutalButton extends StatelessWidget {
  /// Creates a button.
  const BrutalButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.tone = BrutalTone.primary,
    this.size = BrutalButtonSize.medium,
    this.leading,
    this.trailing,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  });

  /// Called when the button is activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// The fill color role.
  final BrutalTone tone;

  /// The size preset.
  final BrutalButtonSize size;

  /// An icon before the label.
  final BrutalIcons? leading;

  /// An icon after the label.
  final BrutalIcons? trailing;

  /// Whether to fill the available width.
  final bool expand;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Overrides the label read by screen readers.
  final String? semanticLabel;

  /// The label, usually a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final double unit = theme.spacing;
    final (double height, EdgeInsets padding, TextStyle style) = switch (size) {
      BrutalButtonSize.small => (
        40.0,
        EdgeInsets.symmetric(horizontal: unit * 1.5),
        theme.textStyles.label.copyWith(fontSize: 13),
      ),
      BrutalButtonSize.medium => (
        theme.controlHeight,
        EdgeInsets.symmetric(horizontal: unit * 2.5),
        theme.textStyles.label,
      ),
      BrutalButtonSize.large => (
        theme.controlHeight + 12,
        EdgeInsets.symmetric(horizontal: unit * 3.5),
        theme.textStyles.label.copyWith(fontSize: 18),
      ),
    };
    final bool enabled = onPressed != null;
    final Color fill = enabled ? theme.colors.tone(tone) : theme.colors.muted;
    final Color fg = enabled
        ? theme.colors.onToneOf(tone)
        : theme.colors.ink.withValues(alpha: 0.55);
    final double iconSize = style.fontSize! + 4;

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: BrutalPressable(
        onPressed: onPressed,
        onLongPress: onLongPress,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) {
          return BrutalFocusRing(
            visible: states.contains(WidgetState.focused),
            child: BrutalBox(
              color: fill,
              depth: BrutalPressable.depthFor(states),
              padding: padding,
              constraints: BoxConstraints(minHeight: height, minWidth: height),
              alignment: expand ? Alignment.center : null,
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: iconSize),
                child: DefaultTextStyle.merge(
                  style: style.copyWith(color: fg),
                  child: Row(
                    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (leading != null) ...<Widget>[
                        BrutalIcon(leading!),
                        SizedBox(width: unit),
                      ],
                      Flexible(
                        child: semanticLabel == null
                            ? child
                            : ExcludeSemantics(child: child),
                      ),
                      if (trailing != null) ...<Widget>[
                        SizedBox(width: unit),
                        BrutalIcon(trailing!),
                      ],
                    ],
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

/// A square button that shows a single [BrutalIcon].
///
/// [semanticLabel] is required because the button has no visible text.
class BrutalIconButton extends StatelessWidget {
  /// Creates an icon button.
  const BrutalIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.tone = BrutalTone.neutral,
    this.selected = false,
    this.focusNode,
  });

  /// The glyph.
  final BrutalIcons icon;

  /// What the button does, for screen readers.
  final String semanticLabel;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// The fill color role.
  final BrutalTone tone;

  /// Whether the button is toggled on. Selected buttons use the accent fill.
  final bool selected;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool enabled = onPressed != null;
    final BrutalTone effective = selected ? BrutalTone.accent : tone;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: selected,
      label: semanticLabel,
      child: BrutalPressable(
        onPressed: onPressed,
        focusNode: focusNode,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final Color fg = enabled
              ? theme.colors.onToneOf(effective)
              : theme.colors.ink.withValues(alpha: 0.55);
          return BrutalFocusRing(
            visible: states.contains(WidgetState.focused),
            child: BrutalBox(
              color: enabled
                  ? theme.colors.tone(effective)
                  : theme.colors.muted,
              depth: selected
                  ? BrutalDepth.pressed
                  : BrutalPressable.depthFor(states),
              constraints: BoxConstraints.tight(
                Size.square(theme.controlHeight),
              ),
              alignment: Alignment.center,
              child: BrutalIcon(icon, color: fg, size: 22),
            ),
          );
        },
      ),
    );
  }
}
