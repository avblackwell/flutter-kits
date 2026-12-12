import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/glass_background.dart';
import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// The glass look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: GlassKit.light(), home: const MyHome());
/// ```
///
/// Panels (cards, dialogs, popovers, tooltips, alerts) blur what is behind
/// them; controls are lighter tinted glass on top. The page is a soft,
/// slowly drifting color field so there is something to see through.
abstract final class GlassKit {
  /// Frosted white glass on a pastel backdrop.
  static KitThemeData light({Color? accentColor}) => fromGlass(
    accentColor == null
        ? GlassThemeData.light()
        : GlassThemeData.light(accentColor: accentColor),
  );

  /// Smoky glass on a deep, saturated backdrop.
  static KitThemeData dark({Color? accentColor}) => fromGlass(
    accentColor == null
        ? GlassThemeData.dark()
        : GlassThemeData.dark(accentColor: accentColor),
  );

  /// Builds a kit theme from any [GlassThemeData].
  static KitThemeData fromGlass(GlassThemeData g) {
    final bool dark = g.brightness == Brightness.dark;
    return KitThemeData(
      name: dark ? 'Glass dark' : 'Glass',
      brightness: g.brightness,
      skin: GlassSkin(g),
      motion: KitMotion(
        fast: const Duration(milliseconds: 140),
        normal: g.motionDuration,
        slow: const Duration(milliseconds: 280),
      ),
      typography: KitTypography(
        fontFamily: g.textTheme.body.fontFamily,
        medium: FontWeight.w600,
        strong: FontWeight.w700,
      ),
      colors: KitColors(
        background: dark ? const Color(0xFF0B1020) : const Color(0xFFE9EEFF),
        foreground: g.foregroundColor,
        card: g.surfaceColor,
        cardForeground: g.foregroundColor,
        popover: g.elevatedSurfaceColor,
        popoverForeground: g.foregroundColor,
        primary: g.accentColor,
        primaryForeground: g.onAccentColor,
        secondary: g.surfaceColor,
        secondaryForeground: g.foregroundColor,
        muted: g.surfaceColor,
        mutedForeground: g.secondaryForegroundColor,
        accent: g.highlightColor,
        accentForeground: g.foregroundColor,
        destructive: g.dangerColor,
        destructiveForeground: const Color(0xFFFFFFFF),
        border: g.borderColor,
        input: g.surfaceColor,
        ring: g.focusColor,
        selection: g.accentColor.withValues(alpha: 0.3),
      ),
    );
  }
}

/// The painter behind [GlassKit], built on the kit's own [GlassSurface].
class GlassSkin extends KitSkin {
  /// Creates the skin for a glass theme.
  const GlassSkin(this.glass);

  /// The glass settings: tints, blur, radii and border.
  final GlassThemeData glass;

  double _radius(KitPart part) => switch (part) {
    KitPart.card ||
    KitPart.dialog ||
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive => glass.radiusLarge,
    KitPart.checkbox ||
    KitPart.menuItem ||
    KitPart.tooltip ||
    KitPart.menubarItem ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.calendarDay ||
    KitPart.calendarToday => glass.radiusSmall,
    KitPart.kbd => 6,
    KitPart.sheet ||
    KitPart.sidebar ||
    KitPart.table ||
    KitPart.toast => glass.radiusLarge,
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange => 0,
    _ => glass.radiusMedium,
  };

  bool _round(KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.sheetHandle ||
    KitPart.carouselIndicator ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => true,
    _ => false,
  };

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator => const CircleBorder(),
    _ when _round(part) => const StadiumBorder(),
    _ => RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(_radius(part)),
    ),
  };

  Widget _surface(
    KitPart part, {
    GlassElevation elevation = GlassElevation.flat,
    Color? tint,
    Color? border,
    bool blur = false,
    double sheen = 1,
  }) {
    // Pills and circles use a radius larger than any control is tall.
    final BorderRadius radius = BorderRadius.circular(
      _round(part) ? 999 : _radius(part),
    );
    return GlassTheme(
      data: glass,
      child: GlassSurface(
        borderRadius: radius,
        elevation: elevation,
        tint: tint,
        borderColor: border,
        blur: blur,
        sheen: sheen,
      ),
    );
  }

  Widget _accent(KitPart part, Set<WidgetState> states, Color color) =>
      _surface(
        part,
        tint:
            glass.brightness == Brightness.light &&
                (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)) &&
                !states.contains(WidgetState.pressed)
            // Lightening an accent under white text washes the text out, so
            // on light glass a hovered accent deepens instead.
            ? Color.alphaBlend(
                const Color(0x1F000000),
                color.withValues(alpha: 0.88),
              )
            : glassStateTint(glass, color.withValues(alpha: 0.88), states),
        border: color.withValues(alpha: 0.6),
        sheen: 0.5,
      );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final Set<WidgetState> states = spec.states;
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final KitPart p = spec.part;
    final Color clear = glass.surfaceColor.withValues(alpha: 0);
    final Widget painted = switch (p) {
      KitPart.page => GlassBackground(
        colors: glass.brightness == Brightness.dark
            ? GlassBackground.darkColors
            : GlassBackground.lightColors,
        baseColor: theme.colors.background,
        animate: theme.motion.resolve(context).pulse != Duration.zero,
      ),
      KitPart.card => _surface(p, elevation: GlassElevation.raised, blur: true),
      KitPart.alert || KitPart.statusField => _surface(p, blur: true),
      KitPart.alertDestructive => _surface(
        p,
        blur: true,
        tint: Color.alphaBlend(
          glass.dangerColor.withValues(alpha: 0.12),
          glass.surfaceColor,
        ),
        border: glass.dangerColor.withValues(alpha: 0.7),
      ),
      KitPart.popover || KitPart.dialog || KitPart.tooltip => _surface(
        p,
        elevation: GlassElevation.floating,
        blur: true,
      ),
      KitPart.buttonPrimary => _accent(p, states, glass.accentColor),
      KitPart.buttonDestructive => _accent(p, states, glass.dangerColor),
      KitPart.buttonSecondary => _surface(
        p,
        tint: glassStateTint(glass, glass.surfaceColor, states),
      ),
      KitPart.buttonOutline => _surface(
        p,
        tint: glassStateTint(glass, clear, states),
        sheen: 0.3,
      ),
      KitPart.buttonGhost || KitPart.spinnerButton || KitPart.menuItem =>
        hovered || pressed
            ? _surface(
                p,
                tint: glassStateTint(glass, glass.surfaceColor, states),
                border: clear,
              )
            : const SizedBox.shrink(),
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? _surface(p, tint: glass.elevatedSurfaceColor)
            : hovered
            ? _surface(p, tint: glass.surfaceColor, border: clear)
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _accent(p, states, glass.accentColor),
      KitPart.badgeDestructive => _accent(p, states, glass.dangerColor),
      KitPart.badgeSecondary => _surface(p),
      KitPart.badgeOutline => _surface(p, tint: clear, sheen: 0),
      KitPart.input => _surface(
        p,
        tint: glassStateTint(
          glass,
          glass.surfaceColor,
          states.difference(<WidgetState>{WidgetState.focused}),
        ),
        // On light glass a white rim vanishes against a white card, so
        // fields get a faint ink rim there.
        border: spec.has(WidgetState.error)
            ? glass.dangerColor
            : (glass.brightness == Brightness.light
                  ? glass.foregroundColor.withValues(alpha: 0.16)
                  : null),
      ),
      KitPart.checkbox || KitPart.radio =>
        selected && p == KitPart.checkbox
            ? _accent(p, states, glass.accentColor)
            : _surface(
                p,
                tint: glassStateTint(glass, glass.surfaceColor, states),
                border: spec.has(WidgetState.error) ? glass.dangerColor : null,
              ),
      KitPart.switchTrack =>
        selected
            ? _accent(p, states, glass.accentColor)
            : _surface(
                p,
                tint: glassStateTint(glass, glass.surfaceColor, states),
              ),
      KitPart.switchThumb || KitPart.sliderThumb => _surface(
        p,
        elevation: GlassElevation.raised,
        tint: const Color(0xF2FFFFFF),
      ),
      KitPart.sliderTrack || KitPart.progressTrack => _surface(p),
      KitPart.sliderRange || KitPart.progressIndicator => _accent(
        p,
        const <WidgetState>{},
        glass.accentColor,
      ),
      KitPart.separator => ColoredBox(color: glass.borderColor),
      KitPart.tabList => _surface(p),
      KitPart.tab =>
        selected
            ? _surface(p, tint: glass.elevatedSurfaceColor)
            : hovered
            ? _surface(p, tint: glass.surfaceColor, border: clear)
            : const SizedBox.shrink(),
      KitPart.dialogHeader => const SizedBox.shrink(),
      KitPart.avatar => _surface(p, tint: glass.elevatedSurfaceColor),
      KitPart.skeleton => Opacity(
        opacity: 0.55 + 0.45 * spec.animation,
        child: _surface(p),
      ),
      KitPart.link || KitPart.scrollbarTrack => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sidebar ||
      KitPart.table => _surface(p, blur: true),
      KitPart.menubarItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.accordionTrigger =>
        selected
            ? _surface(p, tint: glass.elevatedSurfaceColor)
            : hovered || pressed
            ? _surface(p, tint: glass.surfaceColor, border: clear)
            : const SizedBox.shrink(),
      KitPart.sheet => _surface(
        p,
        elevation: GlassElevation.floating,
        blur: true,
      ),
      KitPart.sheetHandle => _surface(p, tint: glass.elevatedSurfaceColor),
      KitPart.toast =>
        spec.has(WidgetState.error)
            ? _surface(
                p,
                elevation: GlassElevation.floating,
                blur: true,
                tint: Color.alphaBlend(
                  glass.dangerColor.withValues(alpha: 0.18),
                  glass.elevatedSurfaceColor,
                ),
                border: glass.dangerColor.withValues(alpha: 0.7),
              )
            : _surface(p, elevation: GlassElevation.floating, blur: true),
      KitPart.tableHeader || KitPart.tableColumnHeader => _line(),
      KitPart.tableRow => _line(
        fill: selected
            ? glass.accentColor.withValues(alpha: 0.16)
            : (hovered ? glass.surfaceColor : null),
      ),
      KitPart.calendarDay =>
        selected
            ? _accent(p, states, glass.accentColor)
            : hovered
            ? _surface(p, tint: glass.surfaceColor, border: clear)
            : const SizedBox.shrink(),
      KitPart.calendarToday =>
        selected
            ? _accent(p, states, glass.accentColor)
            : _surface(p, tint: glass.elevatedSurfaceColor),
      KitPart.calendarRange => ColoredBox(
        color: glass.accentColor.withValues(alpha: 0.18),
      ),
      KitPart.carouselIndicator =>
        selected
            ? _accent(p, const <WidgetState>{}, glass.accentColor)
            : _surface(p, tint: glass.elevatedSurfaceColor),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hovered || pressed ? glass.accentColor : glass.borderColor,
          thickness: hovered || pressed ? 2 : 1,
        ),
      ),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => Padding(
        padding: const EdgeInsets.all(2),
        child: _surface(
          p,
          tint: hovered || pressed
              ? glass.elevatedSurfaceColor
              : glass.surfaceColor,
        ),
      ),
      KitPart.kbd => _surface(p, tint: glass.surfaceColor, sheen: 0.4),
    };
    return Opacity(opacity: glassOpacityFor(states), child: painted);
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final bool selected = spec.has(WidgetState.selected);
    final Color color = switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.badgePrimary ||
      KitPart.sliderRange ||
      KitPart.progressIndicator => glass.onAccentColor,
      KitPart.checkbox =>
        selected ? glass.onAccentColor : glass.foregroundColor,
      KitPart.switchTrack => glass.onAccentColor,
      // White on the soft red is too faint on dark glass.
      KitPart.buttonDestructive || KitPart.badgeDestructive =>
        glass.brightness == Brightness.dark
            ? glass.onAccentColor
            : const Color(0xFFFFFFFF),
      KitPart.radio || KitPart.link => glass.accentColor,
      KitPart.menuItem when spec.has(WidgetState.error) => glass.dangerColor,
      KitPart.calendarDay || KitPart.calendarToday =>
        selected ? glass.onAccentColor : glass.foregroundColor,
      KitPart.navItem || KitPart.listItem || KitPart.menubarItem =>
        selected || spec.has(WidgetState.hovered)
            ? glass.foregroundColor
            : glass.secondaryForegroundColor,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader => glass.secondaryForegroundColor,
      KitPart.kbd => glass.foregroundColor,
      KitPart.tab || KitPart.toggle =>
        selected ? glass.foregroundColor : glass.secondaryForegroundColor,
      // Toolbar buttons are commands, not choices: always full strength.
      KitPart.toolbarButton => glass.foregroundColor,
      KitPart.avatar => glass.foregroundColor,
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
      // Red text over a colorful, blurred backdrop is hard to read, so the
      // error alert keeps normal text and shows its state in the red rim.
      KitPart.alertDestructive ||
      KitPart.input ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.tooltip ||
      KitPart.popover ||
      KitPart.menuItem ||
      KitPart.dialog ||
      KitPart.dialogHeader ||
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.toast ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableRow ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => glass.foregroundColor,
    };
    if (!spec.has(WidgetState.disabled)) return color;
    // A disabled accent fill fades towards the backdrop, so white text on it
    // would fade into it too. Disabled accent parts use dimmed ink instead.
    final bool onAccent =
        color == glass.onAccentColor || color == const Color(0xFFFFFFFF);
    final Color base = onAccent ? glass.foregroundColor : color;
    return base.withValues(alpha: base.a * 0.6);
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    const double gap = 3;
    final double radius = _round(part) ? 999 : _radius(part) + gap;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: -gap,
          top: -gap,
          right: -gap,
          bottom: -gap,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(radius),
                side: BorderSide(
                  color: glass.focusColor.withValues(alpha: 0.85),
                  width: 2,
                ),
              ),
              shadows: <BoxShadow>[
                BoxShadow(
                  color: glass.focusColor.withValues(alpha: 0.35),
                  blurRadius: 8,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _line({Color? fill}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border(bottom: BorderSide(color: glass.borderColor)),
    ),
  );

  @override
  Color barrier(KitThemeData theme) => glass.barrierColor;

  @override
  double get glyphStrokeWidth => 2;

  @override
  bool operator ==(Object other) => other is GlassSkin && other.glass == glass;

  @override
  int get hashCode => glass.hashCode;
}
