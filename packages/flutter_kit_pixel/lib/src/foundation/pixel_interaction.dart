import 'package:flutter/widgets.dart';

import '../theme/pixel_theme.dart';

/// The interaction state of a pixel control, passed to
/// [PixelTappable.builder].
@immutable
class PixelControlState {
  /// Creates a control state.
  const PixelControlState({
    this.enabled = true,
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
  });

  /// Whether the control responds to input.
  final bool enabled;

  /// Whether a mouse pointer is over the control.
  final bool hovered;

  /// Whether the control is being pressed.
  final bool pressed;

  /// Whether the control shows a keyboard focus highlight.
  final bool focused;

  @override
  bool operator ==(Object other) =>
      other is PixelControlState &&
      other.enabled == enabled &&
      other.hovered == hovered &&
      other.pressed == pressed &&
      other.focused == focused;

  @override
  int get hashCode => Object.hash(enabled, hovered, pressed, focused);
}

/// Builds a control's look from its [PixelControlState].
typedef PixelControlBuilder = Widget Function(
  BuildContext context,
  PixelControlState state,
);

/// The shared input behavior behind the kit's tappable controls: focus,
/// hover, press tracking, keyboard activation (Enter and Space through
/// [ActivateIntent]) and a click mouse cursor.
///
/// It adds no semantics of its own; wrap it in [Semantics] to describe the
/// control.
class PixelTappable extends StatefulWidget {
  /// Creates a tappable region.
  const PixelTappable({
    super.key,
    required this.onTap,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.excludeChildSemantics = false,
  });

  /// Called on tap or keyboard activation. The control is disabled if null.
  final VoidCallback? onTap;

  /// Builds the visual for the current state.
  final PixelControlBuilder builder;

  /// An optional focus node to use.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Whether to drop the semantics of the built visual, for controls whose
  /// label is provided by an enclosing [Semantics]. Focus semantics are kept.
  final bool excludeChildSemantics;

  @override
  State<PixelTappable> createState() => _PixelTappableState();
}

class _PixelTappableState extends State<PixelTappable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (ActivateIntent intent) {
        widget.onTap?.call();
        return null;
      },
    ),
  };

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(PixelTappable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final PixelControlState state = PixelControlState(
      enabled: _enabled,
      hovered: _hovered && _enabled,
      pressed: _pressed && _enabled,
      focused: _focused && _enabled,
    );
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      descendantsAreFocusable: false,
      actions: _actions,
      mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onTap,
        child: widget.excludeChildSemantics
            ? ExcludeSemantics(child: widget.builder(context, state))
            : widget.builder(context, state),
      ),
    );
  }
}

/// Paints a pixel-stepped focus outline around [child] when [visible].
class PixelFocusOutline extends StatelessWidget {
  /// Creates a focus outline.
  const PixelFocusOutline({
    super.key,
    required this.visible,
    required this.child,
  });

  /// Whether the outline is shown.
  final bool visible;

  /// The widget to outline.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return CustomPaint(
      foregroundPainter: visible
          ? _FocusPainter(color: theme.focus, pixel: theme.pixelSize)
          : null,
      child: child,
    );
  }
}

class _FocusPainter extends CustomPainter {
  const _FocusPainter({required this.color, required this.pixel});

  final Color color;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final Rect r = (Offset.zero & size).inflate(pixel * 2);
    final double p = pixel;
    // Dashed pixel border: every other run of two art pixels.
    for (double x = r.left + p; x < r.right - p; x += p * 4) {
      final double w = (r.right - p - x).clamp(0, p * 2).toDouble();
      canvas
        ..drawRect(Rect.fromLTWH(x, r.top, w, p), paint)
        ..drawRect(Rect.fromLTWH(x, r.bottom - p, w, p), paint);
    }
    for (double y = r.top + p; y < r.bottom - p; y += p * 4) {
      final double h = (r.bottom - p - y).clamp(0, p * 2).toDouble();
      canvas
        ..drawRect(Rect.fromLTWH(r.left, y, p, h), paint)
        ..drawRect(Rect.fromLTWH(r.right - p, y, p, h), paint);
    }
  }

  @override
  bool shouldRepaint(_FocusPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pixel != pixel;
}

/// Blinks [child] on and off, like a "press start" prompt or a text cursor.
///
/// Respects the platform's reduce-motion setting
/// ([MediaQueryData.disableAnimations]) by showing [child] steadily.
class PixelBlink extends StatefulWidget {
  /// Creates a blinking widget.
  const PixelBlink({
    super.key,
    required this.child,
    this.enabled = true,
    this.period,
  });

  /// The widget to blink.
  final Widget child;

  /// Whether blinking is active. When false, [child] is shown steadily.
  final bool enabled;

  /// Half period of the blink. Defaults to [PixelThemeData.blinkDuration].
  final Duration? period;

  @override
  State<PixelBlink> createState() => _PixelBlinkState();
}

class _PixelBlinkState extends State<PixelBlink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PixelBlink oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Duration half = widget.period ?? PixelTheme.of(context).blinkDuration;
    if (!widget.enabled || reduceMotion) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    if (_controller.duration != half * 2 || !_controller.isAnimating) {
      _controller
        ..duration = half * 2
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Visibility.maintain(
          visible: _controller.value < 0.5,
          child: child!,
        );
      },
      child: widget.child,
    );
  }
}

/// A curve that moves in a few discrete jumps, for a choppy 8-bit feel.
class PixelSteppedCurve extends Curve {
  /// Creates a curve with [steps] equal jumps.
  const PixelSteppedCurve(this.steps) : assert(steps > 0);

  /// The number of jumps from 0 to 1.
  final int steps;

  @override
  double transformInternal(double t) => (t * steps).floor() / steps;
}
