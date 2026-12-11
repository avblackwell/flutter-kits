import 'package:eink_gallery/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('gallery builds every tab without errors', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const EinkGalleryApp());
    expect(find.text('The E-ink Kit'), findsOneWidget);
    expect(find.text('Buttons'.toUpperCase()), findsOneWidget);

    for (final tab in <String>['Inputs', 'Navigation', 'Reading', 'Controls']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('night palette toggles', (tester) async {
    await tester.pumpWidget(const EinkGalleryApp());
    final before = EinkTheme.of(tester.element(find.text('The E-ink Kit')));
    await tester.tap(find.bySemanticsLabel('Switch to night palette'));
    await tester.pump();
    final after = EinkTheme.of(tester.element(find.text('The E-ink Kit')));
    expect(after.paper, isNot(before.paper));
  });
}
