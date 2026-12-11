import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_kit_monochrome_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'gallery builds, opens the About alert and toggles the inverted theme',
    (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      await tester.pump();
      expect(find.text('Controls'), findsWidgets);
      expect(find.text('Files'), findsWidgets);

      await tester.tap(find.text('View'));
      await tester.pump();
      await tester.tap(find.text('Inverted (white on black)'));
      await tester.pump();

      await tester.tap(
        find
            .descendant(
              of: find.byType(MonoMenuBar),
              matching: find.byType(MonoIcon),
            )
            .first,
      );
      await tester.pump();
      await tester.tap(find.text('About this kit…'));
      await tester.pump();
      expect(find.text('Monochrome Kit'), findsOneWidget);
      await tester.tap(find.text('OK').last);
      await tester.pump();
      expect(find.text('Monochrome Kit'), findsNothing);
      semantics.dispose();
    },
  );
}
