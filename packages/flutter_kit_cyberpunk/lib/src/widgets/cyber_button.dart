import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../foundation/cyber_interactive.dart';
import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../painting/cyber_glyph.dart';
import '../theme/cyber_theme.dart';

/// Visual weight of a [CyberButton].
enum CyberButtonVariant {
  /// Neon fill with dark text. For the main action.
  solid,

  /// Neon outline, transparent fill.
  outline,

  /// Text only, outline appears on hover and focus.
  ghost,
}

/// A chamfered HUD button.
///
/// Disabled when [onPressed] is null. Activates on tap, Enter and Space, and
/// shows a bracket focus ring for keyboard users.
class CyberButton extends StatelessWidget {
  /// Creates a button with a text [label].
  const CyberButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CyberButtonVariant.solid,
    this.tone = CyberTone.primary,
    this.glyph,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.expand = false,
  });

  /// Text shown on the button. Rendered in upper case.
  final String label;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Fill style.
  final CyberButtonVariant variant;

  /// Color role.
  final CyberTone tone;

  /// Optional leading glyph.
  final CyberGlyphKind? glyph;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the label announced by screen readers.
  final String? semanticLabel;

  /// Whether to fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final Color base = tone.resolve(theme);

    return CyberInteractive(
      semantics: SemanticsProperties(
        button: true,
        enabled: onPressed != null,
        label: semanticLabel ?? label,
        onTap: onPressed,
      ),
      onTap: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final bool hovered = states.contains(WidgetState.hovered);
        final bool pressed = states.contains(WidgetState.pressed);
        final bool focused = states.contains(WidgetState.focused);
        final Color color = disabled ? theme.onSurfaceMuted : base;

        final (Color fill, Color fg, Color border) = switch (variant) {
          CyberButtonVariant.solid => (
            pressed ? color.withValues(alpha: 0.7) : color,
            disabled ? theme.surface : theme.onPrimary,
            color,
          ),
          CyberButtonVariant.outline => (
            color.withValues(alpha: pressed ? 0.28 : (hovered ? 0.14 : 0.04)),
            color,
            color,
          ),
          CyberButtonVariant.ghost => (
            color.withValues(alpha: pressed ? 0.2 : (hovered ? 0.1 : 0)),
            color,
            hovered || focused ? color : const Color(0x00000000),
          ),
        };

        final double glowStrength = disabled
            ? 0
            : (pressed ? 1.2 : (hovered || focused ? 1 : 0.45));

        Widget content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (glyph != null) ...<Widget>[
              CyberGlyph(glyph!, size: 16, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: theme.labelStyle(size: 13, color: fg),
              ),
            ),
          ],
        );

        content = AnimatedContainer(
          duration: duration,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: ShapeDecoration(
            color: fill,
            shape: ChamferBorder(
              side: BorderSide(color: border, width: theme.borderWidth),
              cut: theme.cutSize * 0.75,
            ),
            shadows: variant == CyberButtonVariant.ghost && !hovered
                ? null
                : theme.glow(color, strength: glowStrength),
          ),
          alignment: expand ? Alignment.center : null,
          child: content,
        );

        return CyberFocusBrackets(
          visible: focused,
          color: theme.accent,
          child: content,
        );
      },
    );
  }
}
