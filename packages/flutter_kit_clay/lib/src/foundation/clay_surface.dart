import 'package:flutter/widgets.dart';

import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';
import 'clay_decoration.dart';

/// A block of clay that takes its light, shade and depth from [ClayTheme].
///
/// Changing [depth], [color] or [outline] animates smoothly, so a surface can
/// be pressed in, popped out, or tinted without extra code.
class ClaySurface extends StatelessWidget {
  /// Creates a clay surface.
  const ClaySurface({
    super.key,
    this.depth = 1,
    this.color,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.padding,
    this.width,
    this.height,
    this.outline,
    this.gloss = true,
    this.alignment,
    this.duration,
    this.child,
  });

  /// Overrides the theme's animation duration, for example
  /// [Duration.zero] for parts that follow a drag.
  final Duration? duration;

  /// From -1 (debossed) through 0 (flat) to 1 (puffy).
  final double depth;

  /// The clay color. Defaults to the theme's surface.
  final Color? color;

  /// Corner radius. Defaults to the theme's medium radius.
  final BorderRadiusGeometry? borderRadius;

  /// Rounded rectangle or circle.
  final BoxShape shape;

  /// Space between the clay edge and [child].
  final EdgeInsetsGeometry? padding;

  /// Fixed width, if any.
  final double? width;

  /// Fixed height, if any.
  final double? height;

  /// Optional ring color, such as a focus indicator.
  final Color? outline;

  /// Whether raised clay shows a soft sheen.
  final bool gloss;

  /// How to align [child] inside the surface.
  final AlignmentGeometry? alignment;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return AnimatedContainer(
      duration: duration ?? ClayTheme.durationOf(context),
      curve: theme.curve,
      width: width,
      height: height,
      padding: padding,
      alignment: alignment,
      decoration: ClayDecoration(
        color: color ?? theme.surface,
        highlight: theme.highlight,
        shade: theme.shade,
        depth: depth,
        distance: theme.depth,
        softness: theme.softness,
        borderRadius: borderRadius ?? BorderRadius.circular(theme.radiusMedium),
        shape: shape,
        outline: outline,
        gloss: gloss,
      ),
      child: child,
    );
  }
}

/// A raised clay card for grouping content.
class ClayCard extends StatelessWidget {
  /// Creates a card around [child].
  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.depth = 1,
  });

  /// The card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Card color, defaulting to the theme surface.
  final Color? color;

  /// How puffy the card is.
  final double depth;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return ClaySurface(
      depth: depth,
      color: color,
      borderRadius: BorderRadius.circular(theme.radiusLarge),
      padding: padding,
      child: child,
    );
  }
}

/// A soft debossed groove used to separate content.
class ClayDivider extends StatelessWidget {
  /// Creates a horizontal divider.
  const ClayDivider({super.key, this.thickness = 6, this.margin});

  /// Height of the groove.
  final double thickness;

  /// Space around the groove. Defaults to 12 above and below.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(vertical: 12),
      child: ExcludeSemantics(
        child: ClaySurface(
          depth: -0.5,
          height: thickness,
          borderRadius: BorderRadius.circular(thickness / 2),
        ),
      ),
    );
  }
}
