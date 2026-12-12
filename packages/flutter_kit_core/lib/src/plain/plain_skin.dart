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
    KitPart.checkbox ||
    KitPart.menuItem ||
    KitPart.spinnerButton ||
    KitPart.scrollbarButton ||
    KitPart.toolbarButton ||
    KitPart.listItem ||
    KitPart.menubarItem ||
    KitPart.kbd => 4,
    KitPart.table || KitPart.toast => 8,
    KitPart.sheet ||
    KitPart.sidebar ||
    KitPart.toolbar ||
    KitPart.statusBar ||
    KitPart.statusField ||
    KitPart.calendarRange ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.page => 0,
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
    KitPart.progressIndicator ||
    KitPart.sheetHandle ||
    KitPart.scrollbarThumb => const StadiumBorder(),
    KitPart.carouselIndicator => const CircleBorder(),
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
      KitPart.link ||
      KitPart.scrollbarTrack ||
      KitPart.accordionTrigger => const SizedBox.shrink(),
      KitPart.menubar => _box(theme, p, fill: c.background, border: c.border),
      KitPart.menubarItem || KitPart.navItem => _box(
        theme,
        p,
        fill: hovered || pressed || selected ? c.accent : null,
      ),
      KitPart.sheet => _box(
        theme,
        p,
        fill: c.background,
        border: c.border,
        shadows: floating,
      ),
      KitPart.sheetHandle => _box(theme, p, fill: c.muted),
      KitPart.toast => _box(
        theme,
        p,
        fill: error ? c.destructive : c.popover,
        border: error ? c.destructive : c.border,
        shadows: floating,
      ),
      KitPart.sidebar => _box(
        theme,
        p,
        fill: Color.alphaBlend(c.muted.withValues(alpha: 0.5), c.background),
        border: c.border,
      ),
      KitPart.table => _box(theme, p, border: c.border),
      KitPart.tableHeader => _bottomLine(c.border),
      KitPart.tableRow => _bottomLine(
        c.border,
        fill: selected
            ? c.muted
            : (hovered ? c.muted.withValues(alpha: 0.5) : null),
      ),
      KitPart.spinnerButton || KitPart.scrollbarButton => _box(
        theme,
        p,
        fill: pressed ? c.muted : (hovered ? c.accent : null),
      ),
      KitPart.toolbar => _bottomLine(c.border, fill: c.background),
      KitPart.toolbarButton => _box(
        theme,
        p,
        fill: selected || pressed ? c.accent : (hovered ? c.muted : null),
        border: selected ? c.input : null,
      ),
      KitPart.statusBar => DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.muted.withValues(alpha: 0.5), c.background),
          border: Border(top: BorderSide(color: c.border)),
        ),
      ),
      KitPart.statusField => const SizedBox.shrink(),
      KitPart.tableColumnHeader => DecoratedBox(
        decoration: BoxDecoration(
          color: hovered || pressed
              ? c.muted
              : (selected ? c.muted.withValues(alpha: 0.5) : null),
          border: Border(
            bottom: BorderSide(color: c.border),
            right: BorderSide(color: c.border),
          ),
        ),
      ),
      KitPart.listItem => _box(
        theme,
        p,
        fill: selected
            ? c.selection
            : (hovered ? c.muted.withValues(alpha: 0.6) : null),
      ),
      KitPart.calendarDay => _box(
        theme,
        p,
        fill: selected ? c.primary : (hovered ? c.accent : null),
      ),
      KitPart.calendarToday => _box(
        theme,
        p,
        fill: selected ? c.primary : c.accent,
      ),
      KitPart.calendarRange => ColoredBox(color: c.accent),
      KitPart.carouselIndicator => _box(
        theme,
        p,
        fill: selected ? c.primary : c.input,
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hovered || pressed || spec.has(WidgetState.focused)
              ? c.ring
              : c.border,
        ),
      ),
      KitPart.scrollbarThumb => Padding(
        padding: const EdgeInsets.all(2),
        child: _box(
          theme,
          p,
          fill: hovered || pressed ? c.mutedForeground : c.input,
        ),
      ),
      KitPart.kbd => _box(theme, p, fill: c.muted, border: c.border),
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
      KitPart.menuItem =>
        spec.has(WidgetState.error)
            ? c.destructive
            : (hovered ? c.accentForeground : c.popoverForeground),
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
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableRow ||
      KitPart.listItem ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton ||
      KitPart.toolbar ||
      KitPart.toolbarButton ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb => c.foreground,
      KitPart.link => c.primary,
      KitPart.menubarItem || KitPart.navItem =>
        hovered || selected ? c.accentForeground : c.foreground,
      KitPart.toast =>
        spec.has(WidgetState.error)
            ? c.destructiveForeground
            : c.popoverForeground,
      KitPart.tableHeader ||
      KitPart.kbd ||
      KitPart.statusBar ||
      KitPart.statusField => c.mutedForeground,
      KitPart.tableColumnHeader =>
        selected || hovered ? c.foreground : c.mutedForeground,
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? c.primaryForeground : c.foreground,
    };
    if (!spec.has(WidgetState.disabled)) return color;
    // The fill of a disabled filled button is already faded to half; fading
    // its light text too would make it unreadable.
    if (color == c.primaryForeground || color == c.destructiveForeground) {
      return color;
    }
    return color.withValues(alpha: color.a * 0.5);
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Rows and header cells sit edge to edge, so their ring goes inside.
    final double gap =
        part == KitPart.listItem || part == KitPart.tableColumnHeader ? -2 : 3;
    final ShapeBorder base = shape(theme, part);
    final ShapeBorder ring = switch (base) {
      RoundedRectangleBorder(:final BorderRadiusGeometry borderRadius) =>
        RoundedRectangleBorder(
          borderRadius: gap > 0
              ? borderRadius.add(BorderRadius.circular(gap))
              : borderRadius,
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

  Widget _bottomLine(Color line, {Color? fill}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border(bottom: BorderSide(color: line)),
    ),
  );

  @override
  Color barrier(KitThemeData theme) => const Color(0x80000000);

  @override
  double get glyphStrokeWidth => 1.75;

  @override
  bool operator ==(Object other) => other is PlainSkin;

  @override
  int get hashCode => (PlainSkin).hashCode;
}

/// Paints a one-pixel line through the middle of the box, along its longer
/// side. Skins use it for resize handles.
class KitCenterLinePainter extends CustomPainter {
  /// Creates a center line in [color], [thickness] pixels wide.
  const KitCenterLinePainter(this.color, {this.thickness = 1});

  /// The line color.
  final Color color;

  /// The line thickness.
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    if (size.height >= size.width) {
      canvas.drawRect(
        Rect.fromLTWH((size.width - thickness) / 2, 0, thickness, size.height),
        paint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, (size.height - thickness) / 2, size.width, thickness),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(KitCenterLinePainter old) =>
      old.color != color || old.thickness != thickness;
}
