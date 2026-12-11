import 'package:flutter/widgets.dart';

import '../theme/brutalist_theme.dart';

/// The elevation of a brutalist surface: how far its hard shadow sticks out
/// and which way the surface itself is nudged.
enum BrutalDepth {
  /// No shadow. The surface sits flat on the page.
  flat,

  /// The resting state of raised controls.
  raised,

  /// Lifted toward the viewer, used for hover.
  lifted,

  /// Pushed into the page, used while pressed. The surface moves onto its
  /// own shadow.
  pressed,
}

/// The basic building block of the kit: a flat color block with a thick
/// ink outline and a solid offset shadow.
///
/// Changes to [color] and [depth] animate using the theme's motion duration.
class BrutalBox extends StatelessWidget {
  /// Creates a box.
  const BrutalBox({
    super.key,
    this.color,
    this.depth = BrutalDepth.raised,
    this.padding,
    this.constraints,
    this.alignment,
    this.borderRadius,
    this.outlined = true,
    this.clip = Clip.none,
    this.shadowScale = 1,
    this.child,
  });

  /// Fill color. Defaults to the theme's surface color.
  final Color? color;

  /// The elevation, which controls the shadow and offset.
  final BrutalDepth depth;

  /// Space inside the outline.
  final EdgeInsetsGeometry? padding;

  /// Size constraints for the box.
  final BoxConstraints? constraints;

  /// How to align [child] inside the box.
  final AlignmentGeometry? alignment;

  /// Overrides the theme's corner radius.
  final BorderRadius? borderRadius;

  /// Whether to draw the ink outline.
  final bool outlined;

  /// How to clip [child] to the box's shape.
  final Clip clip;

  /// Scales the shadow and hover lift, so small controls such as checkboxes
  /// get a proportionally smaller shadow.
  final double shadowScale;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final Offset rest = theme.shadowOffset * shadowScale;
    final double lifted = theme.hoverLift * shadowScale;
    final Offset lift = Offset(lifted, lifted);
    final (Offset shadow, Offset shift) = switch (depth) {
      BrutalDepth.flat => (Offset.zero, Offset.zero),
      BrutalDepth.raised => (rest, Offset.zero),
      BrutalDepth.lifted => (rest + lift, -lift),
      BrutalDepth.pressed => (Offset.zero, rest),
    };
    // Only the depth is animated. Colors follow the theme directly, so a
    // theme change (which may itself be animated) is never lagged.
    final Duration motion = BrutalistTheme.motionOf(context);
    final BoxDecoration decoration = BoxDecoration(
      color: color ?? theme.colors.surface,
      border: outlined ? Border.fromBorderSide(theme.border) : null,
      borderRadius: borderRadius ?? theme.borderRadius,
    );
    final Widget box = Container(
      padding: padding,
      constraints: constraints,
      alignment: alignment,
      clipBehavior: clip,
      decoration: decoration,
      child: child,
    );
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(end: shadow),
      duration: motion,
      curve: Curves.easeOut,
      builder: (BuildContext context, Offset shadowNow, Widget? child) =>
          TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(end: shift),
            duration: motion,
            curve: Curves.easeOut,
            builder: (BuildContext context, Offset shiftNow, Widget? child) =>
                Transform.translate(
                  offset: shiftNow,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: decoration.borderRadius,
                      boxShadow: theme.shadow(shadowNow),
                    ),
                    child: child,
                  ),
                ),
            child: child,
          ),
      child: box,
    );
  }
}

/// Paints a thick keyboard-focus ring just outside [child] when [visible].
class BrutalFocusRing extends StatelessWidget {
  /// Wraps [child] with a focus ring.
  const BrutalFocusRing({
    super.key,
    required this.visible,
    this.gap = 4,
    required this.child,
  });

  /// Whether the ring is drawn.
  final bool visible;

  /// The space between [child]'s edge and the ring.
  final double gap;

  /// The focused content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return child;
    }
    final theme = BrutalistTheme.of(context);
    return CustomPaint(
      foregroundPainter: _RingPainter(
        color: theme.colors.focus,
        outline: theme.colors.ink,
        width: theme.borderWidth,
        gap: gap,
        radius: theme.radius,
      ),
      child: child,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.color,
    required this.outline,
    required this.width,
    required this.gap,
    required this.radius,
  });

  final Color color;
  final Color outline;
  final double width;
  final double gap;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).inflate(gap + width / 2);
    final r = Radius.circular(radius == 0 ? 0 : radius + gap);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width + 2
      ..color = outline;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, r), paint);
    paint
      ..strokeWidth = width
      ..color = color;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, r), paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color ||
      old.outline != outline ||
      old.width != width ||
      old.gap != gap ||
      old.radius != radius;
}
