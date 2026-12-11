import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EinkThemeData', () {
    test('copyWith replaces only given tokens', () {
      final day = EinkThemeData.day();
      final copy = day.copyWith(ink: const Color(0xFF000000));
      expect(copy.ink, const Color(0xFF000000));
      expect(copy.paper, day.paper);
      expect(copy.typography, day.typography);
    });

    test('value equality and hashCode', () {
      expect(EinkThemeData.day(), EinkThemeData.day());
      expect(EinkThemeData.day().hashCode, EinkThemeData.day().hashCode);
      expect(EinkThemeData.day(), isNot(EinkThemeData.night()));
    });

    test('lerp endpoints match inputs', () {
      final a = EinkThemeData.day();
      final b = EinkThemeData.night();
      expect(EinkThemeData.lerp(a, b, 0).ink, a.ink);
      expect(EinkThemeData.lerp(a, b, 1).paper, b.paper);
    });

    test('faint ink keeps 4.5:1 contrast on paper in both palettes', () {
      double contrast(Color a, Color b) {
        final double la = a.computeLuminance();
        final double lb = b.computeLuminance();
        final double hi = la > lb ? la : lb;
        final double lo = la > lb ? lb : la;
        return (hi + 0.05) / (lo + 0.05);
      }

      for (final t in <EinkThemeData>[
        EinkThemeData.day(),
        EinkThemeData.night(),
      ]) {
        expect(contrast(t.ink, t.paper), greaterThan(12));
        expect(contrast(t.faintInk, t.paper), greaterThanOrEqualTo(4.5));
      }
    });

    test('typography scale multiplies sizes', () {
      final t = EinkTypography.serif();
      expect(t.scale(2).body.fontSize, t.body.fontSize! * 2);
    });
  });

  testWidgets('EinkTheme.of falls back to day theme', (tester) async {
    late EinkThemeData found;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          found = EinkTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(found, EinkThemeData.day());
  });

  testWidgets('EinkTheme provides data and default text style', (tester) async {
    final night = EinkThemeData.night();
    late EinkThemeData found;
    late TextStyle style;
    await tester.pumpWidget(
      EinkTheme(
        data: night,
        child: Builder(
          builder: (context) {
            found = EinkTheme.of(context);
            style = DefaultTextStyle.of(context).style;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(found, night);
    expect(style.color, night.ink);
  });
}
