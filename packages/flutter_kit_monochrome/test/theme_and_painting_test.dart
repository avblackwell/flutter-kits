import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('MonoThemeData', () {
    test('equality, copyWith and hashCode', () {
      const MonoThemeData a = MonoThemeData();
      expect(a, const MonoThemeData());
      expect(a.hashCode, const MonoThemeData().hashCode);
      final MonoThemeData b = a.copyWith(pixel: 2);
      expect(b, isNot(a));
      expect(b.pixel, 2);
      expect(b.ink, a.ink);
    });

    test('inverted swaps ink and paper', () {
      const MonoThemeData a = MonoThemeData();
      const MonoThemeData b = MonoThemeData.inverted();
      expect(b.ink, a.paper);
      expect(b.paper, a.ink);
    });

    test(
      'lerp interpolates continuous values and switches discrete ones at 0.5',
      () {
        const MonoThemeData a = MonoThemeData(
          pixel: 1,
          desktopPattern: MonoPattern.gray50,
        );
        const MonoThemeData b = MonoThemeData(
          pixel: 3,
          desktopPattern: MonoPattern.brick,
        );
        expect(MonoThemeData.lerp(a, b, 0.5).pixel, 2);
        expect(
          MonoThemeData.lerp(a, b, 0.4).desktopPattern,
          MonoPattern.gray50,
        );
        expect(MonoThemeData.lerp(a, b, 0.6).desktopPattern, MonoPattern.brick);
      },
    );

    testWidgets(
      'MonoTheme.of falls back to defaults and reads the nearest theme',
      (WidgetTester tester) async {
        late MonoThemeData seen;
        await tester.pumpWidget(
          Builder(
            builder: (BuildContext c) {
              seen = MonoTheme.of(c);
              return const SizedBox();
            },
          ),
        );
        expect(seen, const MonoThemeData());

        await tester.pumpWidget(
          MonoTheme(
            data: const MonoThemeData(pixel: 2),
            child: Builder(
              builder: (BuildContext c) {
                seen = MonoTheme.of(c);
                return const SizedBox();
              },
            ),
          ),
        );
        expect(seen.pixel, 2);
      },
    );
  });

  group('MonoPattern', () {
    int count(MonoPattern p) {
      int n = 0;
      for (int y = 0; y < 8; y++) {
        for (int x = 0; x < 8; x++) {
          if (p.isInked(x, y)) {
            n++;
          }
        }
      }
      return n;
    }

    test('gray levels have the expected ink coverage', () {
      expect(count(MonoPattern.white), 0);
      expect(count(MonoPattern.gray12), 8);
      expect(count(MonoPattern.gray25), 16);
      expect(count(MonoPattern.gray50), 32);
      expect(count(MonoPattern.gray75), 48);
      expect(count(MonoPattern.black), 64);
      expect(count(MonoPattern.pinstripe), 32);
    });

    test('patterns tile every 8 pixels', () {
      for (final MonoPattern p in MonoPattern.values) {
        expect(p.isInked(3, 5), p.isInked(11, 13), reason: p.name);
      }
    });
  });

  test('every icon bitmap is rectangular and uses only known characters', () {
    for (final MapEntry<String, MonoBitmap> e in MonoIcons.all.entries) {
      for (final String row in e.value.rows) {
        expect(row.length, e.value.width, reason: e.key);
        expect(RegExp(r'^[#. ]*$').hasMatch(row), isTrue, reason: e.key);
      }
    }
  });

  testWidgets('pattern boxes, icons and dividers paint without errors', (
    WidgetTester tester,
  ) async {
    await pumpMono(
      tester,
      Column(
        children: <Widget>[
          for (final MonoPattern p in MonoPattern.values)
            SizedBox(width: 40, height: 10, child: MonoPatternBox(pattern: p)),
          for (final MonoBitmap b in MonoIcons.all.values) MonoIcon(b),
          const SizedBox(width: 100, child: MonoDivider(dotted: true)),
          const MonoGroupBox(label: 'Group', child: Text('inside')),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('inside'), findsOneWidget);
  });
}
