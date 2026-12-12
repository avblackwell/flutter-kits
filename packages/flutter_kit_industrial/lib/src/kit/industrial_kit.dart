/// @docImport '../theme/industrial_theme.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/painting.dart';
import '../theme/industrial_theme_data.dart';

/// The industrial control-panel look for the shared `Kit*` widgets in
/// `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: IndustrialKit.dark(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: bevelled metal plates with screws, raised button caps that sink
/// when pressed, recessed wells for tracks and fields, segmented bar
/// graphs, indicator lamps for carousel dots and saturated color kept for
/// actions and abnormal states, as on a high-performance HMI.
///
/// Gauges, trends, lamps, annunciators and the other HMI widgets in this
/// package are add-ons on top: they read [IndustrialTheme], not
/// [KitTheme], and are not part of the swap guarantee.
abstract final class IndustrialKit {
  /// The dark control-room palette.
  static KitThemeData dark() => fromPalette(IndustrialThemeData.dark());

  /// The light grey cabinet palette.
  static KitThemeData light() => fromPalette(IndustrialThemeData.light());

  /// Builds a kit theme from any industrial palette.
  static KitThemeData fromPalette(IndustrialThemeData p) {
    final bool dark = p.brightness == Brightness.dark;
    return KitThemeData(
      name: dark ? 'Industrial' : 'Industrial light',
      brightness: p.brightness,
      skin: IndustrialSkin(p),
      // Panel hardware snaps; there is nothing springy about a contactor.
      motion: const KitMotion(
        fast: Duration(milliseconds: 80),
        normal: Duration(milliseconds: 120),
        slow: Duration(milliseconds: 160),
        curve: Curves.easeOut,
      ),
      typography: KitTypography(
        fontFamily: p.bodyStyle.fontFamily,
        fontFamilyFallback: p.bodyStyle.fontFamilyFallback,
        monoFontFamily: p.valueStyle.fontFamily,
        medium: FontWeight.w600,
        strong: FontWeight.w800,
      ),
      colors: KitColors(
        background: p.panel,
        foreground: p.ink,
        card: p.panel,
        cardForeground: p.ink,
        popover: p.panel,
        popoverForeground: p.ink,
        primary: p.accent,
        primaryForeground: _onColor(p, p.accent),
        secondary: p.panelRaised,
        secondaryForeground: p.ink,
        muted: p.panelSunken,
        mutedForeground: p.inkMuted,
        accent: p.accent,
        accentForeground: _onColor(p, p.accent),
        destructive: p.alarm,
        destructiveForeground: _onColor(p, p.alarm),
        border: p.edgeDark,
        input: p.edgeDark,
        ring: p.focus,
        selection: p.accent.withValues(alpha: 0.45),
      ),
    );
  }
}

/// Whichever of the palette's dark ink and white reads better on
/// [background].
///
/// Like [IndustrialThemeData.onColor], but picks by contrast ratio, so mid
/// tones such as the dark palette's blue accent get dark text.
Color _onColor(IndustrialThemeData p, Color background) {
  const Color white = Color(0xFFFFFFFF);
  double ratio(Color a, Color b) {
    final double la = a.computeLuminance() + 0.05;
    final double lb = b.computeLuminance() + 0.05;
    return la > lb ? la / lb : lb / la;
  }

  return ratio(background, p.hazardDark) >= ratio(background, white)
      ? p.hazardDark
      : white;
}

/// The painter behind [IndustrialKit], built on the kit's own
/// [BevelBorder] and fastener painting.
class IndustrialSkin extends KitSkin {
  /// Creates the skin for an industrial palette.
  const IndustrialSkin(this.palette);

  /// The industrial colors the plates are drawn with.
  final IndustrialThemeData palette;

  /// Text fields are LCD screens only where placeholder text (drawn in the
  /// shared muted foreground) stays readable on the screen; the light
  /// cabinet palette uses a pale recessed field instead.
  bool get _lcdFields => palette.brightness == Brightness.dark;

  Color get _field => _lcdFields
      ? palette.screen
      : Color.lerp(palette.panelRaised, palette.edgeLight, 0.6)!;

  double _radius(KitPart part) => switch (part) {
    KitPart.page ||
    KitPart.separator ||
    KitPart.sidebar ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar ||
    KitPart.sheet ||
    KitPart.scrollbarTrack => 0,
    KitPart.card ||
    KitPart.dialog ||
    KitPart.popover ||
    KitPart.table => palette.radius + 1,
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
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive ||
    KitPart.input ||
    KitPart.checkbox ||
    KitPart.radio ||
    KitPart.switchTrack ||
    KitPart.switchThumb ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.sliderThumb ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.tooltip ||
    KitPart.menuItem ||
    KitPart.dialogHeader ||
    KitPart.avatar ||
    KitPart.skeleton ||
    KitPart.link ||
    KitPart.menubarItem ||
    KitPart.sheetHandle ||
    KitPart.toast ||
    KitPart.accordionTrigger ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.carouselIndicator ||
    KitPart.resizeHandle ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton ||
    KitPart.kbd => palette.radius,
  };

  BorderRadius _br(KitPart part) => BorderRadius.circular(_radius(part));

  Widget _plate(
    KitPart part, {
    required bool raised,
    Color? fill,
    List<BoxShadow>? shadows,
  }) => DecoratedBox(
    decoration: bevelDecoration(
      palette,
      raised: raised,
      color: fill,
      radius: _radius(part),
      shadows: shadows,
    ),
  );

  Widget _flat(KitPart part, {Color? fill, Color? border, double width = 1}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: _br(part),
          border: border == null
              ? null
              : Border.all(color: border, width: width),
        ),
      );

  /// A colored bar along the start edge, drawn inside the box.
  Widget _withStripe(Widget base, Color color, {double width = 4}) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      base,
      PositionedDirectional(
        start: palette.bevel,
        top: palette.bevel,
        bottom: palette.bevel,
        width: width,
        child: ColoredBox(color: color),
      ),
    ],
  );

  Color _tint(Color base, double t) => Color.lerp(base, palette.accent, t)!;

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final IndustrialThemeData t = palette;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool focused = spec.has(WidgetState.focused);
    final bool error = spec.has(WidgetState.error);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool hot = (hovered || pressed) && !disabled;
    Color lit(Color c) => hovered && !pressed && !disabled
        ? Color.lerp(c, t.edgeLight, 0.12)!
        : c;
    const List<BoxShadow> floating = <BoxShadow>[
      BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 6)),
    ];
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => ColoredBox(color: t.panel),
      KitPart.card => CustomPaint(
        foregroundPainter: _ScrewsPainter(t),
        child: _plate(p, raised: true, fill: t.panel),
      ),
      // Button caps sink into the panel while held.
      KitPart.buttonPrimary => _plate(p, raised: !pressed, fill: lit(t.accent)),
      KitPart.buttonSecondary => _plate(
        p,
        raised: !pressed,
        fill: lit(t.panelRaised),
      ),
      KitPart.buttonDestructive => _plate(
        p,
        raised: !pressed,
        fill: lit(t.alarm),
      ),
      KitPart.buttonOutline => DecoratedBox(
        decoration: BoxDecoration(
          color: pressed ? t.panelSunken : (hovered ? lit(t.panel) : null),
          borderRadius: _br(p),
          border: Border.all(color: t.edgeDark, width: 1.5),
        ),
      ),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        pressed
            ? _plate(p, raised: false, fill: t.panelSunken)
            : hovered
            ? _plate(p, raised: true, fill: t.panelRaised)
            : const SizedBox.shrink(),
      // A latching button: it stays pushed in with its lamp lit.
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _indicatorUnder(
                _plate(p, raised: false, fill: t.panelSunken),
                selected ? t.accent : t.lampOff,
                glow: selected,
              )
            : hovered
            ? _plate(p, raised: true, fill: t.panelRaised)
            : const SizedBox.shrink(),
      // Badges are engraved legend plates.
      KitPart.badgePrimary => _flat(p, fill: t.accent, border: t.edgeDark),
      KitPart.badgeSecondary => _flat(
        p,
        fill: t.panelSunken,
        border: t.edgeDark,
      ),
      KitPart.badgeOutline => _flat(p, border: t.ink),
      KitPart.badgeDestructive => _flat(p, fill: t.alarm, border: t.edgeDark),
      KitPart.alert || KitPart.statusField => _withStripe(
        _plate(p, raised: false, fill: t.panelSunken),
        t.advisory,
      ),
      KitPart.alertDestructive => _withStripe(
        _plate(p, raised: false, fill: t.panelSunken),
        t.alarm,
      ),
      KitPart.input => DecoratedBox(
        decoration: bevelDecoration(
          t,
          raised: false,
          color: disabled ? t.panelSunken : _field,
          radius: _radius(p),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: _br(p),
            border: error || focused
                ? Border.all(color: error ? t.alarm : t.focus)
                : null,
          ),
        ),
      ),
      KitPart.checkbox => _plate(
        p,
        raised: false,
        // A checked box keeps its accent fill when disabled (the whole part
        // is faded below), so its tick does not vanish into the dark plate.
        fill: selected
            ? t.accent
            : (error ? Color.lerp(t.panelSunken, t.alarm, 0.25) : null),
      ),
      KitPart.radio => DecoratedBox(
        decoration: ShapeDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: <Color>[
              t.panelSunken,
              Color.lerp(t.panelSunken, t.edgeDark, 0.5)!,
            ],
          ),
          shape: CircleBorder(
            side: BorderSide(color: error ? t.alarm : t.edgeDark, width: 1.5),
          ),
        ),
      ),
      // On means energised: the slot lights in the running color.
      KitPart.switchTrack => _plate(
        p,
        raised: false,
        fill: selected && !disabled
            ? Color.lerp(t.panelSunken, t.running, 0.75)
            : t.panelSunken,
      ),
      KitPart.switchThumb => _plate(p, raised: true, fill: lit(t.panelRaised)),
      KitPart.sliderTrack || KitPart.scrollbarTrack => _Slot(t),
      KitPart.sliderRange => _flat(p, fill: t.accent),
      KitPart.sliderThumb ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => CustomPaint(
        painter: _FaderCapPainter(
          t,
          hovered: hot,
          marker: p == KitPart.sliderThumb,
        ),
      ),
      KitPart.progressTrack => _plate(p, raised: false, fill: t.screen),
      KitPart.progressIndicator => Padding(
        padding: EdgeInsets.all(t.bevel),
        child: CustomPaint(painter: _SegmentsPainter(t.accent)),
      ),
      KitPart.separator => CustomPaint(
        painter: _EngravedLinePainter(t.edgeDark, t.edgeLight),
      ),
      KitPart.tabList => _plate(p, raised: false, fill: t.panelSunken),
      KitPart.tab =>
        selected || pressed
            ? _indicatorUnder(
                _plate(p, raised: false, fill: t.panelSunken),
                selected ? t.accent : t.lampOff,
                glow: selected,
              )
            : _plate(p, raised: true, fill: lit(t.panelRaised)),
      // Tooltips read like a small LCD message window.
      KitPart.tooltip => _flat(p, fill: t.screen, border: t.edgeDark),
      KitPart.popover => _plate(
        p,
        raised: true,
        fill: t.panel,
        shadows: floating,
      ),
      KitPart.menuItem =>
        hot
            ? _flat(p, fill: error ? t.alarm : t.accent)
            : const SizedBox.shrink(),
      KitPart.dialog => _plate(
        p,
        raised: true,
        fill: t.panel,
        shadows: floating,
      ),
      // The title bar sits inside the dialog's bevel.
      KitPart.dialogHeader => Padding(
        padding: EdgeInsets.fromLTRB(t.bevel, t.bevel, t.bevel, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.panelSunken,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(_radius(KitPart.dialog) - t.bevel),
            ),
            border: Border(bottom: BorderSide(color: t.edgeDark)),
          ),
        ),
      ),
      KitPart.avatar => _plate(p, raised: false, fill: t.panelSunken),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: _flat(p, fill: t.panelSunken),
      ),
      KitPart.link => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _plate(p, raised: true, fill: t.panel),
      KitPart.menubarItem =>
        selected || pressed
            ? _plate(p, raised: false, fill: t.panelSunken)
            : hovered
            ? _plate(p, raised: true, fill: t.panelRaised)
            : const SizedBox.shrink(),
      KitPart.sheet => _plate(
        p,
        raised: true,
        fill: t.panel,
        shadows: floating,
      ),
      KitPart.sheetHandle => _flat(p, fill: t.edgeDark),
      // A destructive toast is an alarm banner, with hazard striping.
      KitPart.toast =>
        error
            ? CustomPaint(
                foregroundPainter: _HazardEdgePainter(t),
                child: _plate(
                  p,
                  raised: true,
                  fill: t.alarm,
                  shadows: floating,
                ),
              )
            : _withStripe(
                _plate(p, raised: true, fill: t.panel, shadows: floating),
                t.advisory,
              ),
      KitPart.accordionTrigger => _plate(
        p,
        raised: !(selected || pressed),
        fill: selected || pressed ? t.panelSunken : lit(t.panelRaised),
      ),
      KitPart.sidebar => DecoratedBox(
        decoration: BoxDecoration(
          color: t.panelSunken,
          border: BorderDirectional(end: BorderSide(color: t.edgeDark)),
        ),
      ),
      // Navigation and table rows mark the current one with an accent bar,
      // like the kit's list tiles.
      KitPart.navItem || KitPart.listItem =>
        selected
            ? _withStripe(
                _flat(p, fill: _tint(t.panelSunken, 0.16)),
                t.accent,
                width: 3,
              )
            : hot
            ? _flat(p, fill: _tint(t.panelSunken, 0.08))
            : const SizedBox.shrink(),
      KitPart.table => _plate(p, raised: false, fill: t.panelSunken),
      KitPart.tableHeader || KitPart.tableColumnHeader => DecoratedBox(
        decoration: BoxDecoration(
          color: t.panelRaised,
          border: Border(bottom: BorderSide(color: t.edgeDark)),
        ),
      ),
      KitPart.tableRow => DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? _tint(t.panelSunken, 0.16)
              : (hot ? _tint(t.panelSunken, 0.06) : null),
          border: BorderDirectional(
            start: BorderSide(
              color: selected ? t.accent : const Color(0x00000000),
              width: 3,
            ),
            bottom: BorderSide(color: t.edgeDark),
          ),
        ),
      ),
      KitPart.calendarDay =>
        selected
            ? _plate(p, raised: false, fill: t.accent)
            : hot
            ? _plate(p, raised: true, fill: t.panelRaised)
            : const SizedBox.shrink(),
      KitPart.calendarToday => DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? t.accent : (hot ? t.panelRaised : null),
          borderRadius: _br(p),
          border: Border.all(color: t.accent, width: 1.5),
        ),
      ),
      KitPart.calendarRange => ColoredBox(
        color: t.accent.withValues(alpha: 0.2),
      ),
      // Carousel dots are indicator lamps.
      KitPart.carouselIndicator => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: selected
                ? <Color>[
                    Color.lerp(t.running, const Color(0xFFFFFFFF), 0.5)!,
                    t.running,
                  ]
                : <Color>[Color.lerp(t.lampOff, t.edgeLight, 0.3)!, t.lampOff],
          ),
          border: Border.all(color: t.edgeDark),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: t.running.withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ]
              : null,
        ),
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hot || focused ? t.focus : t.edgeDark,
          thickness: 2,
        ),
      ),
      KitPart.kbd => _plate(p, raised: true, fill: t.panelRaised),
    };
    // Fade disabled parts, but less on the dark panel, where a sunken plate
    // at 45% all but disappeared.
    return disabled
        ? Opacity(opacity: _lcdFields ? 0.6 : 0.55, child: painted)
        : painted;
  }

  /// A short indicator bar under the content, like the lamp strip on the
  /// kit's own tabs. Drawn inside the box.
  Widget _indicatorUnder(Widget base, Color color, {required bool glow}) =>
      Stack(
        fit: StackFit.expand,
        children: <Widget>[
          base,
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: palette.bevel + 1),
              child: FractionallySizedBox(
                widthFactor: 0.4,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: color,
                    boxShadow: glow
                        ? <BoxShadow>[
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final IndustrialThemeData t = palette;
    final bool selected = spec.has(WidgetState.selected);
    final bool hot =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    final Color color = switch (spec.part) {
      KitPart.buttonPrimary || KitPart.badgePrimary => _onColor(t, t.accent),
      KitPart.buttonDestructive ||
      KitPart.badgeDestructive => _onColor(t, t.alarm),
      KitPart.checkbox => selected ? _onColor(t, t.accent) : t.accent,
      KitPart.radio ||
      KitPart.sliderRange ||
      KitPart.sliderThumb ||
      KitPart.progressIndicator ||
      KitPart.link => t.accent,
      KitPart.input => _lcdFields ? t.screenInk : t.ink,
      KitPart.tooltip => t.screenInk,
      // On the light panel the alarm red is darkened towards the ink so the
      // message stays readable; the red stripe still carries the state.
      KitPart.alertDestructive =>
        _lcdFields ? t.alarm : Color.lerp(t.alarm, t.ink, 0.4)!,
      KitPart.menuItem =>
        hot
            ? _onColor(t, spec.has(WidgetState.error) ? t.alarm : t.accent)
            : (spec.has(WidgetState.error) ? t.alarm : t.ink),
      KitPart.tab ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.navItem ||
      KitPart.listItem => selected || hot ? t.ink : t.inkMuted,
      KitPart.toast =>
        spec.has(WidgetState.error) ? _onColor(t, t.alarm) : t.ink,
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? _onColor(t, t.accent) : t.ink,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.avatar ||
      KitPart.kbd => t.inkMuted,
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
      KitPart.switchTrack ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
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
      KitPart.menubarItem ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableRow ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => t.ink,
    };
    // The part itself is already faded, so its text needs less dimming.
    return spec.has(WidgetState.disabled)
        ? color.withValues(alpha: color.a * 0.7)
        : color;
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // The kit's focus ring: a solid band just outside the box.
    final BorderSide side = BorderSide(
      color: palette.focus,
      width: palette.focusWidth,
      strokeAlign: BorderSide.strokeAlignOutside,
    );
    final ShapeBorder ring = switch (shape(theme, part)) {
      CircleBorder() => CircleBorder(side: side),
      _ => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius(part) + 1),
        side: side,
      ),
    };
    return DecoratedBox(decoration: ShapeDecoration(shape: ring));
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio || KitPart.carouselIndicator => const CircleBorder(),
    _ => RoundedRectangleBorder(borderRadius: _br(part)),
  };

  @override
  Color barrier(KitThemeData theme) => const Color(0x99000000);

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is IndustrialSkin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

/// A dark machined slot, as behind the kit's fader.
class _Slot extends StatelessWidget {
  const _Slot(this.t);

  final IndustrialThemeData t;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Color.lerp(t.panelSunken, const Color(0xFF000000), 0.4),
      borderRadius: BorderRadius.circular(t.radius),
      border: Border.all(color: t.edgeDark),
    ),
  );
}

class _ScrewsPainter extends CustomPainter {
  const _ScrewsPainter(this.t);

  final IndustrialThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    // Small cards have no room for fasteners.
    if (size.width < 96 || size.height < 64) return;
    const double inset = 8;
    const double r = 3.2;
    for (final (int i, Offset o) in <Offset>[
      const Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ].indexed) {
      paintScrew(canvas, o, r, t, angle: 0.4 + i * 0.9);
    }
  }

  @override
  bool shouldRepaint(_ScrewsPainter old) => old.t != t;
}

/// The ribbed cap of a fader, filling the box.
class _FaderCapPainter extends CustomPainter {
  const _FaderCapPainter(this.t, {required this.hovered, required this.marker});

  final IndustrialThemeData t;
  final bool hovered;
  final bool marker;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect cap = Offset.zero & size;
    final RRect r = RRect.fromRectAndRadius(cap, Radius.circular(t.radius));
    canvas.drawRRect(
      r.shift(const Offset(0, 1.5)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    final Color face = hovered
        ? Color.lerp(t.panelRaised, t.edgeLight, 0.2)!
        : t.panelRaised;
    final bool vertical = size.height > size.width;
    canvas
      ..drawRRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
            end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
            colors: <Color>[t.edgeLight, face, t.edgeDark],
          ).createShader(cap),
      )
      ..drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = t.edgeDark,
      );
    // Grip ribs across the short side.
    final Paint rib = Paint()
      ..color = t.edgeDark
      ..strokeWidth = 1;
    final double along = vertical ? size.height : size.width;
    final double across = vertical ? size.width : size.height;
    final int ribs = ((along - 6) / 4).floor().clamp(0, 5);
    final double mid = along / 2;
    for (int i = 0; i < ribs; i++) {
      final double o = mid + (i - (ribs - 1) / 2) * 4;
      if (vertical) {
        canvas.drawLine(Offset(3, o), Offset(across - 3, o), rib);
      } else {
        canvas.drawLine(Offset(o, 3), Offset(o, across - 3), rib);
      }
    }
    if (marker) {
      final Paint line = Paint()
        ..color = t.accent
        ..strokeWidth = 2;
      if (vertical) {
        canvas.drawLine(Offset(2, mid), Offset(across - 2, mid), line);
      } else {
        canvas.drawLine(Offset(mid, 2), Offset(mid, across - 2), line);
      }
    }
  }

  @override
  bool shouldRepaint(_FaderCapPainter old) =>
      old.t != t || old.hovered != hovered || old.marker != marker;
}

/// A lit segmented bar graph, like the kit's own bar graphs.
class _SegmentsPainter extends CustomPainter {
  const _SegmentsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const double segment = 6;
    const double gap = 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final Paint fill = Paint()..color = color;
    final Paint shine = Paint()..color = const Color(0x33FFFFFF);
    for (double x = 0; x < size.width; x += segment + gap) {
      final Rect r = Rect.fromLTWH(x, 0, segment, size.height);
      canvas
        ..drawRect(r, fill)
        ..drawRect(
          Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.35),
          shine,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentsPainter old) => old.color != color;
}

/// An engraved line: a dark groove with a highlight beside it. The
/// highlight paints just outside the box and takes no layout space.
class _EngravedLinePainter extends CustomPainter {
  const _EngravedLinePainter(this.dark, this.light);

  final Color dark;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final bool horizontal = size.width >= size.height;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = dark)
      ..drawRect(
        (horizontal ? Offset(0, size.height) : Offset(size.width, 0)) &
            (horizontal ? Size(size.width, 1) : Size(1, size.height)),
        Paint()..color = light.withValues(alpha: 0.5),
      );
  }

  @override
  bool shouldRepaint(_EngravedLinePainter old) =>
      old.dark != dark || old.light != light;
}

/// Hazard striping along the top edge of an alarm banner.
class _HazardEdgePainter extends CustomPainter {
  const _HazardEdgePainter(this.t);

  final IndustrialThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height < 24 ? 0 : 4;
    if (h == 0) return;
    final Rect band = Rect.fromLTWH(
      t.bevel,
      t.bevel,
      size.width - t.bevel * 2,
      h,
    );
    if (band.isEmpty) return;
    paintHazardStripes(canvas, band, t, stripe: 5);
  }

  @override
  bool shouldRepaint(_HazardEdgePainter old) => old.t != t;
}
