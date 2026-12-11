import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';

/// A beveled push button.
///
/// Activates on tap, and on Space / Enter when focused. Set [isDefault] for
/// the dialog's default button, which gets an extra dark outline.
class Retro95Button extends StatefulWidget {
  /// Creates a push button. Pass a null [onPressed] to disable it.
  const Retro95Button({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDefault = false,
    this.autofocus = false,
    this.focusNode,
    this.minSize = Retro95Metrics.buttonMinSize,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
    this.semanticLabel,
    this.focusable = true,
  });

  /// Called when the button is activated. Null disables the button.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// Whether this is the default button of its dialog.
  final bool isDefault;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// Minimum size of the button.
  final Size minSize;

  /// Padding around [child].
  final EdgeInsetsGeometry padding;

  /// Accessible label, for buttons whose [child] is not text.
  final String? semanticLabel;

  /// Whether the button takes part in keyboard focus traversal. Caption and
  /// scroll-arrow buttons set this to false, as on a classic desktop.
  final bool focusable;

  @override
  State<Retro95Button> createState() => _Retro95ButtonState();
}

class _Retro95ButtonState extends State<Retro95Button> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  void _activate() => widget.onPressed?.call();

  @override
  void didUpdateWidget(Retro95Button oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool outlined = widget.isDefault || _focused;

    Widget face = Retro95Bevel(
      style: _pressed ? Retro95BevelStyle.pressed : Retro95BevelStyle.raised,
      child: Retro95FocusRing(
        visible: _focused,
        inset: const EdgeInsets.all(2),
        child: Padding(
          // Keep the overall size stable whether or not the dark outline is
          // drawn, and nudge the label 1px down-right while pressed.
          padding: widget.padding
              .add(outlined ? EdgeInsets.zero : const EdgeInsets.all(1))
              .add(
                _pressed
                    ? const EdgeInsets.only(left: 1, top: 1)
                    : const EdgeInsets.only(right: 1, bottom: 1),
              ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Retro95Label(enabled: _enabled, child: widget.child),
          ),
        ),
      ),
    );

    if (outlined) {
      face = DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: theme.darkShadow)),
        child: Padding(padding: const EdgeInsets.all(1), child: face),
      );
    }

    final Widget detector = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      mouseCursor: SystemMouseCursors.basic,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
      },
      child: GestureDetector(
        excludeFromSemantics: !_enabled,
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? _activate : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widget.minSize.width,
            minHeight: widget.minSize.height,
          ),
          child: face,
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: widget.focusable ? detector : ExcludeFocus(child: detector),
    );
  }
}
