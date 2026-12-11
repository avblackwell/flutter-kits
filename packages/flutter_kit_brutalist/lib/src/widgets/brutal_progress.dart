import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A horizontal progress bar.
///
/// With a [value] between 0 and 1 it fills that fraction of the track. With
/// a null value it shows marching diagonal stripes to mean "working on it".
/// The stripes hold still when the platform asks for reduced motion.
class BrutalProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const BrutalProgressBar({
    super.key,
    this.value,
    this.tone = BrutalTone.success,
    this.height = 26,
    this.showPercentage = false,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// The fill color role.
  final BrutalTone tone;

  /// The bar's height.
  final double height;

  /// Whether to print the percentage inside the bar.
  final bool showPercentage;

  /// What is progressing, for screen readers.
  final String? semanticLabel;

  @override
  State<BrutalProgressBar> createState() => _BrutalProgressBarState();
}

class _BrutalProgressBarState extends State<BrutalProgressBar>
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

  @override
  void didUpdateWidget(BrutalProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value == null && !reduce) {
      if (!_controller.isAnimating) {
        _controller.repeat();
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
    final theme = BrutalistTheme.of(context);
    final double? value = widget.value;
    final Color fill = theme.colors.tone(widget.tone);
    final String? percent = value == null ? null : '${(value * 100).round()}%';

    return Semantics(
      role: value == null
          ? SemanticsRole.loadingSpinner
          : SemanticsRole.progressBar,
      label: widget.semanticLabel,
      value: percent,
      minValue: value == null ? null : '0',
      maxValue: value == null ? null : '100',
      child: BrutalBox(
        color: theme.colors.surface,
        shadowScale: 0.6,
        clip: Clip.antiAlias,
        constraints: BoxConstraints.tightFor(height: widget.height),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (value == null)
              AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) => CustomPaint(
                  painter: _StripePainter(
                    phase: _controller.value,
                    color: fill,
                    ink: theme.colors.ink,
                  ),
                ),
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value),
                  duration: BrutalistTheme.motionOf(context) * 3,
                  builder: (BuildContext context, double t, Widget? child) =>
                      FractionallySizedBox(
                        widthFactor: t,
                        heightFactor: 1,
                        child: child,
                      ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      border: BorderDirectional(
                        end: value > 0 && value < 1
                            ? theme.border
                            : BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.showPercentage && percent != null)
              Center(
                child: ExcludeSemantics(
                  child: Text(
                    percent,
                    style: theme.textStyles.label.copyWith(
                      fontSize: widget.height * 0.5,
                      color: theme.colors.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter({
    required this.phase,
    required this.color,
    required this.ink,
  });

  final double phase;
  final Color color;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final double band = size.height;
    final stripe = Paint()..color = ink;
    final double shift = phase * band * 2;
    for (double x = -band * 2 + shift; x < size.width + band; x += band * 2) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + band * 0.7, size.height)
        ..lineTo(x + band * 1.7, 0)
        ..lineTo(x + band, 0)
        ..close();
      canvas.drawPath(path, stripe);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) =>
      old.phase != phase || old.color != color || old.ink != ink;
}

/// A spinning, chunky square loader for indeterminate waits where a bar
/// does not fit. It shows a still, quarter-filled block under reduced motion.
class BrutalSpinner extends StatefulWidget {
  /// Creates a spinner.
  const BrutalSpinner({
    super.key,
    this.size = 36,
    this.tone = BrutalTone.secondary,
    this.semanticLabel = 'Loading',
  });

  /// The edge length.
  final double size;

  /// The fill color role.
  final BrutalTone tone;

  /// What screen readers announce.
  final String semanticLabel;

  @override
  State<BrutalSpinner> createState() => _BrutalSpinnerState();
}

class _BrutalSpinnerState extends State<BrutalSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
    final theme = BrutalistTheme.of(context);
    return Semantics(
      role: SemanticsRole.loadingSpinner,
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            // Step through quarter turns with a snap, rather than spin
            // smoothly, which suits the blocky look.
            final double t = Curves.easeInOutCubic.transform(
              (_controller.value * 4) % 1,
            );
            final int quarter = (_controller.value * 4).floor();
            return Transform.rotate(
              angle: (quarter + t) * math.pi / 2,
              child: child,
            );
          },
          child: CustomPaint(
            painter: _SpinnerPainter(
              fill: theme.colors.tone(widget.tone),
              ink: theme.colors.ink,
              stroke: theme.borderWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({
    required this.fill,
    required this.ink,
    required this.stroke,
  });

  final Color fill;
  final Color ink;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(stroke / 2 + size.width * 0.12);
    canvas
      ..drawRect(r, Paint()..color = fill)
      ..drawRect(
        Rect.fromLTRB(r.left, r.top, r.center.dx, r.center.dy),
        Paint()..color = ink,
      )
      ..drawRect(
        r,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.fill != fill || old.ink != ink || old.stroke != stroke;
}
