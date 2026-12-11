import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';

/// Masks [child] with the theme's disabled dither pattern when [enabled] is
/// false, which "grays out" text and outlines without leaving one-bit color.
class MonoDisabledMask extends StatelessWidget {
  /// Creates a disabled mask.
  const MonoDisabledMask({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// When false, the mask is drawn.
  final bool enabled;

  /// The content to mask.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (enabled) {
      return child;
    }
    final MonoThemeData theme = MonoTheme.of(context);
    return CustomPaint(
      foregroundPainter: _MaskPainter(
        theme.disabledPattern,
        theme.paper,
        theme.pixel,
      ),
      child: child,
    );
  }
}

class _MaskPainter extends CustomPainter {
  const _MaskPainter(this.pattern, this.paper, this.pixel);

  final MonoPattern pattern;
  final Color paper;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    MonoPainting.fillPattern(
      canvas,
      Offset.zero & size,
      pattern,
      ink: paper,
      paper: const Color(0x00000000),
      pixel: pixel,
    );
  }

  @override
  bool shouldRepaint(_MaskPainter old) =>
      old.pattern != pattern || old.paper != paper || old.pixel != pixel;
}

/// Draws the kit's dotted focus ring around [child] when [focused] is true.
///
/// The ring sits in [padding] around the child, so layout does not shift
/// when focus moves.
class MonoFocusRing extends StatelessWidget {
  /// Creates a focus ring.
  const MonoFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.padding = const EdgeInsets.all(2),
  });

  /// Whether to draw the ring.
  final bool focused;

  /// The focused content.
  final Widget child;

  /// Space reserved around [child] for the ring.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return CustomPaint(
      foregroundPainter: focused ? _RingPainter(theme.ink, theme.pixel) : null,
      child: Padding(padding: padding, child: child),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.ink, this.pixel);

  final Color ink;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) =>
      MonoPainting.dottedFrame(canvas, Offset.zero & size, ink, pixel);

  @override
  bool shouldRepaint(_RingPainter old) => old.ink != ink || old.pixel != pixel;
}

/// A paper-filled box with a one-bit outline and optional drop shadow:
/// the basic surface for panels, menus and windows.
class MonoFrame extends StatelessWidget {
  /// Creates a frame.
  const MonoFrame({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shadow = false,
    this.borderWidth,
    this.fill,
  });

  /// Content inside the outline.
  final Widget child;

  /// Space between the outline and [child].
  final EdgeInsets padding;

  /// Whether to draw a drop shadow below and to the right.
  final bool shadow;

  /// Outline width in theme pixels. Defaults to the theme's border width.
  final double? borderWidth;

  /// Optional pattern to fill the background with instead of plain paper.
  final MonoPattern? fill;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double stroke = (borderWidth ?? theme.borderWidth) * theme.pixel;
    final double depth = shadow ? theme.shadow : 0;
    return Padding(
      padding: EdgeInsets.only(right: depth, bottom: depth),
      child: CustomPaint(
        painter: _FramePainter(theme, stroke, depth, fill),
        child: Padding(padding: padding + EdgeInsets.all(stroke), child: child),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.theme, this.stroke, this.depth, this.fill);

  final MonoThemeData theme;
  final double stroke;
  final double depth;
  final MonoPattern? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    if (fill == null) {
      MonoPainting.fill(canvas, rect, theme.paper);
    } else {
      MonoPainting.fillPattern(
        canvas,
        rect,
        fill!,
        ink: theme.ink,
        paper: theme.paper,
        pixel: theme.pixel,
      );
    }
    MonoPainting.frame(canvas, rect, theme.ink, stroke);
    MonoPainting.dropShadow(canvas, rect, theme.ink, depth);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.theme != theme ||
      old.stroke != stroke ||
      old.depth != depth ||
      old.fill != fill;
}

/// Fills its area with a [MonoPattern] in the theme's ink and paper.
class MonoPatternBox extends StatelessWidget {
  /// Creates a pattern-filled box.
  const MonoPatternBox({super.key, required this.pattern, this.child});

  /// The fill pattern.
  final MonoPattern pattern;

  /// Optional content painted over the pattern.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return CustomPaint(
      painter: MonoPatternPainter(
        pattern: pattern,
        ink: theme.ink,
        paper: theme.paper,
        pixel: theme.pixel,
      ),
      child: child ?? const SizedBox.expand(),
    );
  }
}

/// A [CustomPainter] that fills its whole canvas with a [MonoPattern].
class MonoPatternPainter extends CustomPainter {
  /// Creates a pattern painter.
  const MonoPatternPainter({
    required this.pattern,
    required this.ink,
    required this.paper,
    this.pixel = 1,
    this.origin = Offset.zero,
  });

  /// The pattern to tile.
  final MonoPattern pattern;

  /// Color of set pixels.
  final Color ink;

  /// Color of unset pixels.
  final Color paper;

  /// Logical pixels per pattern pixel.
  final double pixel;

  /// Shift applied to the tiling.
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    MonoPainting.fillPattern(
      canvas,
      Offset.zero & size,
      pattern,
      ink: ink,
      paper: paper,
      pixel: pixel,
      origin: origin,
    );
  }

  @override
  bool shouldRepaint(MonoPatternPainter old) =>
      old.pattern != pattern ||
      old.ink != ink ||
      old.paper != paper ||
      old.pixel != pixel ||
      old.origin != origin;
}

/// A horizontal or vertical rule: solid by default, or dotted.
class MonoDivider extends StatelessWidget {
  /// Creates a divider.
  const MonoDivider({
    super.key,
    this.dotted = false,
    this.axis = Axis.horizontal,
    this.margin = 4,
  });

  /// Draw every other pixel instead of a solid line.
  final bool dotted;

  /// Direction of the line.
  final Axis axis;

  /// Empty space on both sides of the line.
  final double margin;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double t = theme.stroke;
    final Widget line = CustomPaint(
      painter: MonoPatternPainter(
        pattern: dotted ? MonoPattern.gray50 : MonoPattern.black,
        ink: theme.ink,
        paper: dotted ? theme.paper : theme.ink,
        pixel: theme.pixel,
      ),
      child: axis == Axis.horizontal
          ? SizedBox(height: t, width: double.infinity)
          : SizedBox(width: t, height: double.infinity),
    );
    return Semantics(
      excludeSemantics: true,
      child: Padding(
        padding: axis == Axis.horizontal
            ? EdgeInsets.symmetric(vertical: margin)
            : EdgeInsets.symmetric(horizontal: margin),
        child: line,
      ),
    );
  }
}

/// A labelled frame that groups related controls.
class MonoGroupBox extends StatelessWidget {
  /// Creates a group box.
  const MonoGroupBox({
    super.key,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  /// Text drawn into the top edge of the frame.
  final String label;

  /// Grouped content.
  final Widget child;

  /// Space between the frame and [child].
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double half = (theme.titleStyle.fontSize ?? 13) * 0.65;
    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: Stack(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: half),
            child: MonoFrame(
              padding: padding + EdgeInsets.only(top: half),
              child: child,
            ),
          ),
          Positioned(
            left: 10,
            top: 0,
            child: ExcludeSemantics(
              child: ColoredBox(
                color: theme.paper,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(label, style: theme.titleStyle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reports single taps immediately and also recognises double taps.
///
/// [GestureDetector] delays `onTap` while it waits to see whether a second
/// tap follows; desktop lists and icons should select on the first click
/// and open on the second, so this widget does both without the delay.
class MonoClickDetector extends StatefulWidget {
  /// Creates a click detector.
  const MonoClickDetector({
    super.key,
    required this.child,
    this.onTap,
    this.onDoubleTap,
  });

  /// The clickable content.
  final Widget child;

  /// Called on every tap, immediately.
  final VoidCallback? onTap;

  /// Called when a tap follows the previous one within [kDoubleTapTimeout].
  final VoidCallback? onDoubleTap;

  @override
  State<MonoClickDetector> createState() => _MonoClickDetectorState();
}

class _MonoClickDetectorState extends State<MonoClickDetector> {
  Duration? _lastTap;
  Duration _down = Duration.zero;

  void _handleTap() {
    widget.onTap?.call();
    final Duration? last = _lastTap;
    if (widget.onDoubleTap != null &&
        last != null &&
        _down - last <= kDoubleTapTimeout) {
      _lastTap = null;
      widget.onDoubleTap!();
    } else {
      _lastTap = _down;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.onTap != null || widget.onDoubleTap != null;
    return Listener(
      onPointerDown: (PointerDownEvent e) => _down = e.timeStamp,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? _handleTap : null,
        child: widget.child,
      ),
    );
  }
}
