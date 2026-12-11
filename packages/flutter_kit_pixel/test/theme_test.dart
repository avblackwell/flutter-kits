import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  group('PixelThemeData', () {
    test('presets differ in brightness and use the bundled font', () {
      final PixelThemeData dusk = PixelThemeData.dusk();
      final PixelThemeData day = PixelThemeData.daybreak();
      expect(dusk.brightness, Brightness.dark);
      expect(day.brightness, Brightness.light);
      expect(
        dusk.bodyStyle.fontFamily,
        'packages/flutter_kit_pixel/PixelKitMono',
      );
    });

    test('copyWith replaces only given fields and keeps equality', () {
      final PixelThemeData base = PixelThemeData.dusk();
      expect(base.copyWith(), base);
      expect(base.copyWith().hashCode, base.hashCode);
      final PixelThemeData changed = base.copyWith(
        primary: const Color(0xFF123456),
        pixelSize: 5,
      );
      expect(changed.primary, const Color(0xFF123456));
      expect(changed.pixelSize, 5);
      expect(changed.surface, base.surface);
      expect(changed, isNot(base));
    });

    test('lerp interpolates colors and sizes', () {
      final PixelThemeData a = PixelThemeData.dusk(pixelSize: 2);
      final PixelThemeData b = PixelThemeData.daybreak(pixelSize: 4);
      expect(PixelThemeData.lerp(a, b, 0), a);
      expect(PixelThemeData.lerp(a, b, 1), b);
      final PixelThemeData mid = PixelThemeData.lerp(a, b, 0.5);
      expect(mid.pixelSize, 3);
      expect(mid.surface, Color.lerp(a.surface, b.surface, 0.5));
    });

    test('px multiplies by pixel size', () {
      expect(PixelThemeData.dusk(pixelSize: 4).px(3), 12);
    });
  });

  testWidgets('PixelTheme.of falls back to dusk without an ancestor', (
    WidgetTester tester,
  ) async {
    late PixelThemeData found;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          found = PixelTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(found, PixelThemeData.dusk());
    expect(PixelTheme.maybeOf(tester.element(find.byType(SizedBox))), isNull);
  });

  testWidgets('PixelTheme provides data and a default text style', (
    WidgetTester tester,
  ) async {
    final PixelThemeData theme = PixelThemeData.daybreak(pixelSize: 2);
    await tester.pumpWidget(pixelApp(const Text('hi'), theme: theme));
    final BuildContext context = tester.element(find.text('hi'));
    expect(PixelTheme.of(context), theme);
    expect(DefaultTextStyle.of(context).style.color, theme.bodyStyle.color);
  });

  testWidgets('AnimatedPixelTheme animates to the new theme', (
    WidgetTester tester,
  ) async {
    final PixelThemeData a = PixelThemeData.dusk();
    final PixelThemeData b = PixelThemeData.daybreak();
    Widget build(PixelThemeData t) => Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedPixelTheme(
        data: t,
        duration: const Duration(milliseconds: 100),
        child: const Text('x'),
      ),
    );
    await tester.pumpWidget(build(a));
    await tester.pumpWidget(build(b));
    await tester.pump(const Duration(milliseconds: 50));
    final PixelThemeData midway = PixelTheme.of(tester.element(find.text('x')));
    expect(midway, isNot(a));
    expect(midway, isNot(b));
    await tester.pumpAndSettle();
    expect(PixelTheme.of(tester.element(find.text('x'))), b);
  });

  test('PixelDecoration lerp and equality', () {
    final PixelThemeData t = PixelThemeData.dusk();
    final PixelDecoration a = PixelDecoration.fromTheme(t);
    final PixelDecoration b = PixelDecoration.fromTheme(
      t,
      bevel: PixelBevel.sunken,
    );
    expect(a, PixelDecoration.fromTheme(t));
    expect(a.padding, EdgeInsets.all(t.pixelSize * 2));
    expect(PixelDecoration.lerp(a, b, 1).bevel, PixelBevel.sunken);
    expect(b.dropShadow, isNull);
  });

  test('PixelIconData mirrors and rotates', () {
    const PixelIconData data = PixelIconData(<String>['#.', '..']);
    expect(data.mirrored().rows, <String>['.#', '..']);
    expect(data.rotated().rows, <String>['.#', '..']);
    expect(PixelIcons.arrowLeft.rows.first, '....#...');
    for (final PixelIconData icon in <PixelIconData>[
      PixelIcons.heart,
      PixelIcons.coin,
      PixelIcons.arrowUp,
      PixelIcons.arrowDown,
    ]) {
      expect(icon.rows.every((String r) => r.length == icon.width), isTrue);
    }
  });
}
