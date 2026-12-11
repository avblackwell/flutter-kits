import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paints a brushed metal texture: a soft vertical sheen with fine
/// horizontal grain lines.
///
/// The grain is generated from a fixed [seed], so it is stable across
/// repaints and identical on every platform.
class BrushedMetalPainter extends CustomPainter {
  /// Creates a brushed metal painter.
  const BrushedMetalPainter({
    required this.light,
    required this.dark,
    this.borderRadius = BorderRadius.zero,
    this.seed = 7,
  });

  /// The brightest tone of the metal.
  final Color light;

  /// The darkest tone of the metal.
  final Color dark;

  /// Corner radii to clip the texture to.
  final BorderRadius borderRadius;

  /// Seed for the grain pattern.
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    canvas.save();
    canvas.clipRRect(rrect);

    final mid = Color.lerp(light, dark, 0.45)!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[light, mid, light, dark],
          stops: const <double>[0, 0.35, 0.6, 1],
        ).createShader(rect),
    );

    // Fine horizontal grain.
    final random = math.Random(seed);
    final grain = Paint()..strokeWidth = 1;
    for (double y = 0.5; y < size.height; y += 1) {
      final v = random.nextDouble();
      if (v < 0.45) continue;
      final isLight = random.nextBool();
      grain.color =
          (isLight ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
              .withValues(alpha: 0.03 + random.nextDouble() * 0.06);
      final start = random.nextDouble() * size.width * 0.3;
      final end = size.width - random.nextDouble() * size.width * 0.3;
      canvas.drawLine(Offset(start, y), Offset(end, y), grain);
    }

    // Diagonal sheen.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0x00FFFFFF),
            Color(0x33FFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: <double>[0.25, 0.5, 0.75],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrushedMetalPainter oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.dark != dark ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.seed != seed;
}

/// Draws a check mark glyph scaled to its box.
class CheckGlyphPainter extends CustomPainter {
  /// Creates a check mark painter.
  const CheckGlyphPainter({required this.color, this.progress = 1});

  /// Stroke color.
  final Color color;

  /// How much of the stroke to draw, from 0 to 1.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || size.isEmpty) return;
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.78, size.height * 0.3);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final partial = metric.extractPath(0, metric.length * progress);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.shortestSide * 0.14;
    canvas.drawPath(
      partial.shift(const Offset(0, 1)),
      paint..color = const Color(0x40000000),
    );
    canvas.drawPath(partial, paint..color = color);
  }

  @override
  bool shouldRepaint(CheckGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
