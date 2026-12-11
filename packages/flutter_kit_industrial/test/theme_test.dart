import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('lerp returns endpoints', () {
    final IndustrialThemeData a = IndustrialThemeData.dark();
    final IndustrialThemeData b = IndustrialThemeData.light();
    expect(IndustrialThemeData.lerp(a, b, 0), a);
    expect(IndustrialThemeData.lerp(a, b, 1), b);
    expect(
      IndustrialThemeData.lerp(a, b, 0.5).panel,
      Color.lerp(a.panel, b.panel, 0.5),
    );
  });

  test('copyWith replaces only given fields', () {
    final IndustrialThemeData a = IndustrialThemeData.dark();
    final IndustrialThemeData b = a.copyWith(
      alarm: const Color(0xFFFF00FF),
      radius: 8,
    );
    expect(b.alarm, const Color(0xFFFF00FF));
    expect(b.radius, 8);
    expect(b.panel, a.panel);
    expect(a.copyWith(), a);
  });

  test('severity and limit colors', () {
    final IndustrialThemeData t = IndustrialThemeData.dark();
    expect(t.severityColor(AlarmSeverity.warning), t.warning);
    expect(t.severityColor(AlarmSeverity.critical), t.alarm);
    expect(t.limitColor(LimitState.normal), isNull);
    expect(t.limitColor(LimitState.lowLow), t.alarm);
  });

  testWidgets('of() reads the nearest theme and falls back to dark', (
    WidgetTester tester,
  ) async {
    late IndustrialThemeData seen;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) {
          seen = IndustrialTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(seen.brightness, Brightness.dark);

    final IndustrialThemeData light = IndustrialThemeData.light();
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) {
            seen = IndustrialTheme.of(context);
            return const SizedBox();
          },
        ),
        theme: light,
      ),
    );
    expect(seen, light);
  });
}
