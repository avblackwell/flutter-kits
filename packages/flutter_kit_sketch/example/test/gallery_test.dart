import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_gallery/main.dart';

void main() {
  setUp(() {
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1200,
      4000,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        .resetPhysicalSize();
  });

  testWidgets('gallery builds every section and meets a11y guidelines', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(const SketchGalleryApp());
    await tester.pump(const Duration(milliseconds: 500));
    for (final String section in <String>[
      'Buttons',
      'Text fields',
      'Checkboxes, radios and switches',
      'Sliders and progress',
      'Tabs',
      'Menus and dropdowns',
      'Dialogs and windows',
      'Lists and scrollbars',
      'Chips, badges and avatars',
      'Icons',
      'Cards and annotations',
    ]) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('chalkboard switch changes the theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SketchGalleryApp());
    final BuildContext context = tester.element(find.text('Buttons'));
    expect(
      SketchTheme.of(context).paperColor,
      const SketchThemeData.paper().paperColor,
    );
    await tester.tap(find.text('Chalkboard'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      SketchTheme.of(tester.element(find.text('Buttons'))).paperColor,
      const SketchThemeData.chalkboard().paperColor,
    );
  });
}
