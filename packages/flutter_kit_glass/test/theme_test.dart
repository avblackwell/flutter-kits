import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GlassThemeData', () {
    test('copyWith replaces only the given fields', () {
      final GlassThemeData base = GlassThemeData.light();
      final GlassThemeData copy = base.copyWith(blurSigma: 4);
      expect(copy.blurSigma, 4);
      expect(copy.accentColor, base.accentColor);
      expect(copy, isNot(base));
      expect(base.copyWith(), base);
    });

    test('value equality and hashCode', () {
      expect(GlassThemeData.dark(), GlassThemeData.dark());
      expect(GlassThemeData.dark().hashCode, GlassThemeData.dark().hashCode);
      expect(GlassThemeData.dark(), isNot(GlassThemeData.light()));
    });

    test('lerp returns the ends at 0 and 1', () {
      final GlassThemeData a = GlassThemeData.light();
      final GlassThemeData b = GlassThemeData.dark();
      expect(GlassThemeData.lerp(a, b, 0), a);
      expect(GlassThemeData.lerp(a, b, 1), b);
      final GlassThemeData mid = GlassThemeData.lerp(a, b, 0.5);
      expect(mid.blurSigma, (a.blurSigma + b.blurSigma) / 2);
    });

    test('high contrast variant is opaque and borders are stronger', () {
      final GlassThemeData hc = GlassThemeData.light().toHighContrast();
      expect(hc.surfaceColor.a, greaterThan(0.9));
      expect(hc.borderWidth, greaterThanOrEqualTo(1.5));
      expect(hc.secondaryForegroundColor, hc.foregroundColor);
    });
  });

  group('GlassTheme', () {
    testWidgets('of() falls back to light glass without an ancestor', (
      WidgetTester tester,
    ) async {
      late GlassThemeData found;
      await tester.pumpWidget(
        Builder(
          builder: (BuildContext context) {
            found = GlassTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(found, GlassThemeData.light());
    });

    testWidgets('of() applies high contrast from MediaQuery', (
      WidgetTester tester,
    ) async {
      late GlassThemeData found;
      late Duration motion;
      final GlassThemeData dark = GlassThemeData.dark();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            highContrast: true,
            disableAnimations: true,
          ),
          child: GlassTheme(
            data: dark,
            child: Builder(
              builder: (BuildContext context) {
                found = GlassTheme.of(context);
                motion = GlassTheme.motionOf(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(found, dark.toHighContrast());
      expect(motion, Duration.zero);
    });

    testWidgets('AnimatedGlassTheme interpolates between themes', (
      WidgetTester tester,
    ) async {
      late GlassThemeData found;
      Widget build(GlassThemeData data) => AnimatedGlassTheme(
        data: data,
        duration: const Duration(milliseconds: 100),
        curve: Curves.linear,
        child: Builder(
          builder: (BuildContext context) {
            found = GlassTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      final GlassThemeData light = GlassThemeData.light();
      final GlassThemeData dark = GlassThemeData.dark();
      await tester.pumpWidget(build(light));
      await tester.pumpWidget(build(dark));
      await tester.pump(const Duration(milliseconds: 50));
      expect(found, GlassThemeData.lerp(light, dark, 0.5));
      await tester.pumpAndSettle();
      expect(found, dark);
    });
  });
}
