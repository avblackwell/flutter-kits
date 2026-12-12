import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Glossy', GlossyKit.light());
  expectSkinCoversEveryPart('Glossy dark', GlossyKit.dark());

  test('maps the glossy theme onto the shared tokens', () {
    final KitThemeData theme = GlossyKit.light();
    final GlossyThemeData glossy = GlossyThemeData.light();
    expect(theme.colors.primary, glossy.accent);
    expect(theme.colors.foreground, glossy.text);
    expect(theme.colors.background, glossy.background);
    expect(theme.brightness, Brightness.light);
    expect(GlossyKit.dark().brightness, Brightness.dark);
    expect(GlossyKit.light(), GlossyKit.light());
    expect(
      GlossyKit.light(accent: GlossyAccent.lime.color).colors.primary,
      GlossyAccent.lime.color,
    );
  });

  testWidgets('primary buttons are gel; menu bars are brushed metal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KitApp(
        theme: GlossyKit.light(),
        home: Column(
          children: <Widget>[
            KitButton(onPressed: () {}, label: 'Button'),
            const SizedBox(
              width: 200,
              height: 32,
              child: KitSurface(part: KitPart.menubar, child: SizedBox()),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(KitButton),
        matching: find.byType(GelSurface),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is CustomPaint && w.painter is BrushedMetalPainter,
      ),
      findsOneWidget,
    );
  });
}
