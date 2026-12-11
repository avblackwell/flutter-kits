import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_kit_clay_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final Size size in <Size>[
    const Size(390, 844),
    const Size(900, 1200),
    const Size(1440, 1000),
  ]) {
    testWidgets('gallery lays out without overflow at $size', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ClayGalleryApp());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('Soft Clay'), findsOneWidget);
    });
  }

  testWidgets('dark mode and palette switches re-theme the gallery', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(const ClayGalleryApp());
    ClayThemeData theme() =>
        ClayTheme.of(tester.element(find.text('Soft Clay')));
    expect(theme().brightness, Brightness.light);

    await tester.tap(find.bySemanticsLabel('Switch to dark mode'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(theme().brightness, Brightness.dark);

    await tester.tap(find.text('Mint'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(theme(), GalleryPalette.mint.theme(Brightness.dark));
    semantics.dispose();
  });
}
