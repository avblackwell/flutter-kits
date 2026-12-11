import 'package:cyberpunk_gallery/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('gallery builds every tab without errors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CyberGalleryApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('BUTTONS'), findsOneWidget);

    await tester.tap(find.text('DATA'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PROGRESS'), findsOneWidget);

    await tester.tap(find.text('OVERLAYS'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('DIALOGS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
