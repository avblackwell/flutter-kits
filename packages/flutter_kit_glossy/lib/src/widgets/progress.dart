import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'toggles.dart';

/// A candy-striped gel progress bar.
///
/// With a [value] it fills to that fraction; with a null value it shows an
/// endlessly scrolling striped bar. Animation stops when the platform asks
/// for reduced motion.
class GlossyProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const GlossyProgressBar({
    super.key,
    this.value,
    this.height = 16,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Fraction complete from 0 to 1, or null for indeterminate.
  final double? value;

  /// Height of the bar.
  final double height;

  /// Accessible name, such as "Downloading".
  final String? semanticLabel;

  @override
  State<GlossyProgressBar> createState() => _GlossyProgressBarState();
}

class _GlossyProgressBarState extends State<GlossyProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _syncAnimation() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = BorderRadius.circular(widget.height / 2);
    final value = widget.value;
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        child: GlossyWell(
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(1.5),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fill = value == null
                    ? constraints.maxWidth
                    : math.max(widget.height, constraints.maxWidth * value);
                return Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: theme.animationDuration,
                    width: value == 0 ? 0 : fill,
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => GelSurface(
                          color: theme.accent,
                          borderRadius: radius,
                          glossStrength: theme.glossStrength,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _StripePainter(
                              phase: _controller.value,
                              radius: radius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter({required this.phase, required this.radius});

  final double phase;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(radius.toRRect(rect));
    final band = size.height * 1.2;
    final paint = Paint()..color = const Color(0x2EFFFFFF);
    final shift = phase * band * 2;
    for (double x = -band * 2 + shift; x < size.width + band; x += band * 2) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + band, size.height)
          ..lineTo(x + band * 2, 0)
          ..lineTo(x + band, 0)
          ..close(),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.radius != radius;
}

/// A ring of gel pills that light up in turn, for indeterminate waits.
class GlossySpinner extends StatefulWidget {
  /// Creates a spinner.
  const GlossySpinner({super.key, this.size = 28, this.semanticLabel});

  /// Diameter of the spinner.
  final double size;

  /// Accessible name, such as "Loading".
  final String? semanticLabel;

  @override
  State<GlossySpinner> createState() => _GlossySpinnerState();
}

class _GlossySpinnerState extends State<GlossySpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return Semantics(
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _SpinnerPainter(
                phase: _controller.value,
                color: theme.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.phase, required this.color});

  final double phase;
  final Color color;

  static const int _count = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final head = (phase * _count).floor();
    for (var i = 0; i < _count; i++) {
      final age = (head - i) % _count;
      final alpha = 1 - age / _count;
      final angle = i * 2 * math.pi / _count - math.pi / 2;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      final pill = RRect.fromRectAndRadius(
        Rect.fromLTWH(r * 0.45, -r * 0.09, r * 0.5, r * 0.18),
        Radius.circular(r * 0.09),
      );
      canvas.drawRRect(
        pill,
        Paint()..color = color.withValues(alpha: 0.15 + 0.85 * alpha),
      );
      canvas.drawRRect(
        pill.deflate(r * 0.03),
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.3 * alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.color != color;
}
