import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// An 8x8 one-bit fill pattern, used for dithered "gray" shading.
///
/// Every pattern is generated from simple ordered-dither math or geometric
/// rules, so the bitmaps are original to this package.
enum MonoPattern {
  /// No ink at all.
  white,

  /// 1 in 8 pixels inked: a very light tint.
  gray12,

  /// 1 in 4 pixels inked.
  gray25,

  /// A checkerboard: every other pixel inked.
  gray50,

  /// 3 in 4 pixels inked.
  gray75,

  /// Solid ink.
  black,

  /// Every other row inked: the pinstripe used by active title bars.
  pinstripe,

  /// Diagonal stripes, used by indeterminate progress bars.
  diagonal,

  /// A small brick weave, handy for desktop backgrounds.
  brick;

  /// Whether the pixel at ([x], [y]) is inked. Coordinates wrap every 8.
  bool isInked(int x, int y) {
    final int px = x & 7;
    final int py = y & 7;
    // 4x4 Bayer ordered-dither matrix, thresholds 0..15.
    const List<int> bayer = <int>[
      0,
      8,
      2,
      10,
      12,
      4,
      14,
      6,
      3,
      11,
      1,
      9,
      15,
      7,
      13,
      5,
    ];
    final int threshold = bayer[(py & 3) * 4 + (px & 3)];
    return switch (this) {
      MonoPattern.white => false,
      MonoPattern.gray12 => threshold < 2,
      MonoPattern.gray25 => threshold < 4,
      MonoPattern.gray50 => (px + py).isOdd,
      MonoPattern.gray75 => threshold < 12,
      MonoPattern.black => true,
      MonoPattern.pinstripe => py.isEven,
      MonoPattern.diagonal => ((px + py) & 7) < 3,
      MonoPattern.brick =>
        py == 3 ||
            py == 7 ||
            (py < 3 && px == 0) ||
            (py > 3 && py < 7 && px == 4),
    };
  }
}

/// Builds and caches tiled [Paint]s for [MonoPattern]s.
///
/// Each (pattern, ink, paper) combination is rasterised once into an 8x8
/// image and reused as a repeating [ImageShader], so large dithered areas
/// cost a single draw call.
abstract final class MonoPatternCache {
  static final Map<(MonoPattern, Color, Color), ui.Image> _images =
      <(MonoPattern, Color, Color), ui.Image>{};

  static ui.Image _imageFor(MonoPattern pattern, Color ink, Color paper) {
    return _images.putIfAbsent((pattern, ink, paper), () {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      final Paint inkPaint = Paint()
        ..color = ink
        ..isAntiAlias = false;
      if (paper.a > 0) {
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 8, 8),
          Paint()
            ..color = paper
            ..isAntiAlias = false,
        );
      }
      for (int y = 0; y < 8; y++) {
        for (int x = 0; x < 8; x++) {
          if (pattern.isInked(x, y)) {
            canvas.drawRect(
              Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
              inkPaint,
            );
          }
        }
      }
      final ui.Picture picture = recorder.endRecording();
      final ui.Image image = picture.toImageSync(8, 8);
      picture.dispose();
      return image;
    });
  }

  /// A [Paint] that tiles [pattern] using [ink] for set pixels and [paper]
  /// for unset ones. Pass a transparent [paper] to overlay ink only.
  ///
  /// [pixel] is the size of one pattern pixel in logical pixels and [origin]
  /// shifts the tiling (used for animated stripes).
  static Paint paint(
    MonoPattern pattern, {
    required Color ink,
    required Color paper,
    double pixel = 1,
    Offset origin = Offset.zero,
  }) {
    final Matrix4 matrix = Matrix4.identity()
      ..translateByDouble(origin.dx, origin.dy, 0, 1)
      ..scaleByDouble(pixel, pixel, 1, 1);
    return Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.none
      ..shader = ImageShader(
        _imageFor(pattern, ink, paper),
        TileMode.repeated,
        TileMode.repeated,
        matrix.storage,
        filterQuality: FilterQuality.none,
      );
  }

  /// Releases every cached pattern image. Mostly useful in tests.
  static void clear() {
    for (final ui.Image image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }
}
