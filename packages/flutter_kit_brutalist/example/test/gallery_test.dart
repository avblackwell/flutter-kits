import 'package:brutalist_gallery/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('gallery builds and switches to the dark theme', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 3400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BrutalistGalleryApp());
    expect(find.text('BRUTALIST KIT'), findsOneWidget);
    expect(find.byType(BrutalCard), findsNWidgets(13));

    await tester.tap(find.bySemanticsLabel('Dark theme'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final BuildContext context = tester.element(find.byType(BrutalTopBar));
    expect(BrutalistTheme.of(context), BrutalistThemeData.dark());
  });

  testWidgets('the delete dialog reports the answer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 3400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BrutalistGalleryApp());
    await tester.tap(find.text('Confirm delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Keep'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Result: Kept'), findsOneWidget);
  });
}
