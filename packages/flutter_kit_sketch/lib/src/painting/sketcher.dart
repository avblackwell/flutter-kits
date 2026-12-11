import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;

/// Generates hand-drawn looking paths.
///
/// A [Sketcher] is seeded, so the same seed always produces the same wobble.
/// That keeps outlines stable between frames instead of jittering on every
/// repaint. Use it inside your own [CustomPainter]s to draw extra sketchy
/// marks that match the kit.
class Sketcher {
  /// Creates a sketcher. A [roughness] of 0 produces clean geometry.
  Sketcher({required int seed, this.roughness = 1.0})
    : _random = math.Random(seed);

  /// How far strokes wander from their ideal path.
  final double roughness;

  final math.Random _random;

  /// A random value in `[-amount, amount]`, scaled by [roughness].
  double jitter(double amount) =>
      (_random.nextDouble() * 2 - 1) * amount * roughness;

  Offset _jitterOffset(double amount) => Offset(jitter(amount), jitter(amount));

  /// Adds a single wobbly stroke from [a] to [b] to [path].
  ///
  /// The stroke bows slightly and its ends wander, like a line drawn freehand
  /// with a ruler you forgot to hold down.
  void line(Path path, Offset a, Offset b, {double overshoot = 0}) {
    final Offset delta = b - a;
    final double length = delta.distance;
    if (length == 0) {
      return;
    }
    final Offset dir = delta / length;
    final Offset normal = Offset(-dir.dy, dir.dx);
    final double endJitter = math.min(length * 0.05, 1.8);
    final double over = overshoot * (0.4 + _random.nextDouble() * 0.6);
    final Offset start =
        a - dir * (over * roughness) + _jitterOffset(endJitter);
    final Offset end = b + dir * (over * roughness) + _jitterOffset(endJitter);
    final double bow = jitter(math.min(length * 0.02, 3.0));
    final Offset c1 =
        Offset.lerp(start, end, 0.3 + _random.nextDouble() * 0.15)! +
        normal * bow +
        _jitterOffset(endJitter * 0.5);
    final Offset c2 =
        Offset.lerp(start, end, 0.6 + _random.nextDouble() * 0.15)! +
        normal * bow +
        _jitterOffset(endJitter * 0.5);
    path
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
  }

  /// Adds an open polyline of wobbly segments through [points].
  void polyline(Path path, List<Offset> points, {double overshoot = 0}) {
    for (int i = 0; i < points.length - 1; i++) {
      line(path, points[i], points[i + 1], overshoot: overshoot);
    }
  }

  /// A rectangle drawn as four separate strokes whose ends cross at the
  /// corners.
  Path rectangle(Rect rect, {int passes = 1}) {
    final Path path = Path();
    final double overshoot = math.min(rect.shortestSide * 0.08, 3.0);
    for (int pass = 0; pass < passes; pass++) {
      line(path, rect.topLeft, rect.topRight, overshoot: overshoot);
      line(path, rect.topRight, rect.bottomRight, overshoot: overshoot);
      line(path, rect.bottomRight, rect.bottomLeft, overshoot: overshoot);
      line(path, rect.bottomLeft, rect.topLeft, overshoot: overshoot);
    }
    return path;
  }

  /// A wobbly version of any closed [ideal] path, drawn as one continuous
  /// stroke that slightly overshoots where it started.
  Path roughen(Path ideal, {int passes = 1, double step = 10}) {
    final Path out = Path();
    for (final PathMetric metric in ideal.computeMetrics()) {
      for (int pass = 0; pass < passes; pass++) {
        _roughenMetric(out, metric, step);
      }
    }
    return out;
  }

  void _roughenMetric(Path out, PathMetric metric, double step) {
    final double length = metric.length;
    if (length == 0) {
      return;
    }
    final int count = math.max(8, (length / step).round());
    final double start = _random.nextDouble() * length;
    final double overshoot = metric.isClosed
        ? length * (0.03 + _random.nextDouble() * 0.05)
        : 0;
    final double amplitude = math.min(1.6, length / 60);
    final List<Offset> points = <Offset>[];
    double drift = 0;
    for (int i = 0; i <= count; i++) {
      double distance = metric.isClosed
          ? start + (length + overshoot) * i / count
          : length * i / count;
      if (metric.isClosed) {
        distance %= length;
      }
      final Tangent? tangent = metric.getTangentForOffset(distance);
      if (tangent == null) {
        continue;
      }
      // Low-frequency drift so the stroke wanders smoothly.
      drift = drift * 0.65 + jitter(amplitude);
      final Offset normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      points.add(tangent.position + normal * drift);
    }
    _catmullRom(out, points);
  }

  /// Adds a smooth curve through [points] using Catmull-Rom splines.
  static void _catmullRom(Path path, List<Offset> points) {
    if (points.length < 2) {
      return;
    }
    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final Offset p0 = i == 0 ? points[i] : points[i - 1];
      final Offset p1 = points[i];
      final Offset p2 = points[i + 1];
      final Offset p3 = i + 2 < points.length ? points[i + 2] : p2;
      final Offset c1 = p1 + (p2 - p0) / 6;
      final Offset c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
  }

  /// Hatch lines that cover [bounds], to be clipped to a shape.
  ///
  /// With [zigzag] the lines join into one back-and-forth scribble.
  Path hatch(
    Rect bounds, {
    required double gap,
    required double angle,
    bool zigzag = false,
  }) {
    final Path path = Path();
    if (bounds.isEmpty || gap <= 0) {
      return path;
    }
    final Offset center = bounds.center;
    final double radius = bounds.longestSide * 0.75 + gap;
    final Offset dir = Offset(math.cos(angle), math.sin(angle));
    final Offset normal = Offset(-dir.dy, dir.dx);
    final List<Offset> zig = <Offset>[];
    int index = 0;
    for (double d = -radius; d <= radius; d += gap) {
      final double wobble = jitter(gap * 0.15);
      final Offset base = center + normal * (d + wobble);
      Offset a = base - dir * radius;
      Offset b = base + dir * radius;
      if (index.isOdd) {
        final Offset t = a;
        a = b;
        b = t;
      }
      if (zigzag) {
        zig
          ..add(a + _jitterOffset(1.5))
          ..add(b + _jitterOffset(1.5));
      } else {
        line(path, a, b);
      }
      index++;
    }
    if (zigzag && zig.isNotEmpty) {
      path.moveTo(zig.first.dx, zig.first.dy);
      for (final Offset p in zig.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path;
  }

  /// A hand-drawn check mark inside [rect].
  Path checkMark(Rect rect) {
    final Path path = Path();
    final Offset a = Offset(
      rect.left + rect.width * 0.18,
      rect.top + rect.height * 0.55,
    );
    final Offset b = Offset(
      rect.left + rect.width * 0.42,
      rect.top + rect.height * 0.8,
    );
    final Offset c = Offset(
      rect.left + rect.width * 0.88,
      rect.top + rect.height * 0.12,
    );
    line(path, a, b);
    line(path, b, c, overshoot: 2);
    return path;
  }

  /// A hand-drawn cross (×) inside [rect].
  Path cross(Rect rect) {
    final Path path = Path();
    line(path, rect.topLeft, rect.bottomRight, overshoot: 1);
    line(path, rect.topRight, rect.bottomLeft, overshoot: 1);
    return path;
  }

  /// A hand-drawn arrow from [from] to [to] with a two-stroke head.
  Path arrow(Offset from, Offset to, {double headLength = 10}) {
    final Path path = Path();
    line(path, from, to);
    final Offset dir = (from - to) / (from - to).distance;
    const double spread = 0.5;
    for (final double sign in <double>[-1, 1]) {
      final double a = math.atan2(dir.dy, dir.dx) + spread * sign;
      line(
        path,
        to,
        to + Offset(math.cos(a), math.sin(a)) * headLength,
        overshoot: 0.5,
      );
    }
    return path;
  }

  /// Stable seed for a widget, derived from any objects that identify it.
  static int seedFor(Object? a, [Object? b, Object? c]) =>
      Object.hash(a, b, c) & 0x7fffffff;
}
