import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A rounded-rectangle push button.
///
/// The button inverts while pressed. Set [isDefault] for the button that
/// Enter would trigger in a dialog: it gets a heavy outer ring. A null
/// [onPressed] disables the button and dithers its label.
class MonoButton extends StatefulWidget {
  /// Creates a push button.
  const MonoButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDefault = false,
    this.minWidth = 64,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Creates a push button with a plain text label.
  MonoButton.text(
    String label, {
    super.key,
    required this.onPressed,
    this.isDefault = false,
    this.minWidth = 64,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : child = Text(label, textAlign: TextAlign.center);

  /// Called on tap, Space or Enter. Null disables the button.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// Draws the heavy "default action" ring.
  final bool isDefault;

  /// Minimum width of the button face.
  final double minWidth;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the label read by screen readers.
  final String? semanticLabel;

  @override
  State<MonoButton> createState() => _MonoButtonState();
}

class _MonoButtonState extends State<MonoButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(MonoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double ring = widget.isDefault ? 4 * theme.pixel : 0;
    final Color fg = _pressed ? theme.paper : theme.ink;

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed?.call(),
          ),
        },
        child: GestureDetector(
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          child: CustomPaint(
            painter: _ButtonPainter(
              theme: theme,
              pressed: _pressed,
              ring: ring,
            ),
            child: Padding(
              padding: EdgeInsets.all(ring),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: widget.minWidth,
                  minHeight: 22,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  child: MonoFocusRing(
                    focused: _focused,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 1,
                    ),
                    child: MonoDisabledMask(
                      enabled: _enabled,
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: fg),
                        textAlign: TextAlign.center,
                        child: IconTheme.merge(
                          data: IconThemeData(color: fg),
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonPainter extends CustomPainter {
  const _ButtonPainter({
    required this.theme,
    required this.pressed,
    required this.ring,
  });

  final MonoThemeData theme;
  final bool pressed;
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outer = Offset.zero & size;
    final Rect face = outer.deflate(ring);
    final double r = theme.buttonRadius;
    if (ring > 0) {
      final RRect outerR = RRect.fromRectAndRadius(
        outer,
        Radius.circular(r + ring),
      );
      MonoPainting.strokeRRect(canvas, outerR, theme.ink, 3 * theme.pixel);
    }
    final RRect faceR = RRect.fromRectAndRadius(face, Radius.circular(r));
    MonoPainting.fillRRect(canvas, faceR, pressed ? theme.ink : theme.paper);
    MonoPainting.strokeRRect(canvas, faceR, theme.ink, theme.stroke);
  }

  @override
  bool shouldRepaint(_ButtonPainter old) =>
      old.theme != theme || old.pressed != pressed || old.ring != ring;
}
