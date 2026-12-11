import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';
import 'package:flutter_kit_pixel_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('gallery renders every section and switches palette', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const PixelGalleryApp());
    await tester.pump();

    for (final String title in <String>[
      'Buttons',
      'Text fields',
      'Toggles',
      'Sliders',
      'Bars and meters',
      'Tabs',
      'Menus',
      'Dialogs',
      'Lists',
      'Scrollbar',
      'Icons',
      'Extras',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }

    final BuildContext context = tester.element(find.byType(GalleryHome));
    expect(PixelTheme.of(context).brightness, Brightness.dark);
    await tester.tap(find.text('Daybreak palette'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      PixelTheme.of(tester.element(find.byType(GalleryHome))).brightness,
      Brightness.light,
    );
    expect(tester.takeException(), isNull);
  });
}
