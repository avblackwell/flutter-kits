import 'package:flutter/widgets.dart';

import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// Builds a widget from the current interaction [states] of a control.
typedef GlassStateWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Handles focus, hover, press and keyboard activation for a tappable
/// control, and hands the resulting [WidgetState]s to [builder].
///
/// Every tappable widget in the kit is built on this, and it is exported so
/// you can compose your own glass controls that behave the same way:
///
///  * Enter and Space activate the control through [ActivateIntent].
///  * Hover and focus highlights follow platform conventions through
///    [FocusableActionDetector].
///  * [WidgetState.disabled] is set when [onTap] is null.
///
/// This widget does not add semantics; callers describe their own role
/// (button, checkbox, tab…) with [Semantics].
class GlassInteractionBuilder extends StatefulWidget {
  /// Creates an interaction handler.
  const GlassInteractionBuilder({
    super.key,
    required this.onTap,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.selected = false,
  });

  /// Called when the control is tapped or activated from the keyboard.
  /// The control is disabled when this is null.
  final VoidCallback? onTap;

  /// Builds the control's visuals for the current states.
  final GlassStateWidgetBuilder builder;

  /// An optional focus node to use for this control.
  final FocusNode? focusNode;

  /// Whether this control should focus itself when first shown.
  final bool autofocus;

  /// The cursor shown on hover. Defaults to a click cursor when enabled.
  final MouseCursor? mouseCursor;

  /// Whether to add [WidgetState.selected] to the states.
  final bool selected;

  @override
  State<GlassInteractionBuilder> createState() =>
      _GlassInteractionBuilderState();
}

class _GlassInteractionBuilderState extends State<GlassInteractionBuilder> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: _activate,
    ),
  };

  bool get _enabled => widget.onTap != null;

  Object? _activate(Intent intent) {
    widget.onTap?.call();
    return null;
  }

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(GlassInteractionBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Set<WidgetState> states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_hovered && _enabled) WidgetState.hovered,
      if (_focused && _enabled) WidgetState.focused,
      if (_pressed) WidgetState.pressed,
      if (widget.selected) WidgetState.selected,
    };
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
        onTap: widget.onTap,
        child: widget.builder(context, states),
      ),
    );
  }
}

/// Draws a keyboard focus ring around [child] when [visible] is true.
///
/// The ring sits outside the child so it never shifts layout.
class GlassFocusRing extends StatelessWidget {
  /// Creates a focus ring.
  const GlassFocusRing({
    super.key,
    required this.visible,
    required this.borderRadius,
    required this.child,
  });

  /// Whether the ring is shown.
  final bool visible;

  /// The radius of the child the ring surrounds.
  final BorderRadius borderRadius;

  /// The focused widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return CustomPaint(
      foregroundPainter: visible
          ? _FocusRingPainter(theme.focusColor, borderRadius)
          : null,
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    const double gap = 3;
    final Rect rect = (Offset.zero & size).inflate(gap);
    final BorderRadius outer =
        radius + const BorderRadius.all(Radius.circular(gap));
    canvas.drawRSuperellipse(
      outer.toRSuperellipse(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Resolves the opacity a control should paint at for its [states]:
/// disabled controls fade to 45%.
double glassOpacityFor(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled) ? 0.45 : 1;

/// Resolves the fill color of a glass control for its interaction [states]:
/// hovered and focused controls catch a little more light, pressed controls
/// dim slightly.
Color glassStateTint(
  GlassThemeData theme,
  Color base,
  Set<WidgetState> states,
) {
  if (states.contains(WidgetState.pressed)) {
    return Color.alphaBlend(theme.shadowColor, base);
  }
  if (states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused)) {
    return Color.alphaBlend(
      theme.highlightColor.withValues(alpha: theme.highlightColor.a * 0.35),
      base,
    );
  }
  return base;
}
