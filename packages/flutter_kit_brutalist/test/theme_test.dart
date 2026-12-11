import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BrutalistThemeData', () {
    final BrutalistThemeData light = BrutalistThemeData.light();
    final BrutalistThemeData dark = BrutalistThemeData.dark();

    test('lerp returns the endpoints at 0 and 1', () {
      expect(BrutalistThemeData.lerp(light, dark, 0), light);
      expect(BrutalistThemeData.lerp(light, dark, 1), dark);
    });

    test('lerp blends colors halfway', () {
      final BrutalistThemeData mid = BrutalistThemeData.lerp(light, dark, .5);
      expect(
        mid.colors.paper,
        Color.lerp(light.colors.paper, dark.colors.paper, .5),
      );
    });

    test('copyWith replaces only what is given', () {
      final BrutalistThemeData t = light.copyWith(borderWidth: 5);
      expect(t.borderWidth, 5);
      expect(t.colors, light.colors);
      expect(t, isNot(light));
      expect(light.copyWith(), light);
      expect(light.copyWith().hashCode, light.hashCode);
    });

    test('fontFamily applies to every text style', () {
      final BrutalistThemeData t = BrutalistThemeData.light(fontFamily: 'X');
      expect(t.textStyles.display.fontFamily, 'X');
      expect(t.textStyles.caption.fontFamily, 'X');
    });

    test('tone maps every BrutalTone', () {
      for (final BrutalTone tone in BrutalTone.values) {
        expect(light.colors.tone(tone), isA<Color>());
      }
      expect(light.colors.tone(BrutalTone.neutral), light.colors.surface);
    });
  });

  testWidgets('of() falls back to the light theme', (
    WidgetTester tester,
  ) async {
    late BrutalistThemeData found;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          found = BrutalistTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(found, BrutalistThemeData.light());
  });

  testWidgets('motionOf is zero under reduced motion', (
    WidgetTester tester,
  ) async {
    late Duration motion;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: BrutalistTheme(
          data: BrutalistThemeData.light(),
          child: Builder(
            builder: (BuildContext context) {
              motion = BrutalistTheme.motionOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(motion, Duration.zero);
  });

  testWidgets('AnimatedBrutalistTheme animates to the new data', (
    WidgetTester tester,
  ) async {
    late BrutalistThemeData seen;
    Widget build(BrutalistThemeData data) => AnimatedBrutalistTheme(
      data: data,
      child: Builder(
        builder: (BuildContext context) {
          seen = BrutalistTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(build(BrutalistThemeData.light()));
    await tester.pumpWidget(build(BrutalistThemeData.dark()));
    await tester.pump(const Duration(milliseconds: 125));
    expect(seen.colors.paper, isNot(BrutalistThemeData.dark().colors.paper));
    await tester.pumpAndSettle();
    expect(seen, BrutalistThemeData.dark());
  });
}
