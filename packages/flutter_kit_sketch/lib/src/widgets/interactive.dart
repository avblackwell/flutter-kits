/// @docImport 'sketch_button.dart';
/// @docImport 'sketch_dialog.dart';
library;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';

/// Builds a widget for the current interaction [states].
typedef SketchStatesBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Tracks hover, focus, press and disabled states for a tappable control and
/// handles keyboard activation (Enter and Space).
///
/// This is the shared plumbing behind [SketchButton], [SketchListTile] and
/// other tappable widgets. Wrap it in [Semantics] to describe what the
/// control is.
class SketchInteractive extends StatefulWidget {
  /// Creates an interactive region.
  const SketchInteractive({
    super.key,
    required this.onTap,
    required this.builder,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.mouseCursor,
  });

  /// Called on tap or keyboard activation. Null disables the control.
  final VoidCallback? onTap;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Builds the visuals from the current states.
  final SketchStatesBuilder builder;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Whether to add [WidgetState.selected] to the states.
  final bool selected;

  /// Cursor when enabled. Defaults to [SystemMouseCursors.click].
  final MouseCursor? mouseCursor;

  @override
  State<SketchInteractive> createState() => _SketchInteractiveState();
}

class _SketchInteractiveState extends State<SketchInteractive> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (ActivateIntent intent) {
        widget.onTap?.call();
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
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: _enabled
          ? (widget.mouseCursor ?? SystemMouseCursors.click)
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: !_enabled,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onTap,
        onLongPress: _enabled ? widget.onLongPress : null,
        child: widget.builder(context, _states),
      ),
    );
  }
}

/// Draws a scribbled keyboard-focus outline around [child] when [visible].
///
/// The ring is painted outside the child's bounds, so it never changes
/// layout.
class SketchFocusRing extends StatelessWidget {
  /// Creates a focus ring.
  const SketchFocusRing({
    super.key,
    required this.visible,
    required this.child,
    this.shape = SketchShape.roundedRectangle,
    this.outset = 4,
  });

  /// Whether to draw the ring.
  final bool visible;

  /// Shape of the ring.
  final SketchShape shape;

  /// Distance between the child and the ring.
  final double outset;

  /// The focused content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return child;
    }
    final SketchThemeData theme = SketchTheme.of(context);
    return CustomPaint(
      foregroundPainter: _FocusRingPainter(
        SketchDecoration.fromTheme(
          theme,
          shape: shape == SketchShape.underline
              ? SketchShape.roundedRectangle
              : shape,
          color: theme.focusColor,
          strokeWidth: theme.strokeWidth * 1.1,
          seed: 991,
        ).copyWith(doubleStroke: false),
        outset,
      ),
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter(this.decoration, this.outset);

  final SketchDecoration decoration;
  final double outset;

  @override
  void paint(Canvas canvas, Size size) {
    decoration.paintInto(canvas, (Offset.zero & size).inflate(outset));
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.decoration != decoration || oldDelegate.outset != outset;
}

/// A [CustomPainter] that runs [paintSketch] with a seeded [Sketcher].
///
/// Subclass it to draw your own marks in the kit's style.
abstract class SketchPainter extends CustomPainter {
  /// Creates a painter with the given theme and seed.
  SketchPainter({required this.theme, required this.seed, super.repaint});

  /// Theme supplying colours, stroke width and roughness.
  final SketchThemeData theme;

  /// Seed for the wobble.
  final int seed;

  /// A stroke paint in [color] using the theme's stroke width.
  Paint inkPaint(Color color, {double widthFactor = 1}) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = theme.strokeWidth * widthFactor;

  /// Draw using [sketcher].
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher);

  @override
  void paint(Canvas canvas, Size size) {
    paintSketch(canvas, size, Sketcher(seed: seed, roughness: theme.roughness));
  }
}
