import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glossy_gallery/main.dart';

void main() {
  testWidgets('gallery builds and switches to dark mode', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GlossyGalleryApp());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Glossy Kit Gallery'), findsOneWidget);
    expect(find.byType(GlossyButton), findsWidgets);

    await tester.tap(find.text('Dark mode'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final context = tester.element(find.byType(GalleryPage));
    expect(GlossyTheme.of(context).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
