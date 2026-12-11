import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Glass', GlassKit.light());
  expectSkinCoversEveryPart('Glass dark', GlassKit.dark());

  test('maps the glass theme onto the shared tokens', () {
    final KitThemeData theme = GlassKit.light();
    final GlassThemeData glass = GlassThemeData.light();
    expect(theme.colors.primary, glass.accentColor);
    expect(theme.colors.foreground, glass.foregroundColor);
    expect(theme.brightness, Brightness.light);
    expect(GlassKit.dark().brightness, Brightness.dark);
    expect(GlassKit.light(), GlassKit.light());
    expect(
      GlassKit.light(accentColor: const Color(0xFFFF0000)).colors.primary,
      const Color(0xFFFF0000),
    );
  });

  testWidgets('cards blur the backdrop; controls do not', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KitApp(
        theme: GlassKit.light(),
        home: Column(
          children: <Widget>[
            const KitCard(title: 'Card'),
            KitButton(onPressed: () {}, label: 'Button'),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(KitCard),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(KitButton),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );
  });
}
