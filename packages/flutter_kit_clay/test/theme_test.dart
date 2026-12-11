import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('ClayThemeData', () {
    test('lerp returns the ends at 0 and 1', () {
      final ClayThemeData a = ClayThemeData.light();
      final ClayThemeData b = ClayThemeData.dark();
      expect(ClayThemeData.lerp(a, b, 0), a);
      expect(ClayThemeData.lerp(a, b, 1), b);
      final ClayThemeData mid = ClayThemeData.lerp(a, b, 0.5);
      expect(mid.depth, (a.depth + b.depth) / 2);
      expect(mid.surface, Color.lerp(a.surface, b.surface, 0.5));
    });

    test('copyWith replaces only the given fields and keeps equality', () {
      final ClayThemeData a = ClayThemeData.light();
      final ClayThemeData b = a.copyWith(depth: 10);
      expect(b.depth, 10);
      expect(b.primary, a.primary);
      expect(b, isNot(a));
      expect(b.copyWith(depth: a.depth), a);
      expect(b.copyWith(depth: a.depth).hashCode, a.hashCode);
    });

    test('fromSeed honours brightness and tints the surface', () {
      const Color seed = Color(0xFF7FD6B0);
      final ClayThemeData light = ClayThemeData.fromSeed(seed);
      final ClayThemeData dark = ClayThemeData.fromSeed(
        seed,
        brightness: Brightness.dark,
      );
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(
        light.surface.computeLuminance(),
        greaterThan(dark.surface.computeLuminance()),
      );
      expect(
        light.onSurface.computeLuminance(),
        lessThan(dark.onSurface.computeLuminance()),
      );
    });

    test('foregroundFor picks the matching "on" color', () {
      final ClayThemeData t = ClayThemeData.light();
      expect(t.foregroundFor(t.primary), t.onPrimary);
      expect(t.foregroundFor(t.secondary), t.onSecondary);
      expect(t.foregroundFor(t.surface), t.onSurface);
    });
  });

  testWidgets('ClayTheme.of falls back to the light theme', (
    WidgetTester tester,
  ) async {
    late ClayThemeData seen;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          seen = ClayTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(seen, ClayThemeData.light());
  });

  testWidgets('AnimatedClayTheme interpolates to a new theme', (
    WidgetTester tester,
  ) async {
    late ClayThemeData seen;
    Widget build(ClayThemeData data) => AnimatedClayTheme(
      data: data,
      duration: const Duration(milliseconds: 200),
      curve: Curves.linear,
      child: Builder(
        builder: (BuildContext context) {
          seen = ClayTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    final ClayThemeData light = ClayThemeData.light();
    final ClayThemeData dark = ClayThemeData.dark();
    await tester.pumpWidget(build(light));
    await tester.pumpWidget(build(dark));
    await tester.pump(const Duration(milliseconds: 100));
    expect(seen.surface, Color.lerp(light.surface, dark.surface, 0.5));
    await tester.pumpAndSettle();
    expect(seen, dark);
  });

  testWidgets('durationOf is zero when animations are disabled', (
    WidgetTester tester,
  ) async {
    late Duration d;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (BuildContext context) {
            d = ClayTheme.durationOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(d, Duration.zero);
  });

  group('ClayDecoration', () {
    const ClayDecoration raised = ClayDecoration(
      color: Color(0xFFF1ECE7),
      highlight: Color(0xFFFFFFFF),
      shade: Color(0xFFC9BFB6),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );

    test('lerps depth through zero from raised to debossed', () {
      final ClayDecoration pressed = raised.copyWith(depth: -1);
      expect(ClayDecoration.lerp(raised, pressed, 0.5)!.depth, 0);
      expect(raised.lerpTo(pressed, 0.25)!.depth, 0.5);
      expect(ClayDecoration.lerp(null, raised, 0.5)!.depth, 0.5);
    });

    test('hit tests the circle shape, not its bounding box', () {
      final ClayDecoration circle = raised.copyWith(shape: BoxShape.circle);
      const Size size = Size(40, 40);
      expect(circle.hitTest(size, const Offset(20, 20)), isTrue);
      expect(circle.hitTest(size, const Offset(1, 1)), isFalse);
      expect(raised.hitTest(size, const Offset(1, 1)), isFalse);
      expect(raised.hitTest(size, const Offset(6, 6)), isTrue);
    });

    testWidgets('paints at every depth without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        clayHost(
          Wrap(
            children: <Widget>[
              for (final double d in <double>[-1.5, -1, -0.3, 0, 0.3, 1, 2])
                DecoratedBox(
                  decoration: raised.copyWith(
                    depth: d,
                    outline: const Color(0xFF8C7BE0),
                  ),
                  child: const SizedBox(width: 40, height: 40),
                ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
