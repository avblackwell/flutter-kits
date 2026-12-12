import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import '../widgets/surfaces.dart';

/// The skeuomorphic look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: SkeuoKit.saddle(), home: const MyHome());
/// ```
///
/// Screens sit on a wooden desk. Cards, dialogs, popovers and sheets are
/// stitched leather; primary buttons are brushed brass and secondary ones
/// steel; text fields, tracks and grooves are pressed into the material;
/// progress bars are liquid in a glass tube; calendar days are little paper
/// tiles. Swap the theme for any other kit and the same screens repaint
/// without moving.
///
/// Every surface that carries text is a dark material (wood or leather), so
/// one light text color and one muted color read well everywhere. Paper and
/// metal appear only where the skin also picks the text color drawn on them.
abstract final class SkeuoKit {
  /// Tan saddle leather, brass fittings and a walnut desk.
  static KitThemeData saddle() => fromPalette(const SkeuoThemeData.saddle());

  /// Near-black ebony leather, chrome fittings and a dark desk.
  static KitThemeData ebony() => fromPalette(const SkeuoThemeData.ebony());

  /// Builds a kit theme from any [SkeuoThemeData], so a palette derived with
  /// [SkeuoThemeData.copyWith] carries over to the shared widgets.
  static KitThemeData fromPalette(SkeuoThemeData p) {
    final SkeuoColors s = SkeuoColors(p);
    return KitThemeData(
      name: p.brightness == Brightness.dark
          ? 'Skeuomorphic ebony'
          : 'Skeuomorphic',
      // Text sits on wood and leather in both presets, so the shared theme is
      // dark overall even for the light saddle palette.
      brightness: Brightness.dark,
      skin: SkeuoSkin(p),
      typography: KitTypography(
        fontFamily: p.bodyStyle.fontFamily,
        fontFamilyFallback: p.bodyStyle.fontFamilyFallback,
        medium: FontWeight.w600,
        strong: FontWeight.w700,
      ),
      motion: const KitMotion(
        fast: Duration(milliseconds: 90),
        normal: Duration(milliseconds: 180),
        slow: Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        pulse: Duration(milliseconds: 1600),
      ),
      colors: KitColors(
        background: p.desk,
        foreground: p.engraving,
        card: p.leather,
        cardForeground: p.engraving,
        popover: p.leather,
        popoverForeground: p.engraving,
        primary: p.brassLight,
        primaryForeground: s.etched,
        secondary: p.metalLight,
        secondaryForeground: s.etched,
        muted: p.leatherShade,
        mutedForeground: s.muted,
        accent: p.brassLight,
        accentForeground: s.etched,
        destructive: s.dangerText,
        destructiveForeground: p.engraving,
        border: p.leatherShade,
        input: s.slot,
        ring: p.focus,
        selection: p.highlighter,
      ),
    );
  }
}

/// Colors the skin derives from a [SkeuoThemeData] beyond its own tokens.
@immutable
class SkeuoColors {
  /// Derives the extra colors for [palette].
  const SkeuoColors(this.palette);

  /// The source palette.
  final SkeuoThemeData palette;

  /// Dark text etched into brass, steel and paper.
  Color get etched => Color.lerp(palette.ink, palette.shadow, 0.3)!;

  /// Secondary text on wood and leather.
  Color get muted => Color.lerp(palette.engraving, palette.leather, 0.25)!;

  /// The oxblood leather of destructive buttons, badges and toasts.
  Color get dangerLeather =>
      Color.lerp(palette.leather, const Color(0xFF8E1F18), 0.75)!;

  /// Error text on wood and leather.
  Color get dangerText =>
      Color.lerp(palette.engraving, const Color(0xFFE5452F), 0.4)!;

  /// Error text etched into brass or paper.
  Color get dangerEtched => const Color(0xFF8E1F18);

  /// The bottom of a groove pressed into the leather.
  Color get groove => Color.lerp(palette.leatherShade, palette.shadow, 0.45)!;

  /// The floor of a text-field slot.
  Color get slot => Color.lerp(palette.leatherShade, palette.shadow, 0.25)!;
}

/// The painter behind [SkeuoKit]: stitched leather, brushed brass and steel,
/// pressed-in grooves, glass tubes and indicator lamps.
///
/// It reuses the kit's own [LeatherPainter], [PaperPainter],
/// [BrushedMetalPainter] and [paintInnerShadow], so the shared widgets look
/// like the kit's own `Skeuo*` widgets.
class SkeuoSkin extends KitSkin {
  /// Creates the skin for a skeuomorphic palette.
  const SkeuoSkin(this.palette);

  /// The palette every texture is drawn with.
  final SkeuoThemeData palette;

  SkeuoColors get _c => SkeuoColors(palette);

  double _radius(KitPart part) {
    final double r = palette.radius;
    return switch (part) {
      KitPart.card ||
      KitPart.dialog ||
      KitPart.popover ||
      KitPart.sheet ||
      KitPart.toast ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.alertDestructive ||
      KitPart.table ||
      KitPart.sidebar => r,
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.buttonDestructive ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.input ||
      KitPart.tabList ||
      KitPart.tab ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.skeleton => r * 0.8,
      KitPart.dialogHeader ||
      KitPart.tooltip ||
      KitPart.menuItem ||
      KitPart.menubarItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.accordionTrigger ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.kbd => r * 0.5,
      KitPart.checkbox ||
      KitPart.badgePrimary ||
      KitPart.badgeSecondary ||
      KitPart.badgeOutline ||
      KitPart.badgeDestructive => 4,
      KitPart.radio ||
      KitPart.avatar ||
      KitPart.switchThumb ||
      KitPart.sliderThumb ||
      KitPart.carouselIndicator ||
      KitPart.switchTrack ||
      KitPart.sliderTrack ||
      KitPart.sliderRange ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.sheetHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton ||
      KitPart.resizeHandle => 999,
      KitPart.page ||
      KitPart.separator ||
      KitPart.link ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.tableRow ||
      KitPart.calendarRange => 0,
    };
  }

  BorderRadius _br(KitPart part) => BorderRadius.circular(_radius(part));

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator => const CircleBorder(),
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.sheetHandle ||
    KitPart.scrollbarTrack ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton ||
    KitPart.resizeHandle => const StadiumBorder(),
    KitPart.page ||
    KitPart.card ||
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
    KitPart.separator ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.tooltip ||
    KitPart.popover ||
    KitPart.menuItem ||
    KitPart.dialog ||
    KitPart.dialogHeader ||
    KitPart.skeleton ||
    KitPart.link ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar ||
    KitPart.menubarItem ||
    KitPart.sheet ||
    KitPart.toast ||
    KitPart.accordionTrigger ||
    KitPart.sidebar ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.table ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.calendarRange ||
    KitPart.kbd => RoundedRectangleBorder(borderRadius: _br(part)),
  };

  // ------------------------------------------------------------ materials

  /// A raised object: drop shadows under [child], clipped to [radius].
  Widget _raised(BorderRadius radius, double elevation, Widget child) =>
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: elevation <= 0
              ? null
              : raisedShadows(palette, elevation: elevation),
        ),
        child: child,
      );

  Widget _leather(
    KitPart part, {
    Color? color,
    bool stitched = true,
    double elevation = 0,
    Color? overlay,
  }) {
    final BorderRadius r = _br(part);
    return _raised(
      r,
      elevation,
      CustomPaint(
        painter: LeatherPainter(
          theme: palette,
          borderRadius: r,
          color: color,
          stitched: stitched,
        ),
        foregroundPainter: _FillPainter(r, overlay),
      ),
    );
  }

  Widget _metal(
    KitPart part, {
    bool brass = false,
    double elevation = 0,
    Color? overlay,
  }) {
    final BorderRadius r = _br(part);
    return _raised(
      r,
      elevation,
      CustomPaint(
        painter: BrushedMetalPainter(
          theme: palette,
          borderRadius: r,
          brass: brass,
        ),
        foregroundPainter: _FillPainter(r, overlay),
      ),
    );
  }

  Widget _paper(KitPart part, {double elevation = 0, Color? overlay}) {
    final BorderRadius r = _br(part);
    return _raised(
      r,
      elevation,
      CustomPaint(
        painter: PaperPainter(theme: palette, borderRadius: r),
        foregroundPainter: _FillPainter(r, overlay),
      ),
    );
  }

  Widget _well(
    KitPart part,
    Color fill, {
    double depth = 1,
    Color? border,
    Color? glow,
  }) => CustomPaint(
    painter: _WellPainter(
      palette: palette,
      radius: _br(part),
      fill: fill,
      depth: depth,
      border: border,
      glow: glow,
    ),
  );

  Widget _fill(KitPart part, Color? color) =>
      CustomPaint(painter: _FillPainter(_br(part), color));

  /// The overlay a raised control wears while hovered or pressed.
  Color? _pressOverlay(bool hovered, bool pressed) => pressed
      ? palette.shadow.withValues(alpha: 0.22)
      : hovered
      ? palette.sheen.withValues(alpha: 0.08)
      : null;

  Color? _hoverSheen(bool hovered, bool pressed) => pressed
      ? palette.shadow.withValues(alpha: 0.18)
      : hovered
      ? palette.sheen.withValues(alpha: 0.07)
      : null;

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool error = spec.has(WidgetState.error);
    final bool disabled = spec.has(WidgetState.disabled);
    final double lift = pressed || disabled ? 0.25 : 0.9;
    final Color? press = _pressOverlay(hovered, pressed);
    final SkeuoColors c = _c;
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => SkeuoTheme(data: palette, child: const SkeuoDesk()),
      KitPart.card => _leather(p, elevation: 1),
      KitPart.buttonPrimary => _metal(
        p,
        brass: true,
        elevation: lift,
        overlay: press,
      ),
      KitPart.buttonSecondary => _metal(p, elevation: lift, overlay: press),
      KitPart.buttonDestructive => _leather(
        p,
        color: c.dangerLeather,
        stitched: false,
        elevation: lift,
        overlay: press,
      ),
      KitPart.buttonOutline => CustomPaint(
        painter: _SeamPainter(
          palette: palette,
          radius: _br(p),
          fill: _hoverSheen(hovered, pressed),
        ),
      ),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        pressed
            ? _well(p, palette.shadow.withValues(alpha: 0.12), depth: 0.6)
            : _fill(p, hovered ? palette.sheen.withValues(alpha: 0.08) : null),
      // A latching button: pushed into the leather while on.
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _well(p, c.groove.withValues(alpha: 0.7), depth: 0.8)
            : _fill(p, hovered ? palette.sheen.withValues(alpha: 0.08) : null),
      KitPart.badgePrimary => _metal(p, brass: true, elevation: 0.3),
      KitPart.badgeSecondary => _metal(p, elevation: 0.3),
      KitPart.badgeOutline => CustomPaint(
        painter: _SeamPainter(palette: palette, radius: _br(p), fine: true),
      ),
      KitPart.badgeDestructive => _leather(
        p,
        color: c.dangerLeather,
        stitched: false,
        elevation: 0.3,
      ),
      KitPart.alert || KitPart.statusField => _leather(
        p,
        color: Color.lerp(palette.leather, palette.leatherShade, 0.35),
      ),
      KitPart.alertDestructive => _leather(
        p,
        color: Color.lerp(palette.leatherShade, c.dangerLeather, 0.6),
      ),
      KitPart.input => _well(p, c.slot, border: error ? c.dangerText : null),
      KitPart.checkbox => CustomPaint(
        painter: _CheckboxPainter(
          palette: palette,
          pressed: pressed,
          error: error ? c.dangerText : null,
        ),
      ),
      KitPart.radio => CustomPaint(
        painter: _RadioPainter(
          palette: palette,
          pressed: pressed,
          lit: selected && !disabled,
        ),
      ),
      KitPart.switchTrack => _well(
        p,
        selected ? Color.lerp(c.groove, palette.lampOn, 0.45)! : c.groove,
        glow: selected ? palette.lampOn : null,
      ),
      KitPart.switchThumb => CustomPaint(
        painter: _KnobPainter(palette: palette, pressed: pressed),
      ),
      KitPart.sliderTrack => _well(p, c.groove),
      KitPart.sliderRange => _metal(p, brass: true),
      KitPart.sliderThumb => CustomPaint(
        painter: _KnobPainter(palette: palette, pressed: pressed, knurl: true),
      ),
      KitPart.progressTrack => CustomPaint(painter: _TubePainter(palette)),
      KitPart.progressIndicator => CustomPaint(
        painter: _LiquidPainter(palette),
      ),
      KitPart.separator => CustomPaint(painter: _EngravedLinePainter(palette)),
      KitPart.tabList => _well(p, c.groove.withValues(alpha: 0.8), depth: 0.8),
      KitPart.tab =>
        selected
            ? _leather(p, stitched: false, elevation: 0.5)
            : _fill(p, _hoverSheen(hovered, pressed)),
      // A paper tag tied to the control.
      KitPart.tooltip => _paper(p, elevation: 0.8),
      KitPart.popover => _leather(p, elevation: 1.6),
      KitPart.menuItem =>
        hovered || pressed ? _metal(p, brass: true) : const SizedBox.shrink(),
      KitPart.dialog => _leather(p, elevation: 2.2),
      // A brass nameplate riveted across the top of the leather.
      KitPart.dialogHeader => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _metal(p, brass: true, elevation: 0.4),
            CustomPaint(painter: _RivetPainter(palette)),
          ],
        ),
      ),
      KitPart.avatar => CustomPaint(painter: _MedallionPainter(palette)),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.45 * spec.animation,
        child: _well(p, c.groove.withValues(alpha: 0.75), depth: 0.6),
      ),
      KitPart.link => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _leather(p, stitched: false, elevation: 0.6),
      KitPart.menubarItem =>
        selected || pressed
            ? _well(p, c.groove.withValues(alpha: 0.6), depth: 0.7)
            : _fill(p, hovered ? palette.sheen.withValues(alpha: 0.08) : null),
      KitPart.sheet => _leather(p, elevation: 2.2),
      KitPart.sheetHandle => _well(p, c.groove),
      KitPart.toast => _leather(
        p,
        color: error ? c.dangerLeather : null,
        elevation: 1.6,
      ),
      KitPart.accordionTrigger => _fill(p, _hoverSheen(hovered, pressed)),
      KitPart.sidebar => _leather(
        p,
        color: Color.lerp(palette.leather, palette.leatherShade, 0.45),
      ),
      KitPart.navItem || KitPart.listItem =>
        selected
            ? _metal(p, brass: true, elevation: 0.3, overlay: press)
            : _fill(p, _hoverSheen(hovered, pressed)),
      // A ledger pane pressed into the leather.
      KitPart.table => _well(p, c.groove.withValues(alpha: 0.55), depth: 0.8),
      KitPart.tableHeader || KitPart.tableColumnHeader => CustomPaint(
        painter: _RulePainter(
          line: palette.stitch.withValues(alpha: 0.55),
          fill: palette.shadow.withValues(alpha: 0.18),
        ),
      ),
      KitPart.tableRow => CustomPaint(
        painter: _RulePainter(
          line: palette.shadow.withValues(alpha: 0.35),
          highlight: palette.sheen.withValues(alpha: 0.06),
          fill: selected
              ? palette.highlighter
              : (hovered ? palette.sheen.withValues(alpha: 0.05) : null),
        ),
      ),
      // Days are little tear-off paper tiles; the chosen one is brass.
      // Tiles sit a little inside their cell so a selected range shows
      // between them.
      KitPart.calendarDay => Padding(
        padding: const EdgeInsets.all(1.5),
        child: selected
            ? _metal(p, brass: true, elevation: 0.3, overlay: press)
            : _paper(p, elevation: 0.3, overlay: press),
      ),
      KitPart.calendarToday => Padding(
        padding: const EdgeInsets.all(1.5),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (selected)
              _metal(p, brass: true, elevation: 0.3, overlay: press)
            else
              _paper(p, elevation: 0.3, overlay: press),
            CustomPaint(painter: _InkCirclePainter(palette.paperMargin)),
          ],
        ),
      ),
      KitPart.calendarRange => ColoredBox(
        color: Color.lerp(palette.brassLight, palette.brassDark, 0.3)!,
      ),
      KitPart.carouselIndicator => CustomPaint(
        painter: _LampPainter(palette, lit: selected),
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: _ResizeGroovePainter(
          palette,
          active: hovered || pressed || spec.has(WidgetState.focused),
        ),
      ),
      KitPart.scrollbarTrack => _well(p, c.groove, depth: 0.8),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => CustomPaint(
        painter: _ScrollThumbPainter(palette, active: hovered || pressed),
      ),
      KitPart.kbd => _metal(p, elevation: 0.5),
    };
    return disabled ? Opacity(opacity: 0.55, child: painted) : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final SkeuoColors c = _c;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool error = spec.has(WidgetState.error);
    final Color color = switch (spec.part) {
      // Etched into brass, steel or paper.
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.badgePrimary ||
      KitPart.badgeSecondary ||
      KitPart.checkbox ||
      KitPart.tooltip ||
      KitPart.dialogHeader ||
      KitPart.kbd ||
      KitPart.sliderRange ||
      KitPart.switchThumb ||
      KitPart.sliderThumb ||
      KitPart.progressIndicator ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => c.etched,
      KitPart.calendarDay || KitPart.calendarToday => c.etched,
      KitPart.menuItem =>
        hovered || pressed
            ? (error ? c.dangerEtched : c.etched)
            : (error ? c.dangerText : palette.engraving),
      KitPart.navItem ||
      KitPart.listItem => selected ? c.etched : palette.engraving,
      KitPart.radio || KitPart.carouselIndicator => palette.lampOn,
      KitPart.alertDestructive => c.dangerText,
      KitPart.link => palette.brassLight,
      KitPart.toggle || KitPart.toolbarButton =>
        selected || hovered || pressed ? palette.engraving : c.muted,
      KitPart.tab => selected || hovered ? palette.engraving : c.muted,
      KitPart.tableHeader || KitPart.tableColumnHeader => c.muted,
      // A selected row is washed with the highlighter; on the saddle's
      // yellow that needs dark ink, on the ebony's blue the light engraving.
      KitPart.tableRow when selected =>
        Color.alphaBlend(
                  palette.highlighter,
                  palette.leather,
                ).computeLuminance() >
                0.3
            ? palette.ink
            : palette.engraving,
      // Debossed into wood or leather.
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.buttonDestructive ||
      KitPart.badgeOutline ||
      KitPart.badgeDestructive ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.switchTrack ||
      KitPart.sliderTrack ||
      KitPart.progressTrack ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.avatar ||
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.menubarItem ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.toast ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableRow ||
      KitPart.calendarRange ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack => palette.engraving,
    };
    return spec.has(WidgetState.disabled)
        ? color.withValues(alpha: color.a * 0.55)
        : color;
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    const double gap = 3;
    final ShapeBorder base = shape(theme, part);
    final BorderSide side = BorderSide(color: palette.focus, width: 2);
    final ShapeBorder ring = switch (base) {
      RoundedRectangleBorder(:final BorderRadiusGeometry borderRadius) =>
        RoundedRectangleBorder(
          borderRadius: borderRadius.add(BorderRadius.circular(gap)),
          side: side,
        ),
      final OutlinedBorder o => o.copyWith(side: side),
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
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: ring,
              shadows: <BoxShadow>[
                // Outer only, so the glow never tints the control itself.
                BoxShadow(
                  color: palette.focus.withValues(alpha: 0.45),
                  blurRadius: 6,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Color barrier(KitThemeData theme) => palette.shadow.withValues(alpha: 0.55);

  @override
  double get glyphStrokeWidth => 2.2;

  @override
  bool operator ==(Object other) =>
      other is SkeuoSkin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

// ------------------------------------------------------------------ painters

RRect _rrect(BorderRadius radius, Size size) =>
    radius.toRRect(Offset.zero & size);

class _FillPainter extends CustomPainter {
  const _FillPainter(this.radius, this.color);

  final BorderRadius radius;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final Color? c = color;
    if (c != null) {
      canvas.drawRRect(_rrect(radius, size), Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      old.radius != radius || old.color != color;
}

/// A recess pressed into the surface: a floor, an inner shadow and a light
/// lip along the bottom edge.
class _WellPainter extends CustomPainter {
  const _WellPainter({
    required this.palette,
    required this.radius,
    required this.fill,
    required this.depth,
    this.border,
    this.glow,
  });

  final SkeuoThemeData palette;
  final BorderRadius radius;
  final Color fill;
  final double depth;
  final Color? border;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = _rrect(radius, size);
    canvas
      ..drawRRect(
        rrect.shift(const Offset(0, 1)),
        Paint()..color = palette.sheen.withValues(alpha: 0.12 * depth),
      )
      ..drawRRect(rrect, Paint()..color = fill);
    final Color? g = glow;
    if (g != null) {
      canvas
        ..save()
        ..clipRRect(rrect)
        ..drawRRect(
          rrect.deflate(2),
          Paint()
            ..color = g.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..restore();
    }
    paintInnerShadow(
      canvas,
      rrect,
      color: palette.shadow.withValues(alpha: 0.7 * depth),
      blurRadius: 2 + 2 * depth,
      offset: Offset(0, 1 + 1.5 * depth),
    );
    final Color? b = border;
    if (b != null) {
      canvas.drawRRect(
        rrect.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = b,
      );
    }
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.palette != palette ||
      old.radius != radius ||
      old.fill != fill ||
      old.depth != depth ||
      old.border != border ||
      old.glow != glow;
}

/// A stitched seam around the edge of the box, with no fill: the outline
/// button and badge.
class _SeamPainter extends CustomPainter {
  const _SeamPainter({
    required this.palette,
    required this.radius,
    this.fill,
    this.fine = false,
  });

  final SkeuoThemeData palette;
  final BorderRadius radius;
  final Color? fill;
  final bool fine;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = _rrect(radius, size);
    final Color? f = fill;
    if (f != null) {
      canvas.drawRRect(rrect, Paint()..color = f);
    }
    // A shallow crease where the edge is folded under.
    paintInnerShadow(
      canvas,
      rrect,
      color: palette.shadow.withValues(alpha: 0.35),
      blurRadius: 1.5,
      offset: const Offset(0, 1),
    );
    final SkeuoThemeData thread = fine
        ? palette.copyWith(stitchLength: 3, stitchGap: 2, stitchWidth: 1)
        : palette.copyWith(stitchLength: 4, stitchGap: 3, stitchWidth: 1.4);
    final double inset = fine ? 2 : 3.5;
    if (size.shortestSide > inset * 2 + 2) {
      paintStitches(canvas, Path()..addRRect(rrect.deflate(inset)), thread);
    }
  }

  @override
  bool shouldRepaint(_SeamPainter old) =>
      old.palette != palette ||
      old.radius != radius ||
      old.fill != fill ||
      old.fine != fine;
}

/// A brass-framed paper well, as the kit's own checkbox.
class _CheckboxPainter extends CustomPainter {
  const _CheckboxPainter({
    required this.palette,
    required this.pressed,
    this.error,
  });

  final SkeuoThemeData palette;
  final bool pressed;
  final Color? error;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect outer = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    final RRect well = outer.deflate(2.5);
    canvas
      ..drawRRect(
        outer.shift(const Offset(0, 1)),
        Paint()..color = palette.shadow.withValues(alpha: 0.35),
      )
      ..drawRRect(
        outer,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[palette.brassDark, palette.brassLight],
          ).createShader(rect),
      )
      ..drawRRect(well, Paint()..color = palette.paper);
    paintInnerShadow(
      canvas,
      well,
      color: palette.shadow.withValues(alpha: pressed ? 0.75 : 0.5),
      blurRadius: pressed ? 4 : 2.5,
    );
    final Color? e = error;
    if (e != null) {
      canvas.drawRRect(
        outer.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = e,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckboxPainter old) =>
      old.palette != palette || old.pressed != pressed || old.error != error;
}

/// A brass ring around a dark socket; the shared widget drops a lamp-colored
/// dot into it, and this painter adds the glow around that dot.
class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.palette,
    required this.pressed,
    required this.lit,
  });

  final SkeuoThemeData palette;
  final bool pressed;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect outer = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c.translate(0, 1),
        r,
        Paint()..color = palette.shadow.withValues(alpha: 0.35),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[palette.brassLight, palette.brassDark],
          ).createShader(outer),
      )
      ..drawCircle(c, r * 0.76, Paint()..color = palette.leatherShade);
    paintInnerShadow(
      canvas,
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: c, radius: r * 0.76),
        Radius.circular(r),
      ),
      color: palette.shadow.withValues(alpha: 0.8),
      blurRadius: pressed ? 4 : 2,
    );
    if (lit) {
      canvas.drawCircle(
        c,
        r * 0.5,
        Paint()
          ..color = palette.lampOn.withValues(alpha: 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.3),
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.palette != palette || old.pressed != pressed || old.lit != lit;
}

/// A domed steel knob; with [knurl], a ring of grip ridges around the rim.
class _KnobPainter extends CustomPainter {
  const _KnobPainter({
    required this.palette,
    required this.pressed,
    this.knurl = false,
  });

  final SkeuoThemeData palette;
  final bool pressed;
  final bool knurl;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c.translate(0, pressed ? 1 : 2),
        r,
        Paint()
          ..color = palette.shadow.withValues(alpha: 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, pressed ? 1 : 2.5),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.45),
            colors: <Color>[
              palette.sheen,
              palette.metalLight,
              palette.metalDark,
            ],
            stops: const <double>[0, 0.35, 1],
          ).createShader(rect),
      );
    if (knurl) {
      final Paint ridge = Paint()
        ..strokeWidth = 1
        ..color = palette.shadow.withValues(alpha: 0.28);
      const int ridges = 18;
      for (int i = 0; i < ridges; i++) {
        final double a = i * 2 * math.pi / ridges;
        canvas.drawLine(
          c + Offset.fromDirection(a, r * 0.72),
          c + Offset.fromDirection(a, r * 0.95),
          ridge,
        );
      }
      canvas.drawCircle(
        c,
        r * 0.62,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[palette.metalLight, palette.metalDark],
          ).createShader(Rect.fromCircle(center: c, radius: r * 0.62)),
      );
    }
    canvas.drawCircle(
      c,
      r - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = palette.shadow.withValues(alpha: 0.35),
    );
    if (pressed) {
      canvas.drawCircle(
        c,
        r,
        Paint()..color = palette.shadow.withValues(alpha: 0.15),
      );
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.palette != palette || old.pressed != pressed || old.knurl != knurl;
}

/// The brass mount and empty glass bore of a progress tube.
class _TubePainter extends CustomPainter {
  const _TubePainter(this.palette);

  final SkeuoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect tube = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final RRect bore = tube.deflate(math.min(3, size.height / 4));
    canvas
      ..drawRRect(
        tube.shift(const Offset(0, 1.5)),
        Paint()..color = palette.shadow.withValues(alpha: 0.45),
      )
      ..drawRRect(
        tube,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[palette.brassLight, palette.brassDark],
          ).createShader(tube.outerRect),
      )
      ..drawRRect(
        bore,
        Paint()..color = Color.lerp(palette.paper, palette.shadow, 0.15)!,
      );
    paintInnerShadow(
      canvas,
      bore,
      color: palette.shadow.withValues(alpha: 0.45),
      blurRadius: 2.5,
    );
  }

  @override
  bool shouldRepaint(_TubePainter old) => old.palette != palette;
}

/// The liquid in the progress tube, with a rounded meniscus and glare.
class _LiquidPainter extends CustomPainter {
  const _LiquidPainter(this.palette);

  final SkeuoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = math.min(3, size.height / 4);
    final Rect bore = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    if (bore.width <= 0 || bore.height <= 0) {
      return;
    }
    final Color liquid = palette.liquid;
    final RRect body = RRect.fromRectAndRadius(
      bore,
      Radius.circular(bore.height / 2),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(liquid, palette.sheen, 0.35)!,
            liquid,
            Color.lerp(liquid, palette.shadow, 0.35)!,
          ],
        ).createShader(bore),
    );
    final Rect glare = Rect.fromLTWH(
      bore.left + bore.height / 2,
      bore.top + bore.height * 0.15,
      math.max(0, bore.width - bore.height),
      bore.height * 0.25,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(glare, Radius.circular(glare.height)),
      Paint()..color = palette.sheen.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_LiquidPainter old) => old.palette != palette;
}

/// A groove cut along the longer side: a shadow line with a light lip.
class _EngravedLinePainter extends CustomPainter {
  const _EngravedLinePainter(this.palette);

  final SkeuoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bool horizontal = size.width >= size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = palette.shadow.withValues(alpha: 0.55),
    );
    // The lip sits one pixel below (or beside) the groove; it paints
    // outside the box and takes no layout space.
    canvas.drawRect(
      (horizontal ? const Offset(0, 1) : const Offset(1, 0)) & size,
      Paint()..color = palette.sheen.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(_EngravedLinePainter old) => old.palette != palette;
}

/// A ruled line along the bottom of a table row, over an optional fill.
class _RulePainter extends CustomPainter {
  const _RulePainter({required this.line, this.highlight, this.fill});

  final Color line;
  final Color? highlight;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Color? f = fill;
    if (f != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = f);
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = line,
    );
    final Color? h = highlight;
    if (h != null) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height, size.width, 1),
        Paint()..color = h,
      );
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.line != line || old.highlight != highlight || old.fill != fill;
}

/// Four small rivets near the corners of a nameplate.
class _RivetPainter extends CustomPainter {
  const _RivetPainter(this.palette);

  final SkeuoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 40 || size.height < 16) {
      return;
    }
    const double r = 2.2;
    const double m = 6;
    for (final Offset o in <Offset>[
      const Offset(m, m),
      Offset(size.width - m, m),
      Offset(m, size.height - m),
      Offset(size.width - m, size.height - m),
    ]) {
      canvas
        ..drawCircle(
          o.translate(0, 0.8),
          r,
          Paint()..color = palette.shadow.withValues(alpha: 0.5),
        )
        ..drawCircle(
          o,
          r,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.4, -0.4),
              colors: <Color>[palette.sheen, palette.brassDark],
            ).createShader(Rect.fromCircle(center: o, radius: r)),
        );
    }
  }

  @override
  bool shouldRepaint(_RivetPainter old) => old.palette != palette;
}

/// A brass bezel around a dark leather disc.
class _MedallionPainter extends CustomPainter {
  const _MedallionPainter(this.palette);

  final SkeuoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    final double inner = math.max(0, r - math.max(2, r * 0.12));
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[palette.brassLight, palette.brassDark],
          ).createShader(rect),
      )
      ..drawCircle(
        c,
        inner,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[palette.leather, palette.leatherShade],
          ).createShader(rect),
      );
    paintInnerShadow(
      canvas,
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: c, radius: inner),
        Radius.circular(inner),
      ),
      color: palette.shadow.withValues(alpha: 0.6),
      blurRadius: 2,
    );
  }

  @override
  bool shouldRepaint(_MedallionPainter old) => old.palette != palette;
}

/// A hand-drawn ink circle, marking today on a calendar tile.
class _InkCirclePainter extends CustomPainter {
  const _InkCirclePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(size.shortestSide * 0.14);
    canvas.drawOval(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_InkCirclePainter old) => old.color != color;
}

/// A round indicator lamp, lit or dark.
class _LampPainter extends CustomPainter {
  const _LampPainter(this.palette, {required this.lit});

  final SkeuoThemeData palette;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Color color = lit ? palette.lampOn : palette.lampOff;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    if (lit) {
      canvas.drawCircle(
        c,
        r * 1.5,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
      );
    }
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: <Color>[
              Color.lerp(color, palette.sheen, lit ? 0.6 : 0.25)!,
              color,
              Color.lerp(color, palette.shadow, 0.45)!,
            ],
            stops: const <double>[0, 0.55, 1],
          ).createShader(rect),
      )
      ..drawCircle(
        c,
        r - 0.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = palette.shadow.withValues(alpha: 0.5),
      );
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      old.palette != palette || old.lit != lit;
}

/// A groove down the middle of a resize handle with a brass grip.
class _ResizeGroovePainter extends CustomPainter {
  const _ResizeGroovePainter(this.palette, {required this.active});

  final SkeuoThemeData palette;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final bool vertical = size.height >= size.width;
    final Offset c = size.center(Offset.zero);
    final Rect line = vertical
        ? Rect.fromLTWH(c.dx - 1, 0, 2, size.height)
        : Rect.fromLTWH(0, c.dy - 1, size.width, 2);
    canvas
      ..drawRect(line, Paint()..color = palette.shadow.withValues(alpha: 0.6))
      ..drawRect(
        line.shift(vertical ? const Offset(1.5, 0) : const Offset(0, 1.5)),
        Paint()..color = palette.sheen.withValues(alpha: 0.12),
      );
    if (!active) {
      return;
    }
    final double w = math.min(size.shortestSide, 8);
    final Rect grip = Rect.fromCenter(
      center: c,
      width: vertical ? w : 24,
      height: vertical ? 24 : w,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(grip, Radius.circular(w / 2)),
      Paint()
        ..shader = LinearGradient(
          begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
          end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
          colors: <Color>[palette.brassLight, palette.brassDark],
        ).createShader(grip),
    );
  }

  @override
  bool shouldRepaint(_ResizeGroovePainter old) =>
      old.palette != palette || old.active != active;
}

/// The brass scrollbar thumb with three grip ridges.
class _ScrollThumbPainter extends CustomPainter {
  const _ScrollThumbPainter(this.palette, {required this.active});

  final SkeuoThemeData palette;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final bool vertical = size.height >= size.width;
    final Rect thumb = (Offset.zero & size).deflate(
      math.min(2, size.shortestSide / 4),
    );
    if (thumb.isEmpty) {
      return;
    }
    final RRect r = RRect.fromRectAndRadius(
      thumb,
      Radius.circular(thumb.shortestSide / 2),
    );
    canvas
      ..drawRRect(
        r.shift(const Offset(0, 1.5)),
        Paint()..color = palette.shadow.withValues(alpha: 0.5),
      )
      ..drawRRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
            end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
            colors: <Color>[
              palette.brassDark,
              active ? palette.sheen : palette.brassLight,
              palette.brassDark,
            ],
            stops: const <double>[0, 0.4, 1],
          ).createShader(thumb),
      );
    if (thumb.longestSide < 16) {
      return;
    }
    final Paint grip = Paint()..strokeWidth = 1;
    final Offset c = thumb.center;
    for (int i = -1; i <= 1; i++) {
      final double d = i * 4;
      final Offset a = vertical
          ? Offset(thumb.left + 3, c.dy + d)
          : Offset(c.dx + d, thumb.top + 3);
      final Offset b = vertical
          ? Offset(thumb.right - 3, c.dy + d)
          : Offset(c.dx + d, thumb.bottom - 3);
      final Offset lip = vertical ? const Offset(0, 1) : const Offset(1, 0);
      canvas
        ..drawLine(a, b, grip..color = palette.shadow.withValues(alpha: 0.45))
        ..drawLine(
          a + lip,
          b + lip,
          grip..color = palette.sheen.withValues(alpha: 0.5),
        );
    }
  }

  @override
  bool shouldRepaint(_ScrollThumbPainter old) =>
      old.palette != palette || old.active != active;
}
