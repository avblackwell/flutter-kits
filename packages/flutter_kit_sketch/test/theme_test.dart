import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  test('copyWith and equality', () {
    const SketchThemeData a = SketchThemeData.paper();
    final SketchThemeData b = a.copyWith(roughness: 2);
    expect(b.roughness, 2);
    expect(b == a, isFalse);
    expect(b.copyWith(roughness: 1), a);
    expect(b.copyWith(roughness: 1).hashCode, a.hashCode);
  });

  test(
    'lerp interpolates colours and switches discrete values at midpoint',
    () {
      const SketchThemeData a = SketchThemeData.paper();
      const SketchThemeData b = SketchThemeData.chalkboard();
      expect(SketchThemeData.lerp(a, b, 0), a);
      expect(SketchThemeData.lerp(a, b, 1), b);
      final SketchThemeData mid = SketchThemeData.lerp(a, b, 0.5);
      expect(
        mid.strokeWidth,
        closeTo((a.strokeWidth + b.strokeWidth) / 2, 1e-9),
      );
    },
  );

  testWidgets('SketchTheme.of falls back to paper theme', (
    WidgetTester tester,
  ) async {
    late SketchThemeData found;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          found = SketchTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(found, const SketchThemeData.paper());
  });

  testWidgets('SketchScope provides theme and text style', (
    WidgetTester tester,
  ) async {
    const SketchThemeData theme = SketchThemeData.chalkboard();
    late SketchThemeData found;
    late TextStyle style;
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (BuildContext context) {
            found = SketchTheme.of(context);
            style = DefaultTextStyle.of(context).style;
            return const SizedBox();
          },
        ),
        theme: theme,
      ),
    );
    expect(found, theme);
    expect(style.color, theme.inkColor);
  });

  testWidgets('AnimatedSketchTheme animates between themes', (
    WidgetTester tester,
  ) async {
    late SketchThemeData found;
    Widget build(SketchThemeData data) => AnimatedSketchTheme(
      data: data,
      duration: const Duration(milliseconds: 100),
      child: Builder(
        builder: (BuildContext context) {
          found = SketchTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(build(const SketchThemeData.paper()));
    await tester.pumpWidget(build(const SketchThemeData.chalkboard()));
    await tester.pump(const Duration(milliseconds: 50));
    expect(found, isNot(const SketchThemeData.paper()));
    expect(found, isNot(const SketchThemeData.chalkboard()));
    await tester.pumpAndSettle();
    expect(found, const SketchThemeData.chalkboard());
  });
}
