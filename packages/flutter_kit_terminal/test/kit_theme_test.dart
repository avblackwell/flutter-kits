import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Terminal', TerminalKit.green());
  expectSkinCoversEveryPart('Terminal amber', TerminalKit.amber());
  expectSkinCoversEveryPart('Terminal white', TerminalKit.white());
  expectSkinCoversEveryPart(
    'Terminal rounded heavy-glow',
    TerminalKit.fromTerminal(
      TerminalThemeData.fallback().copyWith(
        borderStyle: TerminalBorderStyle.rounded,
        glowRadius: 0,
      ),
    ),
  );

  test('maps the phosphor palette onto the shared tokens', () {
    final KitThemeData theme = TerminalKit.green();
    final TerminalThemeData t = TerminalThemeData.phosphor(
      TerminalPhosphor.green,
    );
    expect(theme.brightness, Brightness.dark);
    expect(theme.colors.background, t.background);
    expect(theme.colors.foreground, t.foreground);
    expect(theme.colors.primary, t.foreground);
    expect(theme.colors.primaryForeground, t.background);
    expect(theme.colors.destructive, t.error);
    expect(theme.skin, TerminalSkin(t));
    expect(TerminalKit.green(), TerminalKit.green());
    expect(TerminalKit.amber(), isNot(TerminalKit.green()));
  });

  test('highlighted controls use inverse video', () {
    final KitThemeData theme = TerminalKit.amber();
    final TerminalThemeData t = TerminalThemeData.phosphor(
      TerminalPhosphor.amber,
    );
    Color fg(KitPart part, [Set<WidgetState> states = const <WidgetState>{}]) =>
        theme.skin.foreground(theme, KitSurfaceSpec(part, states: states));
    expect(fg(KitPart.menuItem), t.foreground);
    expect(
      fg(KitPart.menuItem, <WidgetState>{WidgetState.hovered}),
      t.background,
    );
    expect(
      fg(KitPart.navItem, <WidgetState>{WidgetState.selected}),
      t.background,
    );
    expect(fg(KitPart.buttonPrimary), t.background);
  });
}
