import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';

/// The material a [SkeuoButton] is made from.
enum SkeuoButtonVariant {
  /// Stitched leather with stamped lettering.
  leather,

  /// Brushed steel with engraved lettering.
  metal,

  /// Polished brass, used for primary actions.
  brass,
}

/// A physical push button that sinks into its surface when pressed.
///
/// ```dart
/// SkeuoButton(
///   onPressed: save,
///   variant: SkeuoButtonVariant.brass,
///   child: const Text('Save'),
/// )
/// ```
class SkeuoButton extends StatelessWidget {
  /// Creates a button.
  const SkeuoButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = SkeuoButtonVariant.leather,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Called when the button is activated. When null the button is disabled.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// The material of the button.
  final SkeuoButtonVariant variant;

  /// An optional widget before the label, such as a `SkeuoIcon`.
  final Widget? leading;

  /// Space between the edge and the label.
  final EdgeInsetsGeometry padding;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Overrides the label read by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(theme.radius * 0.8);
    final Color labelColor = switch (variant) {
      SkeuoButtonVariant.leather => theme.engraving,
      SkeuoButtonVariant.metal ||
      SkeuoButtonVariant.brass => Color.lerp(theme.ink, theme.shadow, 0.3)!,
    };

    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SkeuoPressable(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states, Widget? _) {
          final bool pressed = states.contains(WidgetState.pressed);
          final bool disabled = states.contains(WidgetState.disabled);
          final bool hovered = states.contains(WidgetState.hovered);
          final CustomPainter painter = switch (variant) {
            SkeuoButtonVariant.leather => LeatherPainter(
              theme: theme,
              borderRadius: radius,
              stitched: false,
            ),
            SkeuoButtonVariant.metal => BrushedMetalPainter(
              theme: theme,
              borderRadius: radius,
            ),
            SkeuoButtonVariant.brass => BrushedMetalPainter(
              theme: theme,
              borderRadius: radius,
              brass: true,
            ),
          };
          return SkeuoFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: BorderRadius.circular(theme.radius * 0.8 + 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: raisedShadows(
                  theme,
                  elevation: pressed || disabled ? 0.25 : 0.9,
                ),
              ),
              child: Opacity(
                opacity: disabled ? 0.55 : 1,
                child: CustomPaint(
                  painter: painter,
                  foregroundPainter: _ButtonOverlayPainter(
                    radius: radius,
                    color: pressed
                        ? theme.shadow.withValues(alpha: 0.22)
                        : hovered
                        ? theme.sheen.withValues(alpha: 0.08)
                        : null,
                  ),
                  child: Padding(
                    padding: padding,
                    child: IconTheme.merge(
                      data: IconThemeData(color: labelColor, size: 18),
                      child: DefaultTextStyle.merge(
                        style: theme.labelStyle.copyWith(color: labelColor),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ButtonOverlayPainter extends CustomPainter {
  const _ButtonOverlayPainter({required this.radius, this.color});

  final BorderRadius radius;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final Color? c = color;
    if (c != null) {
      canvas.drawRRect(radius.toRRect(Offset.zero & size), Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_ButtonOverlayPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
