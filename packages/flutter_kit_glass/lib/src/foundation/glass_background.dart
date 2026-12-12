import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A soft, colorful backdrop of drifting light blobs for glass to sit on.
///
/// Glass only looks like glass when there is something behind it to blur.
/// Use this behind a screen of glass widgets, or use your own photo or
/// gradient instead. Everything here is drawn in code; no image assets.
///
/// The drift animation stops when the platform asks to reduce motion.
class GlassBackground extends StatefulWidget {
  /// Creates a glass backdrop.
  const GlassBackground({
    super.key,
    this.colors = lightColors,
    this.baseColor = const Color(0xFFE9EEFF),
    this.animate = true,
    this.child,
  });

  /// A pastel palette suited to light glass.
  static const List<Color> lightColors = <Color>[
    Color(0xFF8EC5FF),
    Color(0xFFFFA8D9),
    Color(0xFFA7F3D0),
    Color(0xFFFFD39A),
    Color(0xFFC4B5FD),
  ];

  /// A deep, saturated palette suited to dark glass.
  static const List<Color> darkColors = <Color>[
    Color(0xFF2B5BFF),
    Color(0xFFB0249A),
    Color(0xFF0FA39A),
    Color(0xFF6B2CF5),
    Color(0xFFFF6A3D),
  ];

  /// The colors of the light blobs, one blob per color.
  final List<Color> colors;

  /// The color under the blobs.
  final Color baseColor;

  /// Whether the blobs slowly drift.
  final bool animate;

  /// The content drawn on top of the backdrop.
  final Widget? child;

  @override
  State<GlassBackground> createState() => _GlassBackgroundState();
}

class _GlassBackgroundState extends State<GlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(GlassBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.animate && !reduceMotion) {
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
    return CustomPaint(
      painter: _BlobPainter(
        animation: _controller,
        colors: widget.colors,
        baseColor: widget.baseColor,
      ),
      isComplex: true,
      willChange: widget.animate,
      child: widget.child,
    );
  }
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.animation,
    required this.colors,
    required this.baseColor,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<Color> colors;
  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = baseColor);
    final double t = animation.value * 2 * math.pi;
    final double shortest = size.shortestSide;
    // On a tall page (a long scrolling screen) one set of blobs would leave
    // most of it flat, and frosted glass over a flat colour just looks
    // white. The set repeats every band of roughly a screen's height.
    final double band = math.max(shortest * 1.1, 1);
    final int bands = math.max(1, (size.height / band).ceil());
    final double bandHeight = size.height / bands;
    for (int b = 0; b < bands; b++) {
      for (int i = 0; i < colors.length; i++) {
        // Each blob orbits its own anchor at its own phase; each band
        // shifts the pattern so it does not visibly repeat.
        final int k = i + b * 2;
        final double phase = k * 1.7;
        final Offset anchor = Offset(
          size.width * (0.15 + 0.7 * ((k * 0.37) % 1)),
          bandHeight * (b + 0.12 + 0.76 * ((i * 0.61 + 0.2) % 1)),
        );
        final Offset center =
            anchor +
            Offset(math.cos(t + phase), math.sin(t * 0.8 + phase)) *
                (shortest * 0.08);
        final double radius = shortest * (0.42 + 0.08 * math.sin(t + k));
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[
                colors[i].withValues(alpha: 0.85),
                colors[i].withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: center, radius: radius)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BlobPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.baseColor != baseColor;
}
