import 'package:flutter/widgets.dart';

/// Builds a control's visuals from its current interaction states.
typedef StatesWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Shared interaction plumbing for the kit's tappable controls: hover, focus,
/// press tracking, keyboard activation (Enter / Space) and mouse cursor.
///
/// Semantics are the caller's responsibility because they differ per control.
/// Not exported; internal to the package.
class Pressable extends StatefulWidget {
  /// Creates a pressable region.
  const Pressable({
    super.key,
    required this.onActivate,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.extraShortcuts,
    this.extraActions,
  });

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onActivate;

  /// Builds the visuals.
  final StatesWidgetBuilder builder;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Adds [WidgetState.selected] to the state set.
  final bool selected;

  /// Additional key bindings, for example arrow keys on a selector.
  final Map<ShortcutActivator, Intent>? extraShortcuts;

  /// Actions for [extraShortcuts].
  final Map<Type, Action<Intent>>? extraActions;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onActivate != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final Set<WidgetState> states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_hovered && _enabled) WidgetState.hovered,
      if (_focused && _enabled) WidgetState.focused,
      if (_pressed && _enabled) WidgetState.pressed,
      if (widget.selected) WidgetState.selected,
    };
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      shortcuts: widget.extraShortcuts,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onActivate?.call();
            return null;
          },
        ),
        ...?widget.extraActions,
      },
      onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onActivate,
        child: widget.builder(context, states),
      ),
    );
  }
}
