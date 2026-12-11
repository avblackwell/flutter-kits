import 'package:flutter/widgets.dart';

/// Builds a widget for the current interaction [states].
typedef EinkStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// The interaction core shared by every tappable control in the kit.
///
/// Tracks [WidgetState.hovered], [WidgetState.focused],
/// [WidgetState.pressed] and [WidgetState.disabled], activates on tap, Enter
/// and Space, and hands the current states to [builder]. It adds no visuals
/// and no semantics of its own beyond the tap action, so each control can
/// describe itself precisely.
///
/// State changes are applied in a single frame. There is no ripple, fade or
/// other animation: e-ink panels cannot show them.
class EinkPressable extends StatefulWidget {
  /// Creates a pressable region.
  const EinkPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.mouseCursor = SystemMouseCursors.click,
    this.excludeChildSemantics = false,
  });

  /// Hides the semantics of what [builder] returns, for controls that
  /// describe themselves with an enclosing [Semantics] label. Focus and tap
  /// semantics are kept.
  final bool excludeChildSemantics;

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onPressed;

  /// Called on long press, if enabled.
  final VoidCallback? onLongPress;

  /// Builds the visual for the current states.
  final EinkStateWidgetBuilder builder;

  /// An optional focus node; one is created if omitted.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Adds [WidgetState.selected] to the states.
  final bool selected;

  /// Cursor shown over an enabled control.
  final MouseCursor mouseCursor;

  @override
  State<EinkPressable> createState() => _EinkPressableState();
}

class _EinkPressableState extends State<EinkPressable> {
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
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(EinkPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Set<WidgetState> states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _hovered) WidgetState.hovered,
      if (_enabled && _focused) WidgetState.focused,
      if (_enabled && _pressed) WidgetState.pressed,
      if (widget.selected) WidgetState.selected,
    };

    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: _enabled ? widget.mouseCursor : SystemMouseCursors.basic,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        onLongPress: _enabled ? widget.onLongPress : null,
        child: ExcludeSemantics(
          excluding: widget.excludeChildSemantics,
          child: widget.builder(context, states),
        ),
      ),
    );
  }
}
