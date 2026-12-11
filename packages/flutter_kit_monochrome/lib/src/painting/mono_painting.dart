import 'package:flutter/widgets.dart';

import 'mono_pattern.dart';

/// Low-level, pixel-crisp drawing helpers shared by every widget in the kit.
///
/// Everything is drawn with filled, non-antialiased rectangles so lines land
/// on whole pixels and stay strictly one-bit.
abstract final class MonoPainting {
  static Paint _solid(Color color) => Paint()
    ..color = color
    ..isAntiAlias = false;

  /// Fills [rect] with a solid [color].
  static void fill(Canvas canvas, Rect rect, Color color) {
    canvas.drawRect(rect, _solid(color));
  }

  /// Fills [rect] with [pattern].
  static void fillPattern(
    Canvas canvas,
    Rect rect,
    MonoPattern pattern, {
    required Color ink,
    required Color paper,
    double pixel = 1,
    Offset origin = Offset.zero,
  }) {
    canvas.drawRect(
      rect,
      MonoPatternCache.paint(
        pattern,
        ink: ink,
        paper: paper,
        pixel: pixel,
        origin: origin,
      ),
    );
  }

  /// Draws a rectangular frame of [width] just inside [rect].
  static void frame(Canvas canvas, Rect rect, Color color, double width) {
    final Paint p = _solid(color);
    canvas
      ..drawRect(Rect.fromLTWH(rect.left, rect.top, rect.width, width), p)
      ..drawRect(
        Rect.fromLTWH(rect.left, rect.bottom - width, rect.width, width),
        p,
      )
      ..drawRect(Rect.fromLTWH(rect.left, rect.top, width, rect.height), p)
      ..drawRect(
        Rect.fromLTWH(rect.right - width, rect.top, width, rect.height),
        p,
      );
  }

  /// Draws a one-bit drop shadow: an L of [depth] below and right of [rect].
  static void dropShadow(Canvas canvas, Rect rect, Color color, double depth) {
    if (depth <= 0) {
      return;
    }
    final Paint p = _solid(color);
    canvas
      ..drawRect(
        Rect.fromLTWH(rect.left + depth, rect.bottom, rect.width, depth),
        p,
      )
      ..drawRect(
        Rect.fromLTWH(rect.right, rect.top + depth, depth, rect.height),
        p,
      );
  }

  /// Draws a dotted (every other pixel) rectangle, the kit's focus ring.
  static void dottedFrame(Canvas canvas, Rect rect, Color color, double pixel) {
    final Paint p = _solid(color);
    final double step = pixel * 2;
    for (double x = rect.left; x < rect.right; x += step) {
      canvas
        ..drawRect(Rect.fromLTWH(x, rect.top, pixel, pixel), p)
        ..drawRect(Rect.fromLTWH(x, rect.bottom - pixel, pixel, pixel), p);
    }
    for (double y = rect.top; y < rect.bottom; y += step) {
      canvas
        ..drawRect(Rect.fromLTWH(rect.left, y, pixel, pixel), p)
        ..drawRect(Rect.fromLTWH(rect.right - pixel, y, pixel, pixel), p);
    }
  }

  /// Draws a dotted horizontal line.
  static void dottedHLine(
    Canvas canvas,
    double left,
    double right,
    double y,
    Color color,
    double pixel,
  ) {
    final Paint p = _solid(color);
    for (double x = left; x < right; x += pixel * 2) {
      canvas.drawRect(Rect.fromLTWH(x, y, pixel, pixel), p);
    }
  }

  /// Fills a rounded rectangle without antialiasing, giving stair-stepped
  /// corners in keeping with the one-bit look.
  static void fillRRect(Canvas canvas, RRect rrect, Color color) {
    canvas.drawRRect(rrect, _solid(color));
  }

  /// Strokes a rounded rectangle outline of [width] inside [rrect].
  static void strokeRRect(
    Canvas canvas,
    RRect rrect,
    Color color,
    double width,
  ) {
    final Paint p = _solid(color);
    canvas.drawDRRect(rrect, rrect.deflate(width), p);
  }

  /// Draws a filled or outlined circle (stair-stepped, no antialiasing).
  static void circle(
    Canvas canvas,
    Rect bounds,
    Color color, {
    double? strokeWidth,
  }) {
    if (strokeWidth == null) {
      canvas.drawOval(bounds, _solid(color));
    } else {
      canvas.drawDRRect(
        RRect.fromRectAndRadius(bounds, Radius.circular(bounds.width / 2)),
        RRect.fromRectAndRadius(
          bounds.deflate(strokeWidth),
          Radius.circular(bounds.width / 2 - strokeWidth),
        ),
        _solid(color),
      );
    }
  }
}
