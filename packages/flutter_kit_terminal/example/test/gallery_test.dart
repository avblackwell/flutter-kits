import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';
import 'package:flutter_kit_terminal_example/main.dart';
import 'package:flutter_kit_terminal_example/sections.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpGallery(
    WidgetTester tester, {
    Size size = const Size(1280, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalleryApp());
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets(
    'every section builds with semantics on and labelled tap targets',
    (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpGallery(tester);
      for (final GallerySection section in gallerySections) {
        final Finder tile = find.widgetWithText(
          TerminalListTile,
          section.title,
        );
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: section.title);
        expect(find.text('[ ${section.title.toUpperCase()} ]'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      await unmount(tester);
      handle.dispose();
    },
  );

  testWidgets('F1 opens help, Escape closes it', (WidgetTester tester) async {
    await pumpGallery(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.f1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('[ HELP ]'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('[ HELP ]'), findsNothing);
    await unmount(tester);
  });

  testWidgets('narrow layout uses a dropdown for sections', (
    WidgetTester tester,
  ) async {
    await pumpGallery(tester, size: const Size(480, 900));
    expect(find.byType(TerminalDropdown<int>), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
