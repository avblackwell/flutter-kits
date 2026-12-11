import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_gallery/kits.dart';
import 'package:flutter_kit_gallery/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..physicalSize = const Size(1000, 2400)
      ..devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  testWidgets('the kit select switches the whole app', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.pump();
    BuildContext ctx() => tester.element(find.text('Accept terms'));
    expect(KitTheme.of(ctx()).name, 'Retro95');

    await tester.tap(find.byKey(const ValueKey<String>('kit-select')));
    await tester.pump();
    await tester.tap(find.text(GalleryKit.glassDark.label).last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(KitTheme.of(ctx()).name, 'Glass dark');
  });

  testWidgets('dialog opens and closes under each kit', (
    WidgetTester tester,
  ) async {
    for (final GalleryKit kit in <GalleryKit>[
      GalleryKit.retro95,
      GalleryKit.glass,
    ]) {
      await tester.pumpWidget(GalleryApp(initialKit: kit));
      await tester.pump();
      await tester.tap(find.text('Open dialog'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Delete project?'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Delete project?'), findsNothing);
    }
  });

  testWidgets('meets tap target and labeling guidelines', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    for (final GalleryKit kit in <GalleryKit>[
      GalleryKit.retro95,
      GalleryKit.glass,
    ]) {
      await tester.pumpWidget(GalleryApp(initialKit: kit));
      await tester.pump();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });
}
