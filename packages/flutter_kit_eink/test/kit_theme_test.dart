import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('E-ink', EinkKit.day());
  expectSkinCoversEveryPart('E-ink night', EinkKit.night());

  test('maps the e-ink palette onto the shared tokens', () {
    final KitThemeData theme = EinkKit.day();
    final EinkThemeData palette = EinkThemeData.day();
    expect(theme.colors.background, palette.paper);
    expect(theme.colors.foreground, palette.ink);
    expect(theme.colors.primary, palette.ink);
    expect(theme.colors.mutedForeground, palette.faintInk);
    expect(theme.motion, KitMotion.none);
    expect(theme.skin, EinkSkin(palette));
    expect(theme.typography.fontFamily, 'packages/flutter_kit_eink/Literata');
    expect(EinkKit.day(), EinkKit.day());
    expect(theme.brightness, Brightness.light);
    expect(EinkKit.night().brightness, Brightness.dark);
  });

  test('pressed and selected controls invert', () {
    final KitThemeData theme = EinkKit.day();
    final EinkThemeData palette = EinkThemeData.day();
    Color fg(KitPart part, Set<WidgetState> states) =>
        theme.skin.foreground(theme, KitSurfaceSpec(part, states: states));
    expect(fg(KitPart.buttonPrimary, <WidgetState>{}), palette.paper);
    expect(
      fg(KitPart.buttonPrimary, <WidgetState>{WidgetState.pressed}),
      palette.ink,
    );
    expect(fg(KitPart.buttonOutline, <WidgetState>{}), palette.ink);
    expect(
      fg(KitPart.buttonOutline, <WidgetState>{WidgetState.pressed}),
      palette.paper,
    );
    expect(
      fg(KitPart.menuItem, <WidgetState>{WidgetState.hovered}),
      palette.paper,
    );
    expect(
      fg(KitPart.checkbox, <WidgetState>{WidgetState.selected}),
      palette.paper,
    );
    expect(
      fg(KitPart.checkbox, <WidgetState>{
        WidgetState.selected,
        WidgetState.disabled,
      }),
      palette.faintInk,
    );
  });
}
