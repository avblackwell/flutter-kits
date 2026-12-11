import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Signature for building a control from its current interaction states.
typedef GlossyStateWidgetBuilder =
    Widget Function(BuildContext context, Set<WidgetState> states);

/// Tracks hover, focus and press for a tappable control, activates it from the
/// keyboard (Enter and Space) and rebuilds with the current [WidgetState]s.
///
/// Every interactive widget in the kit is composed from this, so they share
/// the same keyboard, mouse and focus behavior. It contributes the tap and
/// focus semantics actions and hides the semantics of whatever [builder]
/// returns, so wrap it in a `Semantics(container: true, ...)` that gives the
/// control its role and label.
class GlossyPressable extends StatefulWidget {
  /// Creates a pressable region.
  const GlossyPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.mouseCursor,
  });

  /// Called when the control is activated; null disables the control.
  final VoidCallback? onPressed;

  /// Builds the control for the current states.
  final GlossyStateWidgetBuilder builder;

  /// Optional externally owned focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Adds [WidgetState.selected] to the reported states.
  final bool selected;

  /// Cursor shown while hovering an enabled control.
  final MouseCursor? mouseCursor;

  @override
  State<GlossyPressable> createState() => _GlossyPressableState();
}

class _GlossyPressableState extends State<GlossyPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) => _activate(),
    ),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) => _activate(),
    ),
  };

  void _activate() {
    widget.onPressed?.call();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(GlossyPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_hovered) WidgetState.hovered,
      if (_focused) WidgetState.focused,
      if (_pressed) WidgetState.pressed,
      if (widget.selected) WidgetState.selected,
    };
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      mouseCursor: _enabled
          ? (widget.mouseCursor ?? SystemMouseCursors.click)
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? _activate : null,
        // The caller's Semantics names the control; the visuals add nothing.
        child: ExcludeSemantics(child: widget.builder(context, states)),
      ),
    );
  }
}

/// Paints a soft focus glow around [child] when [visible] is true.
class GlossyFocusGlow extends StatelessWidget {
  /// Creates a focus glow.
  const GlossyFocusGlow({
    super.key,
    required this.visible,
    required this.color,
    required this.borderRadius,
    required this.child,
  });

  /// Whether the glow is shown.
  final bool visible;

  /// Glow color.
  final Color color;

  /// Shape of the glow.
  final BorderRadius borderRadius;

  /// The control being outlined.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: visible
            ? <BoxShadow>[
                BoxShadow(color: color, blurRadius: 6, spreadRadius: 2),
              ]
            : const <BoxShadow>[],
      ),
      child: child,
    );
  }
}
