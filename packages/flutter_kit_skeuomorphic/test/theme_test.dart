import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SkeuoThemeData', () {
    test('presets are const and distinct', () {
      expect(const SkeuoThemeData.saddle(), const SkeuoThemeData.saddle());
      expect(
        const SkeuoThemeData.saddle(),
        isNot(const SkeuoThemeData.ebony()),
      );
    });

    test('copyWith replaces only the given fields', () {
      const SkeuoThemeData base = SkeuoThemeData.saddle();
      final SkeuoThemeData copy = base.copyWith(
        leather: const Color(0xFF112233),
        radius: 2,
      );
      expect(copy.leather, const Color(0xFF112233));
      expect(copy.radius, 2);
      expect(copy.paper, base.paper);
      expect(copy.copyWith(), copy);
      expect(copy.hashCode, copy.copyWith().hashCode);
    });

    test('lerp returns the endpoints at 0 and 1', () {
      const SkeuoThemeData a = SkeuoThemeData.saddle();
      const SkeuoThemeData b = SkeuoThemeData.ebony();
      expect(SkeuoThemeData.lerp(a, b, 0), a);
      expect(SkeuoThemeData.lerp(a, b, 1), b);
      final SkeuoThemeData mid = SkeuoThemeData.lerp(a, b, 0.5);
      expect(mid.leather, Color.lerp(a.leather, b.leather, 0.5));
    });
  });

  group('SkeuoTheme', () {
    testWidgets('of falls back to saddle without an ancestor', (
      WidgetTester tester,
    ) async {
      late SkeuoThemeData found;
      await tester.pumpWidget(
        Builder(
          builder: (BuildContext context) {
            found = SkeuoTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(found, const SkeuoThemeData.saddle());
    });

    testWidgets('AnimatedSkeuoTheme animates to a new theme', (
      WidgetTester tester,
    ) async {
      late SkeuoThemeData found;
      Widget build(SkeuoThemeData data) => AnimatedSkeuoTheme(
        data: data,
        child: Builder(
          builder: (BuildContext context) {
            found = SkeuoTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      await tester.pumpWidget(build(const SkeuoThemeData.saddle()));
      await tester.pumpWidget(build(const SkeuoThemeData.ebony()));
      await tester.pump(const Duration(milliseconds: 150));
      expect(found, isNot(const SkeuoThemeData.saddle()));
      expect(found, isNot(const SkeuoThemeData.ebony()));
      await tester.pumpAndSettle();
      expect(found, const SkeuoThemeData.ebony());
    });
  });
}
