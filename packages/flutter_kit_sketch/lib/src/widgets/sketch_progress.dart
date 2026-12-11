import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// A hand-drawn progress bar that fills with hatching.
///
/// Pass a null [value] for an indeterminate bar, which shows a hatched block
/// sliding back and forth.
class SketchProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const SketchProgressBar({
    super.key,
    this.value,
    this.height = 22,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// Bar height.
  final double height;

  /// Describes the task for screen readers.
  final String? semanticLabel;

  @override
  State<SketchProgressBar> createState() => _SketchProgressBarState();
}

class _SketchProgressBarState extends State<SketchProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SketchProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.value == null) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final double? value = widget.value;
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ProgressPainter(
            theme: theme,
            seed: Sketcher.seedFor('progress', widget.key),
            value: value,
            animation: _controller,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _ProgressPainter extends SketchPainter {
  _ProgressPainter({
    required super.theme,
    required super.seed,
    required this.value,
    required this.animation,
    required this.rtl,
  }) : super(repaint: animation);

  final double? value;
  final Animation<double> animation;
  final bool rtl;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect rect = Offset.zero & size;
    final Rect inner = rect.deflate(3);
    Rect fillRect;
    if (value != null) {
      final double w = inner.width * value!;
      fillRect = rtl
          ? Rect.fromLTRB(inner.right - w, inner.top, inner.right, inner.bottom)
          : Rect.fromLTRB(inner.left, inner.top, inner.left + w, inner.bottom);
    } else {
      final double w = inner.width * 0.3;
      final double t = Curves.easeInOut.transform(animation.value);
      final double x = inner.left + (inner.width - w) * t;
      fillRect = Rect.fromLTWH(x, inner.top, w, inner.height);
    }
    if (fillRect.width > 0) {
      canvas
        ..save()
        ..clipRect(fillRect)
        ..drawPath(
          Sketcher(
            seed: seed + 4,
            roughness: theme.roughness,
          ).hatch(inner, gap: theme.hatchGap * 0.8, angle: theme.hatchAngle),
          inkPaint(theme.accentColor, widthFactor: 1.1),
        )
        ..restore();
      if (value != null && value! < 1) {
        final Path edge = Path();
        final double x = rtl ? fillRect.left : fillRect.right;
        sketcher.line(edge, Offset(x, inner.top), Offset(x, inner.bottom));
        canvas.drawPath(edge, inkPaint(theme.accentColor));
      }
    }
    SketchDecoration.fromTheme(
      theme,
      shape: SketchShape.rectangle,
      seed: seed,
    ).paintInto(canvas, rect);
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.theme != theme ||
      oldDelegate.rtl != rtl;
}

/// A hand-drawn loading spinner: a pencil arc chasing itself round a circle.
class SketchSpinner extends StatefulWidget {
  /// Creates a spinner.
  const SketchSpinner({super.key, this.size = 32, this.semanticLabel});

  /// Diameter.
  final double size;

  /// Describes what is loading for screen readers.
  final String? semanticLabel;

  @override
  State<SketchSpinner> createState() => _SketchSpinnerState();
}

class _SketchSpinnerState extends State<SketchSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _SpinnerPainter(
            theme: theme,
            seed: 17,
            animation: _controller,
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends SketchPainter {
  _SpinnerPainter({
    required super.theme,
    required super.seed,
    required this.animation,
  }) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect rect = (Offset.zero & size).deflate(theme.strokeWidth * 2);
    final double start = animation.value * 2 * math.pi;
    final double sweep =
        math.pi * (0.9 + 0.4 * math.sin(animation.value * 2 * math.pi));
    final Path arc = Path()..addArc(rect, start, sweep);
    canvas
      ..drawPath(
        Sketcher(
          seed: seed,
          roughness: theme.roughness * 0.7,
        ).roughen(arc, step: 6),
        inkPaint(theme.inkColor, widthFactor: 1.5),
      )
      ..drawPath(
        Sketcher(
          seed: seed + 1,
          roughness: theme.roughness * 0.5,
        ).roughen(Path()..addOval(rect), step: 8),
        inkPaint(theme.mutedInkColor.withValues(alpha: 0.3)),
      );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.theme != theme;
}
