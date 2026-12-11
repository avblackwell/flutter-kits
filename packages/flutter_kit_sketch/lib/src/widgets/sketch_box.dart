import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// A box with a hand-drawn outline, using the ambient [SketchTheme].
///
/// The building block for most of the kit. For full control, use a
/// [DecoratedBox] with a [SketchDecoration] directly.
class SketchBox extends StatelessWidget {
  /// Creates a sketch box.
  const SketchBox({
    super.key,
    this.child,
    this.shape = SketchShape.roundedRectangle,
    this.fill = SketchFill.none,
    this.color,
    this.fillColor,
    this.backgroundColor,
    this.strokeWidth,
    this.shadow = false,
    this.padding = const EdgeInsets.all(12),
    this.width,
    this.height,
    this.seed = 0,
  });

  /// Content inside the outline.
  final Widget? child;

  /// Outline shape.
  final SketchShape shape;

  /// Fill style.
  final SketchFill fill;

  /// Outline colour. Defaults to the theme's ink.
  final Color? color;

  /// Colour for [fill]. Defaults to [color].
  final Color? fillColor;

  /// Flat background drawn under the fill and outline.
  final Color? backgroundColor;

  /// Outline width. Defaults to the theme's stroke width.
  final double? strokeWidth;

  /// Whether to draw a hatched drop shadow.
  final bool shadow;

  /// Space between the outline and [child].
  final EdgeInsetsGeometry padding;

  /// Fixed width.
  final double? width;

  /// Fixed height.
  final double? height;

  /// Wobble seed.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    Widget result = DecoratedBox(
      decoration: SketchDecoration.fromTheme(
        theme,
        shape: shape,
        color: color,
        strokeWidth: strokeWidth,
        fill: fill,
        fillColor: fillColor,
        shadowOffset: shadow ? const Offset(4, 4) : Offset.zero,
        seed: seed,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (backgroundColor != null) {
      result = DecoratedBox(
        decoration: SketchDecoration.fromTheme(
          theme,
          shape: SketchShape.none,
          fill: SketchFill.solid,
          fillColor: backgroundColor,
          seed: seed + 1,
        ).copyWith(roughness: theme.roughness * 0.3),
        child: result,
      );
    }
    if (width != null || height != null) {
      result = SizedBox(width: width, height: height, child: result);
    }
    return result;
  }
}

/// A raised paper card with a hatched shadow.
class SketchCard extends StatelessWidget {
  /// Creates a card.
  const SketchCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.seed = 3,
  });

  /// Card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Makes the whole card tappable.
  final VoidCallback? onTap;

  /// Wobble seed.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    Widget card(Set<WidgetState> states) => SketchFocusRing(
      visible: states.contains(WidgetState.focused),
      child: SketchBox(
        backgroundColor: theme.surfaceColor,
        shadow: !states.contains(WidgetState.pressed),
        strokeWidth: states.contains(WidgetState.hovered)
            ? theme.strokeWidth + 0.6
            : null,
        padding: padding,
        seed: seed,
        child: child,
      ),
    );
    if (onTap == null) {
      return card(const <WidgetState>{});
    }
    return Semantics(
      button: true,
      child: SketchInteractive(
        onTap: onTap,
        builder: (BuildContext context, Set<WidgetState> states) =>
            card(states),
      ),
    );
  }
}

/// A wobbly horizontal or vertical rule.
class SketchDivider extends StatelessWidget {
  /// Creates a divider.
  const SketchDivider({
    super.key,
    this.axis = Axis.horizontal,
    this.thickness = 16,
    this.indent = 0,
    this.color,
    this.seed = 5,
  });

  /// Direction of the line.
  final Axis axis;

  /// Space the divider takes across its axis.
  final double thickness;

  /// Empty space at each end.
  final double indent;

  /// Line colour. Defaults to the theme's muted ink.
  final Color? color;

  /// Wobble seed.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: axis == Axis.vertical ? thickness : double.infinity,
        height: axis == Axis.horizontal ? thickness : double.infinity,
        child: CustomPaint(
          painter: _DividerPainter(
            theme: theme,
            seed: seed,
            axis: axis,
            indent: indent,
            color: color ?? theme.mutedInkColor,
          ),
        ),
      ),
    );
  }
}

class _DividerPainter extends SketchPainter {
  _DividerPainter({
    required super.theme,
    required super.seed,
    required this.axis,
    required this.indent,
    required this.color,
  });

  final Axis axis;
  final double indent;
  final Color color;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Path path = Path();
    if (axis == Axis.horizontal) {
      final double y = size.height / 2;
      sketcher.line(path, Offset(indent, y), Offset(size.width - indent, y));
    } else {
      final double x = size.width / 2;
      sketcher.line(path, Offset(x, indent), Offset(x, size.height - indent));
    }
    canvas.drawPath(path, inkPaint(color));
  }

  @override
  bool shouldRepaint(_DividerPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.color != color ||
      oldDelegate.axis != axis ||
      oldDelegate.indent != indent;
}
