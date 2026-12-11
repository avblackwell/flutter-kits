import 'package:flutter/widgets.dart';

/// Builds a widget for the current interaction [states].
typedef KitStatesBuilder =
    Widget Function(BuildContext context, Set<WidgetState> states);

/// Shared pointer, keyboard and focus handling for pressable widgets.
///
/// Tracks hover, press, keyboard focus, disabled and selected states and
/// hands them to [builder]. Activation works by tap and by the platform's
/// activate keys (Space and Enter, via [ActivateIntent]). A null [onPressed]
/// disables the widget.
class KitPressable extends StatefulWidget {
  /// Creates a pressable region.
  const KitPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.canRequestFocus = true,
  });

  /// Called on activation. Null disables the widget.
  final VoidCallback? onPressed;

  /// Builds the widget for the current states.
  final KitStatesBuilder builder;

  /// Whether to include [WidgetState.selected].
  final bool selected;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the widget can take keyboard focus.
  final bool canRequestFocus;

  @override
  State<KitPressable> createState() => _KitPressableState();
}

class _KitPressableState extends State<KitPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(KitPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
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
      enabled: _enabled && widget.canRequestFocus,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: widget.builder(context, states),
      ),
    );
  }
}
