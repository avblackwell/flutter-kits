import 'package:flutter/widgets.dart';

import '../foundation/terminal_control.dart';
import '../theme/terminal_theme.dart';

/// Visual emphasis of a [TerminalButton].
enum TerminalButtonVariant {
  /// `[ LABEL ]`
  standard,

  /// `< LABEL >`, drawn in the accent colour: the default action.
  primary,

  /// `[ LABEL ]` in the error colour: destructive actions.
  danger,
}

/// A text-mode push button: `[ OK ]`.
///
/// Focus, hover and press are shown with inverse video. Activates on tap,
/// Enter or Space. Disabled when [onPressed] is null.
class TerminalButton extends StatelessWidget {
  /// Creates a button.
  const TerminalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TerminalButtonVariant.standard,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.dense = false,
  });

  /// Button text. Shown in upper case.
  final String label;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Visual emphasis.
  final TerminalButtonVariant variant;

  /// Label for assistive technologies, if different from [label].
  final String? semanticLabel;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Drops the inner padding: `[X]` instead of `[ X ]`.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final Color color = switch (variant) {
      TerminalButtonVariant.standard => theme.foreground,
      TerminalButtonVariant.primary => theme.accent,
      TerminalButtonVariant.danger => theme.error,
    };
    final (String open, String close) = variant == TerminalButtonVariant.primary
        ? ('<', '>')
        : ('[', ']');
    final String pad = dense ? '' : ' ';
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? label,
      child: TerminalControl(
        onActivate: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) {
          final TerminalInk ink = TerminalInk.resolve(
            theme,
            states,
            color: color,
          );
          return ink.paint(
            theme,
            ExcludeSemantics(
              child: Text(
                '$open$pad${label.toUpperCase()}$pad$close',
                maxLines: 1,
              ),
            ),
          );
        },
      ),
    );
  }
}
