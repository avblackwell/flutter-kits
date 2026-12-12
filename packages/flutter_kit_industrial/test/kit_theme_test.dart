import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Industrial', IndustrialKit.dark());
  expectSkinCoversEveryPart('Industrial light', IndustrialKit.light());

  test('maps the industrial palette onto the shared tokens', () {
    final KitThemeData theme = IndustrialKit.dark();
    final IndustrialThemeData palette = IndustrialThemeData.dark();
    expect(theme.name, 'Industrial');
    expect(theme.brightness, Brightness.dark);
    expect(theme.colors.background, palette.panel);
    expect(theme.colors.primary, palette.accent);
    expect(theme.colors.destructive, palette.alarm);
    expect(theme.colors.ring, palette.focus);
    expect(theme.skin, IndustrialSkin(palette));
    expect(IndustrialKit.dark(), IndustrialKit.dark());
    expect(IndustrialKit.light().brightness, Brightness.light);
    expect(IndustrialKit.light(), isNot(IndustrialKit.dark()));
  });

  test('foreground stays readable on filled parts', () {
    for (final KitThemeData theme in <KitThemeData>[
      IndustrialKit.dark(),
      IndustrialKit.light(),
    ]) {
      double contrast(Color a, Color b) {
        final double la = a.computeLuminance();
        final double lb = b.computeLuminance();
        return (la > lb ? la + 0.05 : lb + 0.05) /
            (la > lb ? lb + 0.05 : la + 0.05);
      }

      final KitColors c = theme.colors;
      expect(contrast(c.primary, c.primaryForeground), greaterThan(3));
      expect(contrast(c.destructive, c.destructiveForeground), greaterThan(3));
      expect(contrast(c.background, c.foreground), greaterThan(4.5));
      expect(contrast(c.background, c.mutedForeground), greaterThan(3));
    }
  });
}
