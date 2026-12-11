import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// Shared indeterminate animation, paused when the platform asks for reduced
/// motion.
mixin _IndeterminateMixin<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool get indeterminate;

  void syncAnimation() {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (indeterminate && !reduce) {
      if (!controller.isAnimating) controller.repeat();
    } else {
      controller
        ..stop()
        ..value = 0.3;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    syncAnimation();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncAnimation();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// A debossed channel that fills with a puffy pastel bar.
///
/// Leave [value] null for an indeterminate bar that glides back and forth.
class ClayProgressBar extends StatefulWidget {
  /// Creates a linear progress bar.
  const ClayProgressBar({
    super.key,
    this.value,
    this.height = 16,
    this.color,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null when unknown.
  final double? value;

  /// Channel height.
  final double height;

  /// Fill color. Defaults to the theme's secondary color.
  final Color? color;

  /// The label read by screen readers.
  final String? semanticLabel;

  @override
  State<ClayProgressBar> createState() => _ClayProgressBarState();
}

class _ClayProgressBarState extends State<ClayProgressBar>
    with SingleTickerProviderStateMixin, _IndeterminateMixin {
  @override
  bool get indeterminate => widget.value == null;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final double h = widget.height;
    final double? value = widget.value;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: ClaySurface(
        height: h,
        depth: -0.8,
        borderRadius: BorderRadius.circular(h / 2),
        padding: const EdgeInsets.all(3),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            final Widget bar = ClaySurface(
              depth: 0.35,
              gloss: false,
              color: widget.color ?? theme.secondary,
              borderRadius: BorderRadius.circular(h / 2),
            );
            if (value != null) {
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value),
                  duration: ClayTheme.durationOf(context) * 2,
                  curve: theme.curve,
                  builder: (BuildContext context, double v, Widget? child) =>
                      SizedBox(width: math.max(h - 6, w * v), child: child),
                  child: bar,
                ),
              );
            }
            final double seg = w * 0.35;
            return AnimatedBuilder(
              animation: controller,
              builder: (BuildContext context, Widget? child) {
                final double p = Curves.easeInOut.transform(
                  1 - (controller.value * 2 - 1).abs(),
                );
                return Stack(
                  children: <Widget>[
                    PositionedDirectional(
                      start: (w - seg) * p,
                      top: 0,
                      bottom: 0,
                      width: seg,
                      child: child!,
                    ),
                  ],
                );
              },
              child: bar,
            );
          },
        ),
      ),
    );
  }
}

/// A round debossed track with a puffy arc showing progress.
///
/// Leave [value] null for an indeterminate spinner. An optional [child],
/// such as a percentage, sits in the middle.
class ClayProgressRing extends StatefulWidget {
  /// Creates a circular progress indicator.
  const ClayProgressRing({
    super.key,
    this.value,
    this.size = 72,
    this.thickness = 12,
    this.color,
    this.semanticLabel,
    this.child,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null when unknown.
  final double? value;

  /// Outer diameter.
  final double size;

  /// Width of the ring.
  final double thickness;

  /// Arc color. Defaults to the theme's primary color.
  final Color? color;

  /// The label read by screen readers.
  final String? semanticLabel;

  /// Content in the middle of the ring.
  final Widget? child;

  @override
  State<ClayProgressRing> createState() => _ClayProgressRingState();
}

class _ClayProgressRingState extends State<ClayProgressRing>
    with SingleTickerProviderStateMixin, _IndeterminateMixin {
  @override
  bool get indeterminate => widget.value == null;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final double? value = widget.value;
    final Color color = widget.color ?? theme.primary;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const ClaySurface(shape: BoxShape.circle, depth: -0.8),
            Padding(
              padding: EdgeInsets.all(widget.thickness * 1.2),
              child: const ClaySurface(shape: BoxShape.circle, depth: 0.6),
            ),
            if (value != null)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: value),
                duration: ClayTheme.durationOf(context) * 2,
                curve: theme.curve,
                builder: (BuildContext context, double v, _) => CustomPaint(
                  painter: _ArcPainter(
                    start: 0,
                    sweep: v,
                    color: color,
                    shade: theme.shade,
                    highlight: theme.highlight,
                    thickness: widget.thickness,
                  ),
                ),
              )
            else
              AnimatedBuilder(
                animation: controller,
                builder: (BuildContext context, _) => CustomPaint(
                  painter: _ArcPainter(
                    start: controller.value,
                    sweep: 0.28,
                    color: color,
                    shade: theme.shade,
                    highlight: theme.highlight,
                    thickness: widget.thickness,
                  ),
                ),
              ),
            if (widget.child != null)
              Center(
                child: DefaultTextStyle.merge(
                  style: theme.labelStyle.copyWith(fontSize: widget.size / 5),
                  child: widget.child!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.start,
    required this.sweep,
    required this.color,
    required this.shade,
    required this.highlight,
    required this.thickness,
  });

  final double start;
  final double sweep;
  final Color color;
  final Color shade;
  final Color highlight;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    if (sweep <= 0) return;
    final double inset = thickness * 0.6;
    final Rect rect = (Offset.zero & size).deflate(inset);
    final double a0 = -math.pi / 2 + start * 2 * math.pi;
    final double a = math.max(0.001, sweep) * 2 * math.pi;
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;
    canvas
      ..drawArc(
        rect.shift(const Offset(1.2, 1.6)),
        a0,
        a,
        false,
        stroke(shade, thickness * 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawArc(rect, a0, a, false, stroke(color, thickness * 0.75))
      ..drawArc(
        rect.shift(const Offset(-0.8, -0.8)),
        a0,
        a,
        false,
        stroke(highlight.withValues(alpha: 0.55), thickness * 0.22),
      );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.color != color ||
      old.thickness != thickness ||
      old.shade != shade ||
      old.highlight != highlight;
}
