import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Retro95ThemeData', () {
    test('presets are value-equal', () {
      expect(Retro95ThemeData.classic(), Retro95ThemeData.classic());
      expect(
        Retro95ThemeData.classic().hashCode,
        Retro95ThemeData.classic().hashCode,
      );
      expect(
        Retro95ThemeData.classic(),
        isNot(Retro95ThemeData.highContrast()),
      );
    });

    test('copyWith replaces only the given fields', () {
      final Retro95ThemeData base = Retro95ThemeData.classic();
      final Retro95ThemeData pink = base.copyWith(
        desktop: const Color(0xFFFF00FF),
      );
      expect(pink.desktop, const Color(0xFFFF00FF));
      expect(pink.face, base.face);
      expect(pink.textStyle, base.textStyle);
    });

    test('lerp hits both ends', () {
      final Retro95ThemeData a = Retro95ThemeData.classic();
      final Retro95ThemeData b = Retro95ThemeData.highContrast();
      expect(a.lerp(b, 0).face, a.face);
      expect(a.lerp(b, 1).face, b.face);
      expect(a.lerp(b, 0.5).face, Color.lerp(a.face, b.face, 0.5));
    });
  });

  testWidgets('Retro95Theme.of falls back to classic', (
    WidgetTester tester,
  ) async {
    late Retro95ThemeData seen;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          seen = Retro95Theme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(seen, Retro95ThemeData.classic());
  });

  testWidgets('Retro95App provides and animates the theme', (
    WidgetTester tester,
  ) async {
    Retro95ThemeData? seen;
    final Widget probe = Builder(
      builder: (BuildContext context) {
        seen = Retro95Theme.of(context);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(host(probe));
    expect(seen!.face, Retro95ThemeData.classic().face);

    await tester.pumpWidget(
      host(probe, theme: Retro95ThemeData.highContrast()),
    );
    await tester.pumpAndSettle();
    expect(seen!.face, Retro95ThemeData.highContrast().face);
  });

  test('bevel border reports its width', () {
    expect(Retro95BevelBorder.widthOf(Retro95BevelStyle.raised), 2);
    expect(Retro95BevelBorder.widthOf(Retro95BevelStyle.sunkenThin), 1);
  });
}
