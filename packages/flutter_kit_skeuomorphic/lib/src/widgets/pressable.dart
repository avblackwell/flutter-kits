import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/skeuo_theme.dart';

/// Builds a widget for the current interaction [states] of a [SkeuoPressable].
typedef SkeuoStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
);

/// The interaction core shared by every tappable control in the kit.
///
/// Handles focus, hover, pressed and disabled states, Enter and Space
/// activation, and the mouse cursor. It adds no semantics of its own: callers
/// wrap it in [Semantics] that describe the control (button, checkbox,
/// tab, ...).
class SkeuoPressable extends StatefulWidget {
  /// Creates a pressable region.
  const SkeuoPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.child,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.mouseCursor = SystemMouseCursors.click,
  });

  /// Called when the region is tapped or activated with the keyboard. When
  /// null the region is disabled.
  final VoidCallback? onPressed;

  /// Builds the visuals for the current states.
  final SkeuoStateWidgetBuilder builder;

  /// An optional subtree passed back to [builder] that does not depend on the
  /// states, for efficiency.
  final Widget? child;

  /// An optional focus node to use.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Called when keyboard focus is gained or lost.
  final ValueChanged<bool>? onFocusChange;

  /// Cursor shown over an enabled region.
  final MouseCursor mouseCursor;

  @override
  State<SkeuoPressable> createState() => _SkeuoPressableState();
}

class _SkeuoPressableState extends State<SkeuoPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      };

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: _activate,
    ),
  };

  bool get _enabled => widget.onPressed != null;

  Object? _activate(Intent intent) {
    widget.onPressed?.call();
    return null;
  }

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(SkeuoPressable oldWidget) {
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
      if (_hovered) WidgetState.hovered,
      if (_focused) WidgetState.focused,
      if (_pressed) WidgetState.pressed,
    };
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: _shortcuts,
      actions: _actions,
      mouseCursor: _enabled ? widget.mouseCursor : SystemMouseCursors.basic,
      onFocusChange: widget.onFocusChange,
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: widget.builder(context, states, widget.child),
      ),
    );
  }
}

/// Draws an animated keyboard-focus ring around [child].
///
/// The ring is painted outside the child's bounds and never affects layout.
class SkeuoFocusRing extends StatelessWidget {
  /// Creates a focus ring.
  const SkeuoFocusRing({
    super.key,
    required this.visible,
    required this.child,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.gap = 3,
  });

  /// Whether the ring is shown.
  final bool visible;

  /// The decorated widget.
  final Widget child;

  /// Corner radius of the ring; defaults to the theme radius plus [gap].
  final BorderRadius? borderRadius;

  /// Rectangle or circle.
  final BoxShape shape;

  /// Distance between the child and the ring.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        Positioned(
          left: -gap,
          top: -gap,
          right: -gap,
          bottom: -gap,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 120),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: shape,
                  borderRadius: shape == BoxShape.circle
                      ? null
                      : borderRadius ??
                            BorderRadius.circular(theme.radius + gap),
                  border: Border.all(color: theme.focus, width: 2),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: theme.focus.withValues(alpha: 0.45),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
