import 'dart:ui';

import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Rect boundsOf(Path p) => p.getBounds();

  test('same seed produces identical wobble', () {
    const Rect r = Rect.fromLTWH(0, 0, 100, 50);
    final Path a = Sketcher(seed: 42).rectangle(r);
    final Path b = Sketcher(seed: 42).rectangle(r);
    final Path c = Sketcher(seed: 43).rectangle(r);
    expect(boundsOf(a), boundsOf(b));
    expect(boundsOf(a) == boundsOf(c), isFalse);
  });

  test('zero roughness keeps lines on their ideal path', () {
    final Path p = Path();
    Sketcher(seed: 1, roughness: 0).line(p, Offset.zero, const Offset(100, 0));
    final Rect b = boundsOf(p);
    expect(b.top, closeTo(0, 1e-6));
    expect(b.bottom, closeTo(0, 1e-6));
    expect(b.width, closeTo(100, 1e-6));
  });

  test('roughened shapes stay close to the ideal shape', () {
    const Rect r = Rect.fromLTWH(10, 10, 200, 100);
    final Path p = Sketcher(seed: 7).roughen(Path()..addOval(r));
    expect(boundsOf(p).inflate(-4).overlaps(r), isTrue);
    expect(r.inflate(6).contains(boundsOf(p).topLeft), isTrue);
  });

  test('decoration equality, copyWith and lerp', () {
    const SketchDecoration a = SketchDecoration(color: Color(0xFF000000));
    final SketchDecoration b = a.copyWith(
      color: const Color(0xFFFFFFFF),
      strokeWidth: 3,
    );
    expect(a == a.copyWith(), isTrue);
    expect(a == b, isFalse);
    final SketchDecoration mid = SketchDecoration.lerp(a, b, 0.5);
    expect(mid.strokeWidth, closeTo((a.strokeWidth + b.strokeWidth) / 2, 1e-9));
    expect(a.lerpTo(b, 1), b);
  });

  test('every shape and fill paints without throwing', () {
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    for (final SketchShape shape in SketchShape.values) {
      for (final SketchFill fill in SketchFill.values) {
        SketchDecoration(
          color: const Color(0xFF000000),
          shape: shape,
          fill: fill,
          shadowOffset: const Offset(3, 3),
        ).paintInto(canvas, const Rect.fromLTWH(0, 0, 120, 60));
      }
    }
    recorder.endRecording().dispose();
  });
}
