import 'package:flutter/widgets.dart';

/// Builds a widget for the current interaction states (hovered, focused,
/// pressed, disabled, selected).
typedef ClayStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// The shared interaction layer under clay buttons, chips, tiles and menu
/// items.
///
/// It handles pointer and keyboard activation (Enter and Space), focus,
/// hover, mouse cursor and button semantics, and hands the resulting
/// [WidgetState]s to [builder] so the visual can sink, lift or glow.
class ClayPressable extends StatefulWidget {
  /// Creates a pressable region.
  const ClayPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.semanticLabel,
    this.isButton = true,
    this.toggled,
    this.checked,
    this.inMutuallyExclusiveGroup = false,
    this.tooltip,
  });

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Builds the visual for the current states.
  final ClayStateWidgetBuilder builder;

  /// An optional focus node to use instead of an internal one.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Adds [WidgetState.selected] and selected semantics.
  final bool selected;

  /// Overrides the label announced by screen readers.
  final String? semanticLabel;

  /// Whether to announce this as a button.
  final bool isButton;

  /// For switches: the toggled state to announce.
  final bool? toggled;

  /// For checkboxes and radios: the checked state to announce.
  final bool? checked;

  /// For radios: whether this is one of a mutually exclusive set.
  final bool inMutuallyExclusiveGroup;

  /// A hint announced alongside the label.
  final String? tooltip;

  @override
  State<ClayPressable> createState() => _ClayPressableState();
}

class _ClayPressableState extends State<ClayPressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (ActivateIntent intent) {
        widget.onPressed?.call();
        return null;
      },
    ),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (ButtonActivateIntent intent) {
        widget.onPressed?.call();
        return null;
      },
    ),
  };

  Set<WidgetState> get _states => <WidgetState>{
    if (!_enabled) WidgetState.disabled,
    if (_hovered && _enabled) WidgetState.hovered,
    if (_focused && _enabled) WidgetState.focused,
    if (_pressed && _enabled) WidgetState.pressed,
    if (widget.selected) WidgetState.selected,
  };

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(ClayPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _pressed) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = _enabled;
    final Widget visual = widget.builder(context, _states);
    return Semantics(
      container: true,
      button: widget.isButton,
      enabled: enabled,
      selected: widget.selected ? true : null,
      toggled: widget.toggled,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup ? true : null,
      label: widget.semanticLabel,
      hint: widget.tooltip,
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        actions: _actions,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          onLongPress: widget.onLongPress,
          child: widget.semanticLabel == null
              ? visual
              : ExcludeSemantics(child: visual),
        ),
      ),
    );
  }
}
