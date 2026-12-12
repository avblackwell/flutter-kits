import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/terminal_theme.dart';

/// Paints a box-drawing style rectangle border with an optional phosphor glow.
class TerminalBorderPainter extends CustomPainter {
  /// Creates a border painter.
  const TerminalBorderPainter({
    required this.color,
    required this.style,
    required this.strokeWidth,
    this.glowRadius = 0,
    this.glowOpacity = 0,
    this.fill,
  });

  /// Line colour.
  final Color color;

  /// Line style.
  final TerminalBorderStyle style;

  /// Base stroke width.
  final double strokeWidth;

  /// Blur radius of the glow, zero for none.
  final double glowRadius;

  /// Opacity of the glow.
  final double glowOpacity;

  /// Optional fill painted inside the border.
  final Color? fill;

  /// The inset that content should keep from the edges to clear the lines.
  static double insetFor(TerminalBorderStyle style, double strokeWidth) =>
      switch (style) {
        TerminalBorderStyle.double => strokeWidth * 4,
        TerminalBorderStyle.heavy => strokeWidth * 2,
        TerminalBorderStyle.single ||
        TerminalBorderStyle.rounded => strokeWidth,
      };

  List<RRect> _rects(Size size) {
    final double half = _stroke / 2;
    final Rect outer = (Offset.zero & size).deflate(half);
    final Radius radius = style == TerminalBorderStyle.rounded
        ? Radius.circular(math.min(8, outer.shortestSide / 2))
        : Radius.zero;
    final List<RRect> rects = <RRect>[RRect.fromRectAndRadius(outer, radius)];
    if (style == TerminalBorderStyle.double) {
      rects.add(
        RRect.fromRectAndRadius(outer.deflate(strokeWidth * 2.5), radius),
      );
    }
    return rects;
  }

  double get _stroke =>
      style == TerminalBorderStyle.heavy ? strokeWidth * 2 : strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final List<RRect> rects = _rects(size);
    if (fill != null) {
      canvas.drawRRect(rects.first, Paint()..color = fill!);
    }
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = color;
    if (glowRadius > 0 && glowOpacity > 0) {
      final Paint glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke * 2
        ..color = color.withValues(alpha: glowOpacity * color.a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius / 2);
      for (final RRect r in rects) {
        canvas.drawRRect(r, glow);
      }
    }
    for (final RRect r in rects) {
      canvas.drawRRect(r, line);
    }
  }

  @override
  bool shouldRepaint(TerminalBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.style != style ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.glowRadius != glowRadius ||
      oldDelegate.glowOpacity != glowOpacity ||
      oldDelegate.fill != fill;
}

/// Paints a horizontal row of character-cell blocks, as used by text-mode
/// progress bars and sliders: filled cells are solid, empty cells are a faint
/// stipple.
class TerminalCellBarPainter extends CustomPainter {
  /// Creates a cell bar painter.
  const TerminalCellBarPainter({
    required this.cells,
    required this.filled,
    required this.color,
    required this.emptyColor,
    this.highlightCell,
    this.highlightColor,
    this.glowRadius = 0,
    this.glowOpacity = 0,
  });

  /// Total number of cells.
  final int cells;

  /// Number of filled cells; fractional values partially fill a cell.
  final double filled;

  /// Colour of filled cells.
  final Color color;

  /// Colour of the empty-cell stipple.
  final Color emptyColor;

  /// Optional cell index to draw in [highlightColor] (for example a thumb).
  final int? highlightCell;

  /// Colour of [highlightCell].
  final Color? highlightColor;

  /// Glow blur radius.
  final double glowRadius;

  /// Glow opacity.
  final double glowOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (cells <= 0 || size.isEmpty) return;
    final double cellW = size.width / cells;
    final double gap = math.max(1, cellW * 0.12);
    final Paint solid = Paint()..color = color;
    final Paint empty = Paint()..color = emptyColor;
    final Paint? glow = glowRadius > 0 && glowOpacity > 0
        ? (Paint()
            ..color = color.withValues(alpha: glowOpacity * color.a)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius / 2))
        : null;
    for (int i = 0; i < cells; i++) {
      final Rect cell = Rect.fromLTWH(
        i * cellW + gap / 2,
        0,
        cellW - gap,
        size.height,
      );
      final double amount = (filled - i).clamp(0.0, 1.0);
      if (i == highlightCell && highlightColor != null) {
        canvas.drawRect(cell, Paint()..color = highlightColor!);
        continue;
      }
      if (amount > 0) {
        final Rect part = Rect.fromLTWH(
          cell.left,
          cell.top,
          cell.width * amount,
          cell.height,
        );
        if (glow != null) canvas.drawRect(part, glow);
        canvas.drawRect(part, solid);
      }
      if (amount < 1) {
        // Stipple: a sparse dot grid, like a light shade block.
        final double step = math.max(2, cell.width / 3);
        for (double y = cell.top + step / 2; y < cell.bottom; y += step) {
          for (
            double x = cell.left + cell.width * amount + step / 2;
            x < cell.right;
            x += step
          ) {
            canvas.drawRect(
              Rect.fromCenter(center: Offset(x, y), width: 1.2, height: 1.2),
              empty,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(TerminalCellBarPainter oldDelegate) =>
      oldDelegate.cells != cells ||
      oldDelegate.filled != filled ||
      oldDelegate.color != color ||
      oldDelegate.emptyColor != emptyColor ||
      oldDelegate.highlightCell != highlightCell ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.glowRadius != glowRadius ||
      oldDelegate.glowOpacity != glowOpacity;
}

/// Paints a horizontal rule in a [TerminalBorderStyle].
class TerminalRulePainter extends CustomPainter {
  /// Creates a rule painter.
  const TerminalRulePainter({
    required this.color,
    required this.style,
    required this.strokeWidth,
  });

  /// Line colour.
  final Color color;

  /// Line style.
  final TerminalBorderStyle style;

  /// Stroke width.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = style == TerminalBorderStyle.heavy
          ? strokeWidth * 2
          : strokeWidth;
    final double y = size.height / 2;
    if (style == TerminalBorderStyle.double) {
      final double d = strokeWidth * 1.25;
      canvas
        ..drawLine(Offset(0, y - d), Offset(size.width, y - d), p)
        ..drawLine(Offset(0, y + d), Offset(size.width, y + d), p);
    } else {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(TerminalRulePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.style != style ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Paints a still CRT screen: the screen colour, scanlines and darkened
/// edges.
///
/// This is the static part of `CrtScreen`, used by `TerminalKit` for the
/// page background. It never animates; wrap an app in `CrtScreen` as well
/// for flicker and a refresh band.
class TerminalScreenPainter extends CustomPainter {
  /// Creates a screen painter.
  const TerminalScreenPainter({
    required this.background,
    this.scanlineOpacity = 0,
    this.scanlineSpacing = 3,
    this.vignette = 0,
  });

  /// The screen colour.
  final Color background;

  /// Darkness of the scanlines, from 0 (off) to 1.
  final double scanlineOpacity;

  /// Distance in logical pixels between scanlines.
  final double scanlineSpacing;

  /// Strength of the darkened edges, from 0 (off) to 1.
  final double vignette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = background);
    if (scanlineOpacity > 0 && scanlineSpacing > 0) {
      final Paint line = Paint()
        ..color = const Color(0xFF000000)
            .withValues(alpha: scanlineOpacity.clamp(0.0, 1.0));
      final double h = scanlineSpacing / 2;
      for (double y = 0; y < size.height; y += scanlineSpacing) {
        canvas.drawRect(Rect.fromLTWH(0, y + h, size.width, h), line);
      }
    }
    if (vignette > 0) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = RadialGradient(
            radius: 0.9,
            colors: <Color>[
              const Color(0x00000000),
              const Color(0xFF000000).withValues(alpha: vignette),
            ],
            stops: const <double>[0.7, 1.0],
          ).createShader(bounds),
      );
    }
  }

  @override
  bool shouldRepaint(TerminalScreenPainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.scanlineOpacity != scanlineOpacity ||
      oldDelegate.scanlineSpacing != scanlineSpacing ||
      oldDelegate.vignette != vignette;
}
