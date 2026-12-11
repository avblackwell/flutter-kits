import 'package:flutter/widgets.dart';

import 'brutal_box.dart';

/// Signature for building a control from its current interaction states.
typedef BrutalStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Handles pointer, keyboard and focus interaction for a tappable control
/// and reports the result as a set of [WidgetState]s.
///
/// It adds no visuals and no semantics: wrap the result in [Semantics] and
/// draw it with [BrutalBox], using [depthFor] to map states to a depth.
/// Enter and Space activate the control through the app's default
/// [ActivateIntent] shortcuts.
class BrutalPressable extends StatefulWidget {
  /// Creates a pressable region.
  const BrutalPressable({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    required this.builder,
  });

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Adds [WidgetState.selected] to the reported states.
  final bool selected;

  /// An optional focus node to use instead of an internal one.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// The cursor over the control. Defaults to a click cursor when enabled.
  final MouseCursor? mouseCursor;

  /// Builds the control from its states.
  final BrutalStateWidgetBuilder builder;

  /// The usual depth for a raised control in [states].
  static BrutalDepth depthFor(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return BrutalDepth.flat;
    }
    if (states.contains(WidgetState.pressed)) {
      return BrutalDepth.pressed;
    }
    if (states.contains(WidgetState.hovered)) {
      return BrutalDepth.lifted;
    }
    return BrutalDepth.raised;
  }

  @override
  State<BrutalPressable> createState() => _BrutalPressableState();
}

class _BrutalPressableState extends State<BrutalPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
  };

  Object? _activate(ActivateIntent intent) {
    widget.onPressed?.call();
    return null;
  }

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(BrutalPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
    }
  }

  Set<WidgetState> get _states => <WidgetState>{
    if (!_enabled) WidgetState.disabled,
    if (_enabled && _hovered) WidgetState.hovered,
    if (_enabled && _focused) WidgetState.focused,
    if (_enabled && _pressed) WidgetState.pressed,
    if (widget.selected) WidgetState.selected,
  };

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor:
          widget.mouseCursor ??
          (_enabled ? SystemMouseCursors.click : SystemMouseCursors.basic),
      onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        onLongPress: _enabled ? widget.onLongPress : null,
        child: widget.builder(context, _states),
      ),
    );
  }
}
