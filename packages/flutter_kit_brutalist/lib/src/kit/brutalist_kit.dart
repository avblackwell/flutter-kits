import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/brutal_box.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// The neo-brutalist look for the shared `Kit*` widgets in
/// `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: BrutalistKit.light(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: thick ink outlines, hard unblurred offset shadows and loud flat
/// fills. Hover pushes a control's shadow further out and a press flattens
/// it, so nothing but paint changes.
abstract final class BrutalistKit {
  /// Black ink on warm off-white paper.
  ///
  /// A [radius] such as 8 gives the softer "neo" variant.
  static KitThemeData light({
    String? fontFamily = BrutalistThemeData.bundledFontFamily,
    double radius = 0,
  }) => fromBrutalist(
    BrutalistThemeData.light(fontFamily: fontFamily, radius: radius),
  );

  /// Near-white ink on charcoal paper. Tones stay loud with black text.
  static KitThemeData dark({
    String? fontFamily = BrutalistThemeData.bundledFontFamily,
    double radius = 0,
  }) => fromBrutalist(
    BrutalistThemeData.dark(fontFamily: fontFamily, radius: radius),
  );

  /// Builds a kit theme from any [BrutalistThemeData].
  static KitThemeData fromBrutalist(BrutalistThemeData b) {
    final BrutalistColors c = b.colors;
    final bool dark = c.paper.computeLuminance() < 0.2;
    final Duration d = b.motionDuration;
    return KitThemeData(
      name: dark ? 'Brutalist dark' : 'Brutalist',
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: BrutalistSkin(b),
      motion: KitMotion(
        fast: d,
        normal: d * 2,
        slow: d * 3,
        curve: Curves.easeOut,
      ),
      typography: KitTypography(
        fontFamily: b.textStyles.body.fontFamily,
        regular: FontWeight.w500,
        medium: FontWeight.w800,
        strong: FontWeight.w900,
      ),
      colors: KitColors(
        background: c.paper,
        foreground: c.ink,
        card: c.surface,
        cardForeground: c.ink,
        popover: c.surface,
        popoverForeground: c.ink,
        primary: c.primary,
        primaryForeground: c.onTone,
        secondary: c.secondary,
        secondaryForeground: c.onTone,
        muted: c.muted,
        mutedForeground: Color.lerp(c.ink, c.paper, 0.35)!,
        accent: c.accent,
        accentForeground: c.onTone,
        destructive: c.danger,
        destructiveForeground: c.onTone,
        border: c.ink,
        input: c.ink,
        ring: c.focus,
        selection: c.accent.withValues(alpha: 0.45),
      ),
    );
  }
}

/// How far a part's hard shadow sticks out, as in [BrutalDepth]. Hover
/// pushes it further out, a press flattens it; the box never moves.
enum _Depth { flat, raised, lifted }

/// The painter behind [BrutalistKit], drawn with the kit's own tokens.
class BrutalistSkin extends KitSkin {
  /// Creates the skin for a brutalist theme.
  const BrutalistSkin(this.brutal);

  /// The palette, outline width, radius and shadow the parts are drawn with.
  final BrutalistThemeData brutal;

  BrutalistColors get _c => brutal.colors;

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio => const CircleBorder(),
    _ => RoundedRectangleBorder(borderRadius: brutal.borderRadius),
  };

  /// The resting depth for a pressable part in [spec]'s states, as
  /// `BrutalPressable.depthFor` picks it.
  _Depth _pressable(KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled) || spec.has(WidgetState.pressed)) {
      return _Depth.flat;
    }
    return spec.has(WidgetState.hovered) ? _Depth.lifted : _Depth.raised;
  }

  /// A flat color block with an ink outline and a hard offset shadow.
  Widget _slab(
    BuildContext context,
    KitThemeData theme,
    KitPart part, {
    Color? fill,
    _Depth depth = _Depth.raised,
    double shadowScale = 1,
    double? borderWidth,
    bool outlined = true,
  }) {
    final double lift = brutal.hoverLift * shadowScale;
    final Offset shadow = switch (depth) {
      _Depth.flat => Offset.zero,
      _Depth.raised => brutal.shadowOffset * shadowScale,
      _Depth.lifted => brutal.shadowOffset * shadowScale + Offset(lift, lift),
    };
    final ShapeBorder base = shape(theme, part);
    final BorderSide side = outlined
        ? BorderSide(color: _c.ink, width: borderWidth ?? brutal.borderWidth)
        : BorderSide.none;
    final ShapeBorder outline = switch (base) {
      final OutlinedBorder o => o.copyWith(side: side),
      _ => base,
    };
    final KitMotion motion = theme.motion.resolve(context);
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(end: shadow),
      duration: motion.fast,
      curve: motion.curve,
      builder: (BuildContext context, Offset now, Widget? _) => DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: outline,
          shadows: brutal.shadow(now),
        ),
      ),
    );
  }

  /// A fill with an ink line along one edge only.
  Widget _edge(Color? fill, {double? width, bool top = false}) {
    final BorderSide side = BorderSide(
      color: _c.ink,
      width: width ?? brutal.borderWidth,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        border: top ? Border(top: side) : Border(bottom: side),
      ),
    );
  }

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final bool focused = spec.has(WidgetState.focused);
    final bool hot = hovered || pressed;
    final _Depth press = _pressable(spec);
    final KitPart p = spec.part;

    Widget slab({
      Color? fill,
      _Depth depth = _Depth.raised,
      double scale = 1,
      double? border,
      bool outlined = true,
    }) => _slab(
      context,
      theme,
      p,
      fill: fill,
      depth: depth,
      shadowScale: scale,
      borderWidth: border,
      outlined: outlined,
    );

    // A pressable tone block: muted and flat while disabled.
    Widget button(Color tone, {double scale = 1}) =>
        slab(fill: disabled ? _c.muted : tone, depth: press, scale: scale);

    Color tinted(Color tone) =>
        Color.alphaBlend(tone.withValues(alpha: 0.12), _c.surface);

    final Color fieldFill = disabled
        ? _c.muted
        : (error ? tinted(_c.danger) : _c.surface);

    return switch (p) {
      KitPart.page => ColoredBox(color: _c.paper),
      KitPart.card || KitPart.popover => slab(fill: _c.surface),
      KitPart.dialog => slab(fill: _c.surface, scale: 1.6),
      KitPart.buttonPrimary => button(_c.primary),
      KitPart.buttonSecondary => button(_c.secondary),
      KitPart.buttonDestructive => button(_c.danger),
      KitPart.buttonOutline => button(_c.surface),
      // No chrome until hovered, then a flat outlined block.
      KitPart.buttonGhost || KitPart.spinnerButton || KitPart.scrollbarButton =>
        hot && !disabled
            ? slab(fill: _c.muted, depth: _Depth.flat)
            : const SizedBox.shrink(),
      // On is a flat accent block pushed into the page.
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? slab(fill: disabled ? _c.muted : _c.accent, depth: _Depth.flat)
            : hot && !disabled
            ? slab(fill: _c.muted, depth: _Depth.flat)
            : const SizedBox.shrink(),
      KitPart.badgePrimary => slab(fill: _c.primary, scale: 0.5),
      KitPart.badgeSecondary => slab(fill: _c.secondary, scale: 0.5),
      KitPart.badgeOutline => slab(fill: _c.surface, scale: 0.5),
      KitPart.badgeDestructive => slab(fill: _c.danger, scale: 0.5),
      KitPart.alert || KitPart.statusField => slab(fill: _c.surface),
      KitPart.alertDestructive => slab(fill: _c.danger),
      // Fields lift toward the viewer while focused, as the kit's own text
      // field does.
      KitPart.input => slab(
        fill: fieldFill,
        depth: disabled
            ? _Depth.flat
            : (focused ? _Depth.lifted : _Depth.raised),
      ),
      KitPart.checkbox || KitPart.radio => slab(
        fill: disabled
            ? _c.muted
            : selected
            ? _c.primary
            : (error ? tinted(_c.danger) : _c.surface),
        depth: press,
        scale: 0.6,
      ),
      KitPart.switchTrack => slab(
        fill: disabled ? _c.muted : (selected ? _c.primary : _c.surface),
        depth: press,
        scale: 0.6,
      ),
      KitPart.switchThumb => ColoredBox(
        color: disabled ? _c.ink.withValues(alpha: 0.45) : _c.ink,
      ),
      KitPart.sliderTrack || KitPart.progressTrack => slab(
        fill: disabled ? _c.muted : _c.surface,
        border: 2,
        depth: _Depth.flat,
      ),
      KitPart.sliderRange || KitPart.progressIndicator => slab(
        fill: disabled ? _c.muted : _c.primary,
        border: 2,
        depth: _Depth.flat,
      ),
      KitPart.sliderThumb => slab(
        fill: disabled ? _c.muted : _c.surface,
        depth: press,
        scale: 0.6,
      ),
      KitPart.separator => ColoredBox(color: _c.ink),
      KitPart.tabList => slab(fill: _c.muted, depth: _Depth.flat),
      // The active tab takes the loud tone; the rest stay quiet.
      KitPart.tab =>
        selected
            ? slab(fill: disabled ? _c.muted : _c.primary, depth: _Depth.flat)
            : hot && !disabled
            ? slab(fill: _c.surface, depth: _Depth.flat)
            : const SizedBox.shrink(),
      KitPart.tooltip => slab(fill: _c.ink, scale: 0.5, outlined: false),
      // The highlighted row is a loud bar, as in the kit's own menus.
      KitPart.menuItem =>
        hot && !disabled
            ? slab(
                fill: error ? _c.danger : _c.primary,
                depth: _Depth.flat,
                border: 2,
              )
            : const SizedBox.shrink(),
      // The title strip is a primary-toned band with an ink rule below.
      KitPart.dialogHeader => _edge(_c.primary),
      KitPart.avatar => slab(fill: _c.secondary, scale: 0.5),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: ColoredBox(color: _c.muted),
      ),
      KitPart.link => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => slab(fill: _c.surface, depth: _Depth.flat),
      KitPart.menubarItem =>
        selected || hot
            ? slab(
                fill: disabled ? _c.muted : _c.primary,
                depth: _Depth.flat,
                border: 2,
              )
            : const SizedBox.shrink(),
      KitPart.sheet => slab(fill: _c.surface, depth: _Depth.flat),
      KitPart.sheetHandle || KitPart.scrollbarThumb =>
        hot && !disabled
            ? slab(fill: _c.primary, depth: _Depth.flat, border: 2)
            : ColoredBox(color: _c.ink),
      KitPart.toast => slab(fill: error ? _c.danger : _c.surface),
      // Expanded items wear the loud tone; every header has an ink rule.
      KitPart.accordionTrigger => _edge(
        selected ? _c.primary : (hot && !disabled ? _c.muted : null),
      ),
      KitPart.sidebar => slab(fill: _c.surface, depth: _Depth.flat),
      KitPart.navItem || KitPart.listItem =>
        selected
            ? slab(fill: disabled ? _c.muted : _c.primary, depth: _Depth.flat)
            : hot && !disabled
            ? slab(fill: _c.muted, depth: _Depth.flat)
            : const SizedBox.shrink(),
      KitPart.table => slab(fill: _c.surface),
      KitPart.tableHeader || KitPart.tableColumnHeader => _edge(_c.muted),
      KitPart.tableRow => _edge(
        selected
            ? _c.accent.withValues(alpha: 0.35)
            : (hovered ? _c.muted.withValues(alpha: 0.6) : null),
        width: 1,
      ),
      KitPart.calendarDay =>
        selected
            ? slab(fill: disabled ? _c.muted : _c.primary, depth: _Depth.flat)
            : hovered && !disabled
            ? slab(fill: _c.muted, depth: _Depth.flat)
            : const SizedBox.shrink(),
      KitPart.calendarToday => slab(
        fill: selected ? (disabled ? _c.muted : _c.primary) : null,
        depth: _Depth.flat,
      ),
      KitPart.calendarRange => ColoredBox(
        color: _c.accent.withValues(alpha: 0.35),
      ),
      KitPart.carouselIndicator => slab(
        fill: selected ? _c.ink : _c.surface,
        depth: _Depth.flat,
        border: 2,
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hot || focused ? _c.accent : _c.ink,
          thickness: brutal.borderWidth,
        ),
      ),
      KitPart.scrollbarTrack => ColoredBox(color: _c.muted),
      KitPart.kbd => slab(fill: _c.surface, border: 2, scale: 0.4),
    };
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final bool hot =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final Color color = switch (spec.part) {
      // Text on a tone fill is always the on-tone ink.
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonDestructive ||
      KitPart.badgePrimary ||
      KitPart.badgeSecondary ||
      KitPart.badgeDestructive ||
      KitPart.alertDestructive ||
      KitPart.dialogHeader ||
      KitPart.avatar => _c.onTone,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.tab ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? _c.onTone : _c.ink,
      KitPart.menubarItem => selected || hot ? _c.onTone : _c.ink,
      KitPart.menuItem =>
        hot
            ? _c.onTone
            : (spec.has(WidgetState.error)
                  ? Color.lerp(_c.danger, _c.ink, 0.35)!
                  : _c.ink),
      KitPart.toast => spec.has(WidgetState.error) ? _c.onTone : _c.ink,
      KitPart.accordionTrigger => selected ? _c.onTone : _c.ink,
      KitPart.tooltip => _c.paper,
      // Darkened toward the ink so the link stays readable on paper.
      KitPart.link => Color.lerp(_c.accent, _c.ink, 0.5)!,
      KitPart.sliderRange || KitPart.progressIndicator => _c.primary,
      KitPart.tableHeader || KitPart.tableColumnHeader || KitPart.kbd => _c.ink,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.switchTrack ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableRow ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb => _c.ink,
    };
    if (!spec.has(WidgetState.disabled)) return color;
    // Disabled parts lose their tone fill for the muted one, so on-tone ink
    // (always dark) would vanish on the dark theme's muted fill. Use the
    // page ink instead; it reads on muted in both themes.
    final Color base = color == _c.onTone ? _c.ink : color;
    return base.withValues(alpha: base.a * 0.55);
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // The kit's own ring: a thick focus-colored band with an ink edge,
    // just outside the box. Parts that sit flush inside a list or strip
    // keep it inside so it is not clipped by their neighbours.
    final double gap = switch (part) {
      KitPart.menuItem ||
      KitPart.tableRow ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.accordionTrigger ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.tab ||
      KitPart.menubarItem => -brutal.borderWidth - 1,
      KitPart.link || KitPart.resizeHandle => 1,
      _ => 3,
    };
    return BrutalistTheme(
      data: brutal,
      child: BrutalFocusRing(
        visible: true,
        gap: gap,
        child: const SizedBox.expand(),
      ),
    );
  }

  @override
  Color barrier(KitThemeData theme) =>
      const Color(0xFF111111).withValues(alpha: 0.55);

  @override
  double get glyphStrokeWidth => 3;

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is BrutalistSkin && other.brutal == brutal;

  @override
  int get hashCode => brutal.hashCode;
}
