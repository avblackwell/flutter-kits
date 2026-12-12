import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Skeuomorphic', SkeuoKit.saddle());
  expectSkinCoversEveryPart('Skeuomorphic ebony', SkeuoKit.ebony());

  test('maps the skeuomorphic palette onto the shared tokens', () {
    final KitThemeData theme = SkeuoKit.saddle();
    const SkeuoThemeData palette = SkeuoThemeData.saddle();
    expect(theme.name, 'Skeuomorphic');
    expect(theme.colors.background, palette.desk);
    expect(theme.colors.card, palette.leather);
    expect(theme.colors.foreground, palette.engraving);
    expect(theme.colors.primary, palette.brassLight);
    expect(theme.colors.ring, palette.focus);
    expect(theme.skin, const SkeuoSkin(palette));
    expect(SkeuoKit.saddle(), SkeuoKit.saddle());
    expect(SkeuoKit.ebony().name, 'Skeuomorphic ebony');
    expect(SkeuoKit.ebony(), isNot(SkeuoKit.saddle()));
  });

  test('a derived palette carries over to the shared theme', () {
    final SkeuoThemeData oxblood = const SkeuoThemeData.saddle().copyWith(
      leather: const Color(0xFF6B1E24),
    );
    final KitThemeData theme = SkeuoKit.fromPalette(oxblood);
    expect(theme.colors.card, const Color(0xFF6B1E24));
    expect(theme.skin, SkeuoSkin(oxblood));
  });

  test('text on every surface is opaque enough to read', () {
    for (final KitThemeData theme in <KitThemeData>[
      SkeuoKit.saddle(),
      SkeuoKit.ebony(),
    ]) {
      for (final KitPart part in KitPart.values) {
        final Color fg = theme.skin.foreground(theme, KitSurfaceSpec(part));
        expect(fg.a, greaterThan(0.9), reason: '${theme.name} $part');
      }
    }
  });
}
