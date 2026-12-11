import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Builds a widget for the current interaction [states].
typedef CyberStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Shared hover, focus, press and keyboard handling for the kit's controls.
///
/// Tracks [WidgetState.hovered], [WidgetState.focused],
/// [WidgetState.pressed], [WidgetState.selected] and [WidgetState.disabled]
/// and rebuilds [builder] when they change. Activating with Enter or Space
/// (through the app's default shortcuts) calls [onTap].
///
/// Pass [semantics] to describe the control to assistive technology. The
/// properties are applied below the focus handling so the focusable and
/// focused flags merge into the same semantics node, and the visual subtree
/// is excluded so labels are not announced twice.
class CyberInteractive extends StatefulWidget {
  /// Creates an interactive region. It is disabled when [onTap] is null.
  const CyberInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.onFocusChange,
    this.semantics,
  });

  /// Builds the visual for the current states.
  final CyberStateWidgetBuilder builder;

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onTap;

  /// Whether to include [WidgetState.selected].
  final bool selected;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Cursor while hovering. Defaults to a click cursor when enabled.
  final MouseCursor? mouseCursor;

  /// Called when focus is gained or lost.
  final ValueChanged<bool>? onFocusChange;

  /// Semantics for the control. Null leaves the subtree's own semantics.
  final SemanticsProperties? semantics;

  @override
  State<CyberInteractive> createState() => _CyberInteractiveState();
}

class _CyberInteractiveState extends State<CyberInteractive> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onTap?.call();
        return null;
      },
    ),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) {
        widget.onTap?.call();
        return null;
      },
    ),
  };

  bool get _enabled => widget.onTap != null;

  Set<WidgetState> get _states => <WidgetState>{
    if (!_enabled) WidgetState.disabled,
    if (_enabled && _hovered) WidgetState.hovered,
    if (_enabled && _focused) WidgetState.focused,
    if (_enabled && _pressed) WidgetState.pressed,
    if (widget.selected) WidgetState.selected,
  };

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(CyberInteractive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
    }
  }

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
      onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      onFocusChange: widget.onFocusChange,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onTap,
        child: widget.semantics == null
            ? widget.builder(context, _states)
            : Semantics.fromProperties(
                properties: widget.semantics!,
                excludeSemantics: true,
                child: widget.builder(context, _states),
              ),
      ),
    );
  }
}
