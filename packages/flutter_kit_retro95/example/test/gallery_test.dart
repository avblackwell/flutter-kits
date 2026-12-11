import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro95_gallery/src/desktop.dart';

void main() {
  Future<void> pumpGallery(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalleryApp());
    await tester.pump();
  }

  testWidgets('gallery opens with all three windows', (
    WidgetTester tester,
  ) async {
    await pumpGallery(tester);
    expect(find.byType(Retro95Window), findsNWidgets(3));
    expect(find.byType(Retro95Taskbar), findsOneWidget);
  });

  testWidgets('closing a window removes it and its task button', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpGallery(tester);
    final Finder close = find.bySemanticsLabel('Close');
    expect(close, findsNWidgets(3));
    await tester.tap(close.first);
    await tester.pump();
    handle.dispose();
    expect(find.byType(Retro95Window), findsNWidgets(2));
    expect(find.byType(Retro95TaskButton), findsNWidgets(2));
  });

  testWidgets('gallery meets tap-target labelling guidelines', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpGallery(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
