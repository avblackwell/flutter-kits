import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/skeuo_theme_data.dart';

/// Paints a soft shadow *inside* [rrect], making the area look recessed.
///
/// Flutter's [BoxShadow] only draws outside a box, so recessed wells, grooves
/// and slots in the kit use this helper instead.
void paintInnerShadow(
  Canvas canvas,
  RRect rrect, {
  required Color color,
  double blurRadius = 4,
  Offset offset = const Offset(0, 2),
}) {
  final double spread = blurRadius * 3 + offset.distance + 2;
  final Path path = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(rrect.outerRect.inflate(spread))
    ..addRRect(rrect.shift(offset));
  canvas
    ..save()
    ..clipRRect(rrect)
    ..drawPath(
      path,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          Shadow.convertRadiusToSigma(blurRadius),
        ),
    )
    ..restore();
}

/// Draws a dashed "stitched seam" along [path].
///
/// A darker groove is drawn first, then each stitch with a small shadow so the
/// thread appears to sit on top of the material.
void paintStitches(Canvas canvas, Path path, SkeuoThemeData theme) {
  final Paint groove = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = theme.stitchWidth + 1.4
    ..color = theme.shadow.withValues(alpha: 0.28);
  canvas.drawPath(path, groove);

  final Path dashes = Path();
  final double dash = theme.stitchLength;
  final double gap = theme.stitchGap;
  for (final ui.PathMetric metric in path.computeMetrics()) {
    double distance = gap / 2;
    while (distance < metric.length) {
      final double end = math.min(distance + dash, metric.length);
      dashes.addPath(metric.extractPath(distance, end), Offset.zero);
      distance = end + gap;
    }
  }
  final Paint thread = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = theme.stitchWidth;
  canvas
    ..drawPath(
      dashes.shift(const Offset(0.5, 1)),
      thread..color = theme.shadow.withValues(alpha: 0.55),
    )
    ..drawPath(dashes, thread..color = theme.stitch);
}

/// Paints stitched leather with a procedural grain.
///
/// The grain is generated from [SkeuoThemeData.textureSeed], so it is stable
/// across frames and repaints only when the size or theme changes.
class LeatherPainter extends CustomPainter {
  /// Creates a leather painter.
  const LeatherPainter({
    required this.theme,
    required this.borderRadius,
    this.color,
    this.stitched = true,
  });

  /// Theme supplying colors, grain density and stitch metrics.
  final SkeuoThemeData theme;

  /// Corner radii of the leather piece.
  final BorderRadius borderRadius;

  /// Overrides [SkeuoThemeData.leather].
  final Color? color;

  /// Whether to draw a stitched seam around the edge.
  final bool stitched;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = borderRadius.toRRect(rect);
    final Color base = color ?? theme.leather;
    final Color shade = Color.lerp(base, theme.leatherShade, 0.7)!;

    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(base, theme.sheen, 0.08)!,
              base,
              Color.lerp(base, shade, 0.55)!,
            ],
            stops: const <double>[0, 0.45, 1],
          ).createShader(rect),
      );

    _paintGrain(canvas, size, shade);
    canvas.restore();

    // Rolled edge: a light top bevel and dark bottom bevel.
    paintInnerShadow(
      canvas,
      rrect,
      color: theme.shadow.withValues(alpha: 0.45),
      blurRadius: 3,
      offset: const Offset(0, -1.5),
    );
    paintInnerShadow(
      canvas,
      rrect,
      color: theme.sheen.withValues(alpha: 0.18),
      blurRadius: 2,
      offset: const Offset(0, 1.5),
    );

    if (stitched) {
      final double inset = theme.stitchInset;
      if (size.shortestSide > inset * 3) {
        final RRect seam = rrect.deflate(inset);
        paintStitches(canvas, Path()..addRRect(seam), theme);
      }
    }
  }

  void _paintGrain(Canvas canvas, Size size, Color shade) {
    if (theme.grainDensity <= 0) {
      return;
    }
    final math.Random random = math.Random(theme.textureSeed);
    final int count = (size.width * size.height / 26 * theme.grainDensity)
        .clamp(0, 30000)
        .toInt();
    final List<Offset> dark = <Offset>[];
    final List<Offset> light = <Offset>[];
    for (int i = 0; i < count; i++) {
      final Offset p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      (i.isEven ? dark : light).add(p);
    }
    canvas
      ..drawPoints(
        ui.PointMode.points,
        dark,
        Paint()
          ..color = shade.withValues(alpha: 0.35)
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round,
      )
      ..drawPoints(
        ui.PointMode.points,
        light,
        Paint()
          ..color = theme.sheen.withValues(alpha: 0.07)
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );

    // A few soft creases.
    final Paint crease = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = shade.withValues(alpha: 0.18);
    final int creases = (size.longestSide / 60 * theme.grainDensity).round();
    for (int i = 0; i < creases; i++) {
      final Offset start = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final double len = 12 + random.nextDouble() * 30;
      final double angle = random.nextDouble() * math.pi;
      final Offset end = start + Offset.fromDirection(angle, len);
      final Offset control =
          Offset.lerp(start, end, 0.5)! +
          Offset.fromDirection(angle + math.pi / 2, 4);
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy),
        crease,
      );
    }
  }

  @override
  bool shouldRepaint(LeatherPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.color != color ||
      oldDelegate.stitched != stitched;
}

/// Paints a sheet of paper with fibers, a vignette and optional ruled lines.
class PaperPainter extends CustomPainter {
  /// Creates a paper painter.
  const PaperPainter({
    required this.theme,
    required this.borderRadius,
    this.ruleSpacing,
    this.ruleOffset = 0,
    this.marginLine,
  });

  /// Theme supplying paper and rule colors.
  final SkeuoThemeData theme;

  /// Corner radii of the sheet.
  final BorderRadius borderRadius;

  /// Distance between ruled lines; null for blank paper.
  final double? ruleSpacing;

  /// Vertical offset of the first ruled line.
  final double ruleOffset;

  /// X position of the vertical margin line; null for none.
  final double? marginLine;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = borderRadius.toRRect(rect);
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(rect, Paint()..color = theme.paper);

    if (theme.grainDensity > 0) {
      final math.Random random = math.Random(theme.textureSeed + 31);
      final Paint fiber = Paint()
        ..strokeWidth = 0.6
        ..color = theme.paperShade.withValues(alpha: 0.45);
      final int count = (size.width * size.height / 420 * theme.grainDensity)
          .clamp(0, 6000)
          .toInt();
      for (int i = 0; i < count; i++) {
        final Offset p = Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        );
        canvas.drawLine(
          p,
          p +
              Offset.fromDirection(
                random.nextDouble() * math.pi,
                1.5 + random.nextDouble() * 3,
              ),
          fiber,
        );
      }
    }

    final double? spacing = ruleSpacing;
    if (spacing != null && spacing > 2) {
      final Paint rule = Paint()
        ..color = theme.paperRule.withValues(alpha: 0.7)
        ..strokeWidth = 1;
      for (double y = ruleOffset + spacing; y < size.height; y += spacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
      }
    }
    final double? margin = marginLine;
    if (margin != null) {
      final Paint line = Paint()
        ..color = theme.paperMargin.withValues(alpha: 0.8)
        ..strokeWidth = 1;
      canvas
        ..drawLine(Offset(margin, 0), Offset(margin, size.height), line)
        ..drawLine(
          Offset(margin + 3, 0),
          Offset(margin + 3, size.height),
          line,
        );
    }

    // Aged edges.
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 0.95,
            colors: <Color>[
              theme.paperShade.withValues(alpha: 0),
              theme.paperShade.withValues(alpha: 0.55),
            ],
            stops: const <double>[0.7, 1],
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(PaperPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.ruleSpacing != ruleSpacing ||
      oldDelegate.ruleOffset != ruleOffset ||
      oldDelegate.marginLine != marginLine;
}

/// Paints a brushed-metal plate.
class BrushedMetalPainter extends CustomPainter {
  /// Creates a brushed-metal painter.
  const BrushedMetalPainter({
    required this.theme,
    required this.borderRadius,
    this.brass = false,
  });

  /// Theme supplying metal colors.
  final SkeuoThemeData theme;

  /// Corner radii of the plate.
  final BorderRadius borderRadius;

  /// Uses the brass colors instead of steel.
  final bool brass;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = borderRadius.toRRect(rect);
    final Color light = brass ? theme.brassLight : theme.metalLight;
    final Color dark = brass ? theme.brassDark : theme.metalDark;
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              light,
              Color.lerp(light, dark, 0.45)!,
              light,
              Color.lerp(light, dark, 0.7)!,
              Color.lerp(light, dark, 0.3)!,
            ],
            stops: const <double>[0, 0.3, 0.5, 0.8, 1],
          ).createShader(rect),
      );
    if (theme.grainDensity > 0) {
      final math.Random random = math.Random(theme.textureSeed + 97);
      final int lines = (size.height * 1.6 * theme.grainDensity).toInt();
      final Paint p = Paint()..strokeWidth = 0.6;
      for (int i = 0; i < lines; i++) {
        final double y = random.nextDouble() * size.height;
        final double x = random.nextDouble() * size.width;
        final double len = size.width * (0.2 + random.nextDouble() * 0.8);
        p.color = (random.nextBool() ? theme.sheen : theme.shadow).withValues(
          alpha: 0.05 + random.nextDouble() * 0.07,
        );
        canvas.drawLine(Offset(x - len / 2, y), Offset(x + len / 2, y), p);
      }
    }
    canvas.restore();
    paintInnerShadow(
      canvas,
      rrect,
      color: theme.sheen.withValues(alpha: 0.6),
      blurRadius: 1.2,
      offset: const Offset(0, 1.2),
    );
    paintInnerShadow(
      canvas,
      rrect,
      color: theme.shadow.withValues(alpha: 0.35),
      blurRadius: 1.5,
      offset: const Offset(0, -1.2),
    );
  }

  @override
  bool shouldRepaint(BrushedMetalPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.brass != brass;
}

/// Standard raised drop shadows for physical objects resting on a surface.
List<BoxShadow> raisedShadows(SkeuoThemeData theme, {double elevation = 1}) {
  return <BoxShadow>[
    BoxShadow(
      color: theme.shadow.withValues(alpha: 0.45),
      blurRadius: 2 * elevation,
      offset: Offset(0, 1.5 * elevation),
    ),
    BoxShadow(
      color: theme.shadow.withValues(alpha: 0.30),
      blurRadius: 10 * elevation,
      offset: Offset(0, 5 * elevation),
    ),
  ];
}
