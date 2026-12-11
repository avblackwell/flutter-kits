import 'package:flutter/widgets.dart';

import '../theme/kit_part.dart';
import '../theme/kit_skin.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';

/// The neutral reference kit: flat fills, hairline borders, rounded corners.
///
/// It is the fallback when no theme is installed, and the simplest example
/// of a [KitSkin] to copy when writing a new kit.
abstract final class PlainKit {
  /// The light variant.
  static KitThemeData light() => const KitThemeData(
    name: 'Plain',
    brightness: Brightness.light,
    skin: PlainSkin(),
    colors: KitColors(
      background: Color(0xFFFFFFFF),
      foreground: Color(0xFF09090B),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF09090B),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF09090B),
      primary: Color(0xFF18181B),
      primaryForeground: Color(0xFFFAFAFA),
      secondary: Color(0xFFF4F4F5),
      secondaryForeground: Color(0xFF18181B),
      muted: Color(0xFFF4F4F5),
      mutedForeground: Color(0xFF71717A),
      accent: Color(0xFFF4F4F5),
      accentForeground: Color(0xFF18181B),
      destructive: Color(0xFFDC2626),
      destructiveForeground: Color(0xFFFAFAFA),
      border: Color(0xFFE4E4E7),
      input: Color(0xFFD4D4D8),
      ring: Color(0xFF71717A),
      selection: Color(0x4D3B82F6),
    ),
  );

  /// The dark variant.
  static KitThemeData dark() => const KitThemeData(
    name: 'Plain dark',
    brightness: Brightness.dark,
    skin: PlainSkin(),
    colors: KitColors(
      background: Color(0xFF09090B),
      foreground: Color(0xFFFAFAFA),
      card: Color(0xFF111113),
      cardForeground: Color(0xFFFAFAFA),
      popover: Color(0xFF111113),
      popoverForeground: Color(0xFFFAFAFA),
      primary: Color(0xFFFAFAFA),
      primaryForeground: Color(0xFF18181B),
      secondary: Color(0xFF27272A),
      secondaryForeground: Color(0xFFFAFAFA),
      muted: Color(0xFF27272A),
      mutedForeground: Color(0xFFA1A1AA),
      accent: Color(0xFF27272A),
      accentForeground: Color(0xFFFAFAFA),
      destructive: Color(0xFFDC2626),
      destructiveForeground: Color(0xFFFAFAFA),
      border: Color(0xFF27272A),
      input: Color(0xFF3F3F46),
      ring: Color(0xFFA1A1AA),
      selection: Color(0x663B82F6),
    ),
  );
}

/// The painter behind [PlainKit].
class PlainSkin extends KitSkin {
  /// Creates the plain skin.
  const PlainSkin();

  double _radius(KitPart part) => switch (part) {
    KitPart.card || KitPart.dialog => 12,
    KitPart.popover || KitPart.alert || KitPart.alertDestructive => 8,
    KitPart.tabList => 8,
    KitPart.checkbox || KitPart.menuItem => 4,
    _ => 6,
  };

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb => const CircleBorder(),
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.progressTrack ||
    KitPart.progressIndicator => const StadiumBorder(),
    _ => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius(part)),
    ),
  };

  Widget _box(
    KitThemeData theme,
    KitPart part, {
    Color? fill,
    Color? border,
    double borderWidth = 1,
    List<BoxShadow>? shadows,
  }) {
    final ShapeBorder base = shape(theme, part);
    final ShapeBorder outlined = switch (base) {
      final OutlinedBorder o when border != null => o.copyWith(
        side: BorderSide(color: border, width: borderWidth),
      ),
      _ => base,
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: outlined,
        shadows: shadows,
      ),
    );
  }

  static Color _hoverOver(Color base, Color tint) =>
      Color.alphaBlend(tint.withValues(alpha: 0.08), base);

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final KitColors c = theme.colors;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool error = spec.has(WidgetState.error);
    final Color hoverTint = theme.brightness == Brightness.light
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    Color active(Color base) =>
        hovered || pressed ? _hoverOver(base, hoverTint) : base;
    final List<BoxShadow> soft = <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: 0.08),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
    final List<BoxShadow> floating = <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: 0.14),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => ColoredBox(color: c.background),
      KitPart.card => _box(
        theme,
        p,
        fill: c.card,
        border: c.border,
        shadows: soft,
      ),
      KitPart.buttonPrimary => _box(theme, p, fill: active(c.primary)),
      KitPart.buttonSecondary => _box(theme, p, fill: active(c.secondary)),
      KitPart.buttonDestructive => _box(theme, p, fill: active(c.destructive)),
      KitPart.buttonOutline => _box(
        theme,
        p,
        fill: hovered || pressed ? c.accent : c.background,
        border: c.input,
      ),
      KitPart.buttonGhost => _box(
        theme,
        p,
        fill: hovered || pressed ? c.accent : null,
      ),
      KitPart.toggle => _box(
        theme,
        p,
        fill: selected ? c.accent : (hovered ? c.muted : null),
      ),
      KitPart.badgePrimary => _box(theme, p, fill: c.primary),
      KitPart.badgeSecondary => _box(theme, p, fill: c.secondary),
      KitPart.badgeOutline => _box(theme, p, border: c.border),
      KitPart.badgeDestructive => _box(theme, p, fill: c.destructive),
      KitPart.alert => _box(theme, p, fill: c.card, border: c.border),
      KitPart.alertDestructive => _box(
        theme,
        p,
        fill: c.card,
        border: c.destructive,
      ),
      KitPart.input => _box(
        theme,
        p,
        fill: c.background,
        border: error
            ? c.destructive
            : (spec.has(WidgetState.focused) ? c.ring : c.input),
      ),
      KitPart.checkbox => _box(
        theme,
        p,
        fill: selected ? c.primary : c.background,
        border: error ? c.destructive : c.primary,
      ),
      KitPart.radio => _box(theme, p, fill: c.background, border: c.primary),
      KitPart.switchTrack => _box(
        theme,
        p,
        fill: selected ? c.primary : c.input,
      ),
      KitPart.switchThumb => _box(theme, p, fill: c.background, shadows: soft),
      KitPart.sliderTrack => _box(theme, p, fill: c.secondary),
      KitPart.sliderRange => _box(theme, p, fill: c.primary),
      KitPart.sliderThumb => _box(
        theme,
        p,
        fill: c.background,
        border: c.primary,
        borderWidth: 2,
        shadows: soft,
      ),
      KitPart.progressTrack => _box(theme, p, fill: c.secondary),
      KitPart.progressIndicator => _box(theme, p, fill: c.primary),
      KitPart.separator => ColoredBox(color: c.border),
      KitPart.tabList => _box(theme, p, fill: c.muted),
      KitPart.tab => _box(
        theme,
        p,
        fill: selected ? c.background : null,
        shadows: selected ? soft : null,
      ),
      KitPart.tooltip => _box(theme, p, fill: c.primary),
      KitPart.popover => _box(
        theme,
        p,
        fill: c.popover,
        border: c.border,
        shadows: floating,
      ),
      KitPart.menuItem => _box(
        theme,
        p,
        fill: hovered || pressed ? c.accent : null,
      ),
      KitPart.dialog => _box(
        theme,
        p,
        fill: c.popover,
        border: c.border,
        shadows: floating,
      ),
      KitPart.dialogHeader => const SizedBox.shrink(),
      KitPart.avatar => _box(theme, p, fill: c.muted),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: _box(theme, p, fill: c.muted),
      ),
    };
    return spec.has(WidgetState.disabled)
        ? Opacity(opacity: 0.5, child: painted)
        : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final KitColors c = theme.colors;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool selected = spec.has(WidgetState.selected);
    final Color color = switch (spec.part) {
      KitPart.page => c.foreground,
      KitPart.card => c.cardForeground,
      KitPart.buttonPrimary ||
      KitPart.badgePrimary ||
      KitPart.tooltip ||
      KitPart.checkbox ||
      KitPart.switchTrack ||
      KitPart.switchThumb => c.primaryForeground,
      KitPart.buttonSecondary ||
      KitPart.badgeSecondary => c.secondaryForeground,
      KitPart.buttonDestructive ||
      KitPart.badgeDestructive => c.destructiveForeground,
      KitPart.buttonOutline ||
      KitPart.buttonGhost => hovered ? c.accentForeground : c.foreground,
      KitPart.toggle => selected ? c.accentForeground : c.mutedForeground,
      KitPart.menuItem => hovered ? c.accentForeground : c.popoverForeground,
      KitPart.tab => selected ? c.foreground : c.mutedForeground,
      KitPart.alertDestructive => c.destructive,
      KitPart.radio || KitPart.sliderThumb || KitPart.sliderRange => c.primary,
      KitPart.popover || KitPart.dialog => c.popoverForeground,
      KitPart.avatar => c.mutedForeground,
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.input ||
      KitPart.sliderTrack ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.dialogHeader ||
      KitPart.skeleton => c.foreground,
    };
    return spec.has(WidgetState.disabled)
        ? color.withValues(alpha: color.a * 0.5)
        : color;
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    const double gap = 3;
    final ShapeBorder base = shape(theme, part);
    final ShapeBorder ring = switch (base) {
      RoundedRectangleBorder(:final BorderRadiusGeometry borderRadius) =>
        RoundedRectangleBorder(
          borderRadius: borderRadius.add(BorderRadius.circular(gap)),
          side: BorderSide(color: theme.colors.ring, width: 2),
        ),
      final OutlinedBorder o => o.copyWith(
        side: BorderSide(color: theme.colors.ring, width: 2),
      ),
      _ => base,
    };
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          left: -gap,
          top: -gap,
          right: -gap,
          bottom: -gap,
          child: DecoratedBox(decoration: ShapeDecoration(shape: ring)),
        ),
      ],
    );
  }

  @override
  Color barrier(KitThemeData theme) => const Color(0x80000000);

  @override
  double get glyphStrokeWidth => 1.75;

  @override
  bool operator ==(Object other) => other is PlainSkin;

  @override
  int get hashCode => (PlainSkin).hashCode;
}
