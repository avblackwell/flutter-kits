import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_kit_industrial_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every gallery page builds in both themes without errors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp(simulate: false));
    await tester.pump(const Duration(milliseconds: 300));

    for (final bool light in <bool>[false, true]) {
      if (light) {
        await tester.tap(find.byType(RockerSwitch).first);
        await tester.pump(const Duration(milliseconds: 300));
      }
      for (final String tab in <String>[
        'INDICATORS',
        'CONTROLS',
        'DATA ENTRY',
        'GAUGES & TRENDS',
        'ALARMS',
        'WINDOWS & LISTS',
        'DASHBOARD',
      ]) {
        await tester.tap(find.text(tab));
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          tester.takeException(),
          isNull,
          reason: '$tab (${light ? 'light' : 'dark'})',
        );
      }
    }
  });
}
