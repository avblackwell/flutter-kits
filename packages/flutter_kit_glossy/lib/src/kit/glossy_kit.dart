import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../painting/brushed_metal_painter.dart';
import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';

/// The glossy look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: GlossyKit.light(), home: const MyHome());
/// ```
///
/// Buttons, checked boxes, switch tracks, fills and selected rows are
/// candy gel with a specular highlight; fields, tracks and wells are sunken;
/// menu bars and dialog title strips are brushed metal; panels float on
/// soft drop shadows; focus is a soft glow in the accent color.
abstract final class GlossyKit {
  /// A bright, airy theme with the given gel [accent].
  static KitThemeData light({Color accent = const Color(0xFF1766C8)}) =>
      fromGlossy(GlossyThemeData.light(accent: accent));

  /// A smoky, low-light theme with the given gel [accent].
  static KitThemeData dark({Color accent = const Color(0xFF1766C8)}) =>
      fromGlossy(GlossyThemeData.dark(accent: accent));

  /// Builds a kit theme from any [GlossyThemeData].
  static KitThemeData fromGlossy(GlossyThemeData g) {
    final bool dark = g.brightness == Brightness.dark;
    final GlossySkin skin = GlossySkin(g);
    return KitThemeData(
      name: dark ? 'Glossy dark' : 'Glossy',
      brightness: g.brightness,
      skin: skin,
      motion: KitMotion(
        normal: g.animationDuration,
        slow: const Duration(milliseconds: 260),
      ),
      typography: const KitTypography(strong: FontWeight.w700),
      colors: KitColors(
        background: g.background,
        foreground: g.text,
        card: g.surface,
        cardForeground: g.text,
        popover: g.surface,
        popoverForeground: g.text,
        primary: g.accent,
        primaryForeground: g.onAccent,
        secondary: g.neutral,
        secondaryForeground: g.text,
        muted: g.neutral,
        mutedForeground: g.textMuted,
        accent: g.accent,
        accentForeground: g.onAccent,
        destructive: skin.dangerText,
        destructiveForeground: const Color(0xFFFFFFFF),
        border: g.border,
        input: g.surfaceSunken,
        ring: g.accent,
        selection: g.accent.withValues(alpha: 0.3),
      ),
    );
  }
}

/// The painter behind [GlossyKit], built on the kit's own [GelPainter],
/// [BrushedMetalPainter] and well gradient.
class GlossySkin extends KitSkin {
  /// Creates the skin for a glossy theme.
  const GlossySkin(this.glossy);

  /// The glossy tokens: gel colors, metal tones, radius and gloss.
  final GlossyThemeData glossy;

  bool get _dark => glossy.brightness == Brightness.dark;

  /// The red gel behind destructive buttons, badges and toasts. Keeps 4.5:1
  /// contrast against white labels, like every [GlossyAccent].
  Color get danger => const Color(0xFFC62828);

  /// Red for error text drawn on the theme's own surfaces.
  Color get dangerText =>
      _dark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);

  /// The accent as text on the theme's surfaces: lifted in dark themes so
  /// links stay readable.
  Color get _accentText {
    if (!_dark) return glossy.accent;
    final HSLColor hsl = HSLColor.fromColor(glossy.accent);
    return hsl.withLightness(hsl.lightness.clamp(0.68, 1.0)).toColor();
  }

  double _radius(KitPart part) => switch (part) {
    KitPart.card ||
    KitPart.dialog ||
    KitPart.popover ||
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive ||
    KitPart.table ||
    KitPart.toast ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar => glossy.radius,
    KitPart.input ||
    KitPart.checkbox ||
    KitPart.tooltip ||
    KitPart.menuItem ||
    KitPart.menubarItem ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.kbd ||
    KitPart.skeleton ||
    KitPart.accordionTrigger => glossy.radius * 0.6,
    KitPart.sheet ||
    KitPart.sidebar ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange ||
    KitPart.separator ||
    KitPart.dialogHeader ||
    KitPart.page => 0,
    _ => glossy.radius,
  };

  // Buttons are pills, as in the original kit, and so are tabs, badges,
  // tracks and fills.
  bool _pill(KitPart part) => switch (part) {
    KitPart.buttonPrimary ||
    KitPart.buttonSecondary ||
    KitPart.buttonOutline ||
    KitPart.buttonGhost ||
    KitPart.spinnerButton ||
    KitPart.buttonDestructive ||
    KitPart.toggle ||
    KitPart.toolbarButton ||
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.sheetHandle ||
    KitPart.scrollbarTrack ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => true,
    _ => false,
  };

  bool _circle(KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator => true,
    _ => false,
  };

  /// Corner radii for painting [part]. Pills and circles use a radius
  /// larger than any control is tall; [BorderRadius.toRRect] scales it down.
  BorderRadius _corners(KitPart part) =>
      BorderRadius.circular(_pill(part) || _circle(part) ? 999 : _radius(part));

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) {
    if (_circle(part)) return const CircleBorder();
    if (_pill(part)) return const StadiumBorder();
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius(part)),
    );
  }

  Color _lighten(Color color, double by) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + by).clamp(0.0, 1.0)).toColor();
  }

  /// A candy-gel surface in [color], brightened on hover and pushed in on
  /// press, like the original `GlossyButton`.
  Widget _gel(
    KitPart part,
    Color color,
    Set<WidgetState> states, {
    bool shadow = false,
    double? gloss,
    Color? outline,
  }) {
    final bool pressed = states.contains(WidgetState.pressed);
    final bool hovered = states.contains(WidgetState.hovered);
    return GelSurface(
      color: hovered && !pressed ? _lighten(color, 0.05) : color,
      borderRadius: _corners(part),
      glossStrength: gloss ?? glossy.glossStrength,
      pressed: pressed,
      outlineColor: outline,
      shadowColor: shadow ? glossy.shadow : null,
      shadowBlur: glossy.shadowBlur / 2,
    );
  }

  /// A recessed well with an inner shade at the top, like the original
  /// `GlossyWell`, plus the white lip under text fields.
  /// The rim of an empty checkbox or radio. On the dark theme the sunken
  /// fill is near black, so with the default dark hairline an empty radio
  /// read as a filled one; a light rim keeps it hollow.
  Color? get _emptyRim => _dark ? glossy.text.withValues(alpha: 0.5) : null;

  Widget _well(KitPart part, {Color? border, bool lip = false}) {
    final BorderRadius radius = _corners(part);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: lip && !_dark
            ? <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFFFFFFF).withValues(alpha: 0.6),
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
        border: Border.all(color: border ?? glossy.border),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(glossy.surfaceSunken, glossy.border, 0.35)!,
            glossy.surfaceSunken,
            glossy.surfaceSunken,
          ],
          stops: const <double>[0, 0.35, 1],
        ),
      ),
    );
  }

  /// A raised panel: surface fill, hairline border and a soft drop shadow.
  Widget _panel(
    KitPart part, {
    Color? fill,
    Color? border,
    bool floating = false,
    bool shadow = true,
  }) {
    final double blur = glossy.shadowBlur * (floating ? 2.5 : 1.5);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill ?? glossy.surface,
        borderRadius: _corners(part),
        border: Border.all(
          color: border ?? glossy.border.withValues(alpha: 0.6),
        ),
        boxShadow: shadow
            ? <BoxShadow>[
                BoxShadow(
                  color: glossy.shadow,
                  blurRadius: blur,
                  offset: Offset(0, blur / 3),
                ),
              ]
            : null,
      ),
      // A one-pixel highlight along the top edge, as on the metal panels.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _corners(part),
          border: Border(
            top: BorderSide(
              color: const Color(
                0xFFFFFFFF,
              ).withValues(alpha: _dark ? 0.08 : 0.7),
            ),
          ),
        ),
      ),
    );
  }

  /// Brushed metal, like the original `GlossyMetalPanel`.
  Widget _metal(BorderRadius radius, {Border? border}) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: radius,
      border: border ?? Border.all(color: glossy.border),
    ),
    child: CustomPaint(
      painter: BrushedMetalPainter(
        light: glossy.metalLight,
        dark: glossy.metalDark,
        borderRadius: radius,
      ),
    ),
  );

  Widget _tint(KitPart part, Color color) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: _corners(part)),
  );

  Color get _hoverTint => (_dark ? const Color(0xFFFFFFFF) : glossy.accent)
      .withValues(alpha: _dark ? 0.08 : 0.1);

  Widget _line({Color? fill}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border(
        bottom: BorderSide(color: glossy.border.withValues(alpha: 0.35)),
      ),
    ),
  );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final Set<WidgetState> states = spec.states;
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool error = spec.has(WidgetState.error);
    final KitPart p = spec.part;
    const Widget nothing = SizedBox.shrink();
    final Widget painted = switch (p) {
      KitPart.page => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              _lighten(glossy.background, _dark ? 0.03 : 0.04),
              glossy.background,
            ],
          ),
        ),
      ),
      KitPart.card => _panel(p),
      KitPart.alert || KitPart.statusField => _panel(p, shadow: false),
      KitPart.alertDestructive => _panel(
        p,
        shadow: false,
        fill: Color.alphaBlend(danger.withValues(alpha: 0.08), glossy.surface),
        border: dangerText.withValues(alpha: 0.7),
      ),
      KitPart.popover => _panel(
        p,
        fill: glossy.surface.withValues(alpha: 0.96),
        floating: true,
      ),
      KitPart.dialog ||
      KitPart.sheet => _panel(p, border: glossy.border, floating: true),
      KitPart.dialogHeader => _metal(
        BorderRadius.vertical(top: Radius.circular(glossy.radius)),
        border: Border(bottom: BorderSide(color: glossy.border)),
      ),
      KitPart.tooltip => _gel(p, glossy.text, const <WidgetState>{}),
      KitPart.buttonPrimary => _gel(p, glossy.accent, states, shadow: true),
      KitPart.buttonSecondary => _gel(p, glossy.neutral, states, shadow: true),
      KitPart.buttonDestructive => _gel(p, danger, states, shadow: true),
      KitPart.buttonOutline =>
        hovered || pressed
            ? _gel(p, glossy.surface, states, outline: glossy.border)
            : _gel(
                p,
                glossy.surface,
                states,
                gloss: glossy.glossStrength * 0.5,
                outline: glossy.border,
              ),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        hovered || pressed
            ? _gel(p, glossy.neutral, states, gloss: glossy.glossStrength * 0.6)
            : nothing,
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? _gel(p, glossy.accent, states)
            : hovered || pressed
            ? _gel(p, glossy.neutral, states, gloss: glossy.glossStrength * 0.6)
            : nothing,
      KitPart.badgePrimary => _gel(p, glossy.accent, const <WidgetState>{}),
      KitPart.badgeSecondary => _gel(p, glossy.neutral, const <WidgetState>{}),
      KitPart.badgeDestructive => _gel(p, danger, const <WidgetState>{}),
      KitPart.badgeOutline => DecoratedBox(
        decoration: ShapeDecoration(
          shape: StadiumBorder(side: BorderSide(color: glossy.border)),
        ),
      ),
      KitPart.input => _well(p, lip: true, border: error ? dangerText : null),
      KitPart.checkbox || KitPart.radio =>
        selected
            ? _gel(p, glossy.accent, states)
            : _well(p, border: error ? dangerText : _emptyRim),
      KitPart.switchTrack =>
        selected ? _gel(p, glossy.accent, const <WidgetState>{}) : _well(p),
      KitPart.switchThumb => _gel(
        p,
        hovered || pressed
            ? Color.lerp(glossy.metalLight, glossy.accent, 0.25)!
            : glossy.metalLight,
        states,
        gloss: 1,
        shadow: true,
        outline: glossy.border,
      ),
      KitPart.sliderThumb => _gel(
        p,
        hovered || pressed
            ? Color.lerp(glossy.metalLight, glossy.accent, 0.25)!
            : glossy.metalLight,
        states,
        gloss: 1,
        shadow: true,
        outline: glossy.border,
      ),
      KitPart.sliderTrack || KitPart.progressTrack => _well(p),
      KitPart.sliderRange || KitPart.progressIndicator => _gel(
        p,
        glossy.accent,
        const <WidgetState>{},
      ),
      KitPart.separator => ColoredBox(
        color: glossy.border.withValues(alpha: 0.35),
      ),
      KitPart.tabList => _well(p),
      KitPart.tab =>
        selected
            ? _gel(p, glossy.accent, states, shadow: true)
            : hovered || pressed
            ? _tint(p, _hoverTint)
            : nothing,
      KitPart.menuItem =>
        hovered || pressed
            ? _gel(p, error ? danger : glossy.accent, const <WidgetState>{})
            : nothing,
      KitPart.avatar => _gel(p, glossy.neutral, const <WidgetState>{}),
      KitPart.skeleton => Opacity(
        opacity: 0.55 + 0.45 * spec.animation,
        child: _tint(p, glossy.neutral),
      ),
      KitPart.link || KitPart.scrollbarTrack => nothing,
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _metal(BorderRadius.circular(glossy.radius)),
      KitPart.menubarItem =>
        selected || hovered || pressed
            ? _gel(p, glossy.accent, const <WidgetState>{})
            : nothing,
      KitPart.navItem || KitPart.listItem =>
        selected
            ? _gel(p, glossy.accent, const <WidgetState>{})
            : hovered || pressed
            ? _tint(p, _hoverTint)
            : nothing,
      KitPart.accordionTrigger =>
        hovered || pressed ? _tint(p, _hoverTint) : nothing,
      KitPart.sidebar => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(glossy.surface, glossy.neutral, 0.25)!,
              Color.lerp(glossy.surface, glossy.neutral, 0.55)!,
            ],
          ),
          border: Border(right: BorderSide(color: glossy.border)),
        ),
      ),
      KitPart.sheetHandle => _gel(p, glossy.neutral, const <WidgetState>{}),
      KitPart.toast =>
        error
            ? _gel(p, danger, const <WidgetState>{}, shadow: true)
            : _panel(p, border: glossy.border, floating: true),
      KitPart.table => _panel(p, shadow: false),
      KitPart.tableHeader || KitPart.tableColumnHeader => _gel(
        p,
        glossy.neutral,
        const <WidgetState>{},
        gloss: glossy.glossStrength * 0.7,
        outline: glossy.border.withValues(alpha: 0.5),
      ),
      KitPart.tableRow =>
        selected
            ? _gel(p, glossy.accent, const <WidgetState>{})
            : _line(fill: hovered ? _hoverTint : null),
      KitPart.calendarDay =>
        selected
            ? _gel(p, glossy.accent, states)
            : hovered || pressed
            ? _tint(p, _hoverTint)
            : nothing,
      KitPart.calendarToday =>
        selected
            ? _gel(p, glossy.accent, states)
            : _gel(
                p,
                glossy.neutral,
                states,
                gloss: glossy.glossStrength * 0.6,
              ),
      KitPart.calendarRange => ColoredBox(
        color: glossy.accent.withValues(alpha: 0.18),
      ),
      KitPart.carouselIndicator =>
        selected ? _gel(p, glossy.accent, const <WidgetState>{}) : _well(p),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hovered || pressed || spec.has(WidgetState.focused)
              ? glossy.accent
              : glossy.border,
          thickness: hovered || pressed ? 2 : 1,
        ),
      ),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => Padding(
        padding: const EdgeInsets.all(1),
        child: _gel(p, glossy.accent, states),
      ),
      KitPart.kbd => _gel(
        p,
        glossy.neutral,
        const <WidgetState>{},
        gloss: glossy.glossStrength * 0.7,
        outline: glossy.border.withValues(alpha: 0.7),
      ),
    };
    return spec.has(WidgetState.disabled)
        ? Opacity(opacity: glossy.disabledOpacity, child: painted)
        : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool error = spec.has(WidgetState.error);
    final Color onGel = glossy.onAccent;
    final Color color = switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.buttonDestructive ||
      KitPart.badgePrimary ||
      KitPart.badgeDestructive ||
      KitPart.sliderRange ||
      KitPart.progressIndicator ||
      KitPart.switchTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => onGel,
      KitPart.tooltip => glossy.surface,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.tab ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? onGel : glossy.text,
      KitPart.menuItem =>
        hovered || pressed ? onGel : (error ? dangerText : glossy.text),
      KitPart.menubarItem =>
        selected || hovered || pressed ? onGel : glossy.text,
      KitPart.toast => error ? onGel : glossy.text,
      KitPart.alertDestructive => dangerText,
      KitPart.link => _accentText,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd ||
      KitPart.avatar => glossy.text,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.badgeSecondary ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.dialogHeader ||
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack => glossy.text,
    };
    if (!spec.has(WidgetState.disabled)) return color;
    // A disabled gel fades towards the panel, so white text on it fades
    // away too; dimmed body text stays readable on the faded gel.
    final Color base = color == onGel ? glossy.text : color;
    return base.withValues(alpha: base.a * 0.6);
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // The original kit's soft focus glow, drawn over the box.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: shape(theme, part),
        shadows: <BoxShadow>[
          BoxShadow(
            color: glossy.focusRing,
            blurRadius: 6,
            spreadRadius: 2,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
    );
  }

  @override
  Color barrier(KitThemeData theme) =>
      _dark ? const Color(0x99000000) : const Color(0x66000000);

  @override
  double get glyphStrokeWidth => 2.25;

  @override
  bool operator ==(Object other) =>
      other is GlossySkin && other.glossy == glossy;

  @override
  int get hashCode => glossy.hashCode;
}
