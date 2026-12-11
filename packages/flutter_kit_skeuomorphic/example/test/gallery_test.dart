import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphic_gallery/src/gallery_app.dart';

void main() {
  testWidgets('gallery renders every section and switches theme', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    await tester.pumpWidget(const SkeuoGalleryApp());
    await tester.pump(const Duration(seconds: 1));

    for (final String title in <String>[
      'SURFACES',
      'BUTTONS',
      'TEXT FIELDS',
      'CHECKBOXES & RADIOS',
      'TOGGLE SWITCHES & LAMPS',
      'FADERS & DIALS',
      'PROGRESS & GAUGES',
      'TABS',
      'MENUS & DROPDOWNS',
      'DIALOGS',
      'LISTS & SCROLLBARS',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.byType(SkeuoToggleSwitch).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final BuildContext context = tester.element(find.text('SURFACES'));
    expect(SkeuoTheme.of(context), const SkeuoThemeData.ebony());
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
