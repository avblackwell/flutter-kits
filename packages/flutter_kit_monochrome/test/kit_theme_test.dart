import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Monochrome', MonochromeKit.light());
  expectSkinCoversEveryPart('Monochrome dark', MonochromeKit.dark());
  expectSkinCoversEveryPart(
    'Monochrome chunky',
    MonochromeKit.fromPalette(const MonoThemeData(pixel: 2)),
  );

  test('maps ink and paper onto the shared tokens', () {
    final KitThemeData theme = MonochromeKit.light();
    const MonoThemeData palette = MonoThemeData();
    expect(theme.colors.background, palette.paper);
    expect(theme.colors.foreground, palette.ink);
    expect(theme.colors.primary, palette.ink);
    expect(theme.colors.primaryForeground, palette.paper);
    expect(theme.skin, const MonochromeSkin(palette));
    expect(MonochromeKit.light(), MonochromeKit.light());
    expect(theme.brightness, Brightness.light);
    expect(MonochromeKit.dark().brightness, Brightness.dark);
    expect(MonochromeKit.dark().name, 'Monochrome dark');
  });

  test('selected and pressed surfaces invert their text', () {
    final KitThemeData theme = MonochromeKit.light();
    const MonoThemeData palette = MonoThemeData();
    Color fg(KitPart part, Set<WidgetState> states) =>
        theme.skin.foreground(theme, KitSurfaceSpec(part, states: states));
    expect(fg(KitPart.menuItem, <WidgetState>{}), palette.ink);
    expect(
      fg(KitPart.menuItem, <WidgetState>{WidgetState.hovered}),
      palette.paper,
    );
    expect(fg(KitPart.tab, <WidgetState>{WidgetState.selected}), palette.paper);
    expect(
      fg(KitPart.buttonPrimary, <WidgetState>{WidgetState.pressed}),
      palette.paper,
    );
    // Destructive buttons are a double frame on paper until pressed.
    expect(fg(KitPart.buttonDestructive, <WidgetState>{}), palette.ink);
    expect(
      fg(KitPart.buttonDestructive, <WidgetState>{WidgetState.pressed}),
      palette.paper,
    );
    // Disabled surfaces are never inverted, so text stays on paper.
    expect(
      fg(KitPart.buttonDestructive, <WidgetState>{WidgetState.disabled}),
      theme.colors.mutedForeground,
    );
  });
}
