import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CyberThemeData', () {
    test('copyWith replaces only given fields', () {
      final CyberThemeData t = CyberThemeData.neon.copyWith(
        primary: const Color(0xFF123456),
      );
      expect(t.primary, const Color(0xFF123456));
      expect(t.secondary, CyberThemeData.neon.secondary);
      expect(t, isNot(CyberThemeData.neon));
    });

    test('equality and hashCode are value based', () {
      final CyberThemeData a = CyberThemeData.neon.copyWith();
      expect(a, CyberThemeData.neon);
      expect(a.hashCode, CyberThemeData.neon.hashCode);
    });

    test('lerp hits both ends', () {
      const CyberThemeData a = CyberThemeData.neon;
      const CyberThemeData b = CyberThemeData.acid;
      expect(CyberThemeData.lerp(a, b, 0).primary, a.primary);
      expect(CyberThemeData.lerp(a, b, 1).primary, b.primary);
      expect(
        CyberThemeData.lerp(a, b, 0.5).cutSize,
        (a.cutSize + b.cutSize) / 2,
      );
    });

    test('glow is empty when disabled', () {
      final CyberThemeData t = CyberThemeData.neon.copyWith(glowBlur: 0);
      expect(t.glow(t.primary), isEmpty);
      expect(CyberThemeData.neon.glow(t.primary), hasLength(1));
    });

    test('CyberTone resolves to theme colors', () {
      const CyberThemeData t = CyberThemeData.neon;
      expect(CyberTone.danger.resolve(t), t.danger);
      expect(CyberTone.accent.resolve(t), t.accent);
    });
  });

  testWidgets('CyberTheme.of falls back to neon without a CyberTheme', (
    WidgetTester tester,
  ) async {
    late CyberThemeData seen;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          seen = CyberTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(seen, CyberThemeData.neon);
  });

  testWidgets('CyberTheme provides data to descendants', (
    WidgetTester tester,
  ) async {
    late CyberThemeData seen;
    await tester.pumpWidget(
      CyberTheme(
        data: CyberThemeData.acid,
        child: Builder(
          builder: (BuildContext context) {
            seen = CyberTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, CyberThemeData.acid);
  });

  group('ChamferBorder', () {
    test('cuts the requested corners', () {
      const ChamferBorder border = ChamferBorder(
        cut: 10,
        corners: ChamferCorners.diagonal,
      );
      final Path p = border.getOuterPath(const Rect.fromLTWH(0, 0, 100, 50));
      expect(p.contains(const Offset(1, 1)), isFalse); // top-left cut
      expect(p.contains(const Offset(98, 2)), isTrue); // top-right square
      expect(p.contains(const Offset(99, 49)), isFalse); // bottom-right cut
    });

    test('mirrors corners in RTL', () {
      const ChamferBorder border = ChamferBorder(
        cut: 10,
        corners: ChamferCorners.topRightOnly,
      );
      final Path p = border.getOuterPath(
        const Rect.fromLTWH(0, 0, 100, 50),
        textDirection: TextDirection.rtl,
      );
      expect(p.contains(const Offset(1, 1)), isFalse);
      expect(p.contains(const Offset(98, 2)), isTrue);
    });

    test('lerps between chamfer borders', () {
      const ChamferBorder a = ChamferBorder(cut: 0);
      const ChamferBorder b = ChamferBorder(cut: 20);
      final ShapeBorder? mid = ShapeBorder.lerp(a, b, 0.5);
      expect(mid, isA<ChamferBorder>());
      expect((mid! as ChamferBorder).cut, 10);
    });
  });
}
