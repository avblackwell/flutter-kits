import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/clay_decoration.dart';
import '../theme/clay_theme_data.dart';
import '../widgets/clay_button.dart' show clayDepthFor;

/// The soft clay look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: ClayKit.light(), home: const MyHome());
/// ```
///
/// Buttons, cards and popovers are puffy clay that sinks when pressed;
/// fields, tracks and wells are debossed into the same material. Every part
/// is painted with the kit's own [ClayDecoration], so the shared widgets look
/// like the `Clay*` widgets while keeping the shared sizes and spacing.
abstract final class ClayKit {
  /// Warm off-white clay with peach and lavender accents.
  static KitThemeData light() => fromClay(ClayThemeData.light());

  /// Dusky plum clay with the same pastel accents.
  static KitThemeData dark() => fromClay(ClayThemeData.dark());

  /// Pastel clay tinted from [seed]; see [ClayThemeData.fromSeed].
  static KitThemeData fromSeed(
    Color seed, {
    Brightness brightness = Brightness.light,
  }) => fromClay(ClayThemeData.fromSeed(seed, brightness: brightness));

  /// Builds a kit theme from any [ClayThemeData].
  static KitThemeData fromClay(ClayThemeData clay) {
    final bool dark = clay.brightness == Brightness.dark;
    final ClaySkin skin = ClaySkin(clay);
    return KitThemeData(
      name: dark ? 'Clay dark' : 'Clay',
      brightness: clay.brightness,
      skin: skin,
      motion: KitMotion(
        normal: clay.duration,
        slow: const Duration(milliseconds: 300),
        curve: clay.curve,
      ),
      typography: KitTypography(
        fontFamily: clay.fontFamily,
        regular: FontWeight.w500,
        medium: FontWeight.w700,
        strong: FontWeight.w800,
      ),
      colors: KitColors(
        background: clay.background,
        foreground: clay.onSurface,
        card: clay.surface,
        cardForeground: clay.onSurface,
        popover: clay.surface,
        popoverForeground: clay.onSurface,
        primary: clay.primary,
        primaryForeground: clay.onPrimary,
        secondary: clay.secondary,
        secondaryForeground: clay.onSecondary,
        muted: Color.lerp(clay.surface, clay.shade, 0.35)!,
        mutedForeground: clay.onSurfaceMuted,
        accent: Color.lerp(clay.surface, clay.secondary, 0.35)!,
        accentForeground: clay.onSurface,
        destructive: clay.danger,
        destructiveForeground: clay.foregroundFor(clay.danger),
        border: clay.shade,
        input: clay.surface,
        ring: clay.focusRing,
        selection: clay.primary.withValues(alpha: 0.4),
      ),
    );
  }
}

/// The painter behind [ClayKit], built on the kit's own [ClayDecoration].
class ClaySkin extends KitSkin {
  /// Creates the skin for a clay theme.
  const ClaySkin(this.clay);

  /// The clay settings: colors, radii, depth and softness.
  final ClayThemeData clay;

  double _radius(KitPart part) => switch (part) {
    KitPart.card ||
    KitPart.dialog ||
    KitPart.sheet ||
    KitPart.sidebar => clay.radiusLarge * 0.75,
    KitPart.popover ||
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive ||
    KitPart.toast ||
    KitPart.table ||
    KitPart.tabList => clay.radiusMedium * 0.8,
    KitPart.checkbox || KitPart.kbd => clay.radiusSmall * 0.5,
    KitPart.menuItem ||
    KitPart.menubarItem ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.tooltip ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.tab ||
    KitPart.toggle ||
    KitPart.toolbarButton ||
    KitPart.accordionTrigger ||
    KitPart.skeleton => clay.radiusSmall * 0.85,
    KitPart.page ||
    KitPart.dialogHeader ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange => 0,
    KitPart.buttonPrimary ||
    KitPart.buttonSecondary ||
    KitPart.buttonOutline ||
    KitPart.buttonGhost ||
    KitPart.spinnerButton ||
    KitPart.buttonDestructive ||
    KitPart.input ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar ||
    KitPart.resizeHandle ||
    KitPart.separator ||
    KitPart.link ||
    KitPart.scrollbarTrack => clay.radiusSmall,
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.radio ||
    KitPart.switchTrack ||
    KitPart.switchThumb ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.sliderThumb ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.avatar ||
    KitPart.sheetHandle ||
    KitPart.carouselIndicator ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => 999,
  };

  bool _circle(KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator => true,
    _ => false,
  };

  /// How far clay of [part] stands off the page, as a share of the theme's
  /// depth. Small controls get shallower shadows so they stay crisp.
  double _scale(KitPart part) => switch (part) {
    KitPart.card ||
    KitPart.dialog ||
    KitPart.popover ||
    KitPart.sheet ||
    KitPart.toast ||
    KitPart.sidebar ||
    KitPart.table ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar => 1,
    KitPart.buttonPrimary ||
    KitPart.buttonSecondary ||
    KitPart.buttonOutline ||
    KitPart.buttonGhost ||
    KitPart.spinnerButton ||
    KitPart.buttonDestructive ||
    KitPart.input ||
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive ||
    KitPart.tabList => 0.7,
    _ => 0.45,
  };

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) {
    if (_circle(part)) return const CircleBorder();
    final double r = _radius(part);
    if (r >= 999) return const StadiumBorder();
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  }

  Widget _clay(
    KitThemeData theme,
    KitPart part, {
    required double depth,
    Color? color,
    bool gloss = true,
    Duration? duration,
  }) {
    return _ClayBox(
      duration: duration ?? theme.motion.fast,
      curve: theme.motion.curve,
      decoration: ClayDecoration(
        color: color ?? clay.surface,
        highlight: clay.highlight,
        shade: clay.shade,
        depth: depth,
        distance: clay.depth * _scale(part),
        softness: clay.softness,
        borderRadius: BorderRadius.circular(_radius(part)),
        shape: _circle(part) ? BoxShape.circle : BoxShape.rectangle,
        gloss: gloss,
      ),
    );
  }

  /// Draws a thin [color] rim over [child], following [part]'s shape.
  ///
  /// Soft clay shading alone leaves an empty well (an unchecked box, an off
  /// switch) nearly invisible, especially on the dark theme; the rim keeps
  /// its outline readable without breaking the soft look.
  Widget _rimmed(Widget child, KitPart part, Color color, {double width = 1}) {
    final BorderSide side = BorderSide(color: color, width: width);
    final ShapeBorder rim = _circle(part)
        ? CircleBorder(side: side)
        : _radius(part) >= 999
        ? StadiumBorder(side: side)
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius(part)),
            side: side,
          );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: rim),
      child: child,
    );
  }

  /// The rim colour of empty wells: the text colour, faint.
  Color get _wellRim => clay.onSurface.withValues(
    alpha: clay.brightness == Brightness.dark ? 0.32 : 0.22,
  );

  Color _tint(Color color, double amount) =>
      Color.lerp(clay.surface, color, amount)!;

  /// The danger color darkened or lightened until it reads as text on clay.
  Color get _dangerText => Color.lerp(clay.danger, clay.onSurface, 0.45)!;

  /// The link color: the primary pastel, pulled toward its text color on
  /// light clay so it stays readable.
  Color get _linkText => clay.brightness == Brightness.light
      ? Color.lerp(clay.primary, clay.onPrimary, 0.55)!
      : clay.primary;

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final Set<WidgetState> states = spec.states;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final KitPart p = spec.part;
    const Widget none = SizedBox.shrink();

    // A pressable lump of clay: puffs up on hover, sinks in when pressed and
    // flattens out and loses its color when disabled, like ClayButton.
    Widget pressable(Color color, {double rest = 1}) => disabled
        // Flat and matte: no puff, no gloss, so it reads as unavailable
        // rather than as one more pale button.
        ? _clay(theme, p, depth: 0.12, color: clay.surface, gloss: false)
        : _clay(
            theme,
            p,
            depth: clayDepthFor(states, rest: rest),
            color: color,
          );

    // A well pressed into the clay, like a text field or a slider track.
    Widget well({Color? color, double depth = -0.8}) => _rimmed(
      _clay(theme, p, depth: disabled ? depth * 0.5 : depth, color: color),
      p,
      error ? clay.danger.withValues(alpha: 0.8) : _wellRim,
    );

    // Chrome that only appears under the pointer, like a ghost button.
    Widget ghost({double rest = 0.5}) => pressed
        ? _clay(theme, p, depth: -0.6)
        : hovered
        ? _clay(theme, p, depth: rest)
        : none;

    return switch (p) {
      KitPart.page => ColoredBox(color: clay.background),
      KitPart.card => _clay(theme, p, depth: 1),
      KitPart.buttonPrimary => pressable(clay.primary),
      KitPart.buttonSecondary => pressable(clay.secondary),
      KitPart.buttonDestructive => pressable(clay.danger),
      KitPart.buttonOutline => pressable(clay.surface),
      KitPart.buttonGhost || KitPart.spinnerButton => disabled ? none : ghost(),
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? _clay(
                theme,
                p,
                depth: pressed ? -0.7 : -0.55,
                color: disabled ? clay.disabledFill : _tint(clay.primary, 0.7),
              )
            : disabled
            ? none
            : ghost(rest: 0.6),
      KitPart.badgePrimary => _clay(theme, p, depth: 0.6, color: clay.primary),
      KitPart.badgeSecondary => _clay(
        theme,
        p,
        depth: 0.6,
        color: clay.secondary,
      ),
      KitPart.badgeDestructive => _clay(
        theme,
        p,
        depth: 0.6,
        color: clay.danger,
      ),
      KitPart.badgeOutline => _clay(theme, p, depth: -0.5),
      KitPart.alert || KitPart.statusField => _clay(theme, p, depth: 0.6),
      KitPart.alertDestructive => _clay(
        theme,
        p,
        depth: 0.6,
        color: _tint(clay.danger, 0.3),
      ),
      KitPart.input => _rimmed(
        _clay(
          theme,
          p,
          depth: disabled
              ? -0.35
              : spec.has(WidgetState.focused)
              ? -1
              : (hovered ? -0.85 : -0.7),
          color: error ? _tint(clay.danger, 0.25) : null,
        ),
        p,
        // An invalid field gets a red rim, not only a pink tint.
        error ? clay.danger.withValues(alpha: 0.85) : const Color(0x00000000),
        width: 1.5,
      ),
      KitPart.checkbox =>
        selected
            ? _clay(
                theme,
                p,
                depth: pressed ? 0.3 : 0.6,
                gloss: false,
                color: disabled ? clay.disabledFill : clay.primary,
              )
            : well(color: error ? _tint(clay.danger, 0.3) : null),
      KitPart.radio => well(
        color: error ? _tint(clay.danger, 0.3) : null,
        depth: hovered ? -0.95 : -0.8,
      ),
      KitPart.switchTrack => well(
        color: selected && !disabled ? _tint(clay.primary, 0.55) : null,
      ),
      KitPart.switchThumb => _clay(
        theme,
        p,
        depth: disabled ? 0.3 : (pressed ? 0.4 : 0.9),
        color: selected && !disabled ? clay.primary : clay.surface,
      ),
      KitPart.sliderTrack || KitPart.progressTrack => well(),
      KitPart.sliderRange => _clay(
        theme,
        p,
        depth: 0.25,
        gloss: false,
        color: disabled ? clay.disabledFill : clay.primary,
        duration: Duration.zero,
      ),
      KitPart.progressIndicator => _clay(
        theme,
        p,
        depth: 0.35,
        gloss: false,
        color: disabled ? clay.disabledFill : clay.primary,
      ),
      KitPart.sliderThumb => _clay(
        theme,
        p,
        depth: disabled ? 0.3 : (pressed ? 0.4 : (hovered ? 1.1 : 0.9)),
        color: clay.surface,
        duration: Duration.zero,
      ),
      KitPart.separator => ColoredBox(color: _tint(clay.shade, 0.75)),
      KitPart.tabList => well(depth: -0.7),
      KitPart.tab =>
        selected
            ? _clay(theme, p, depth: disabled ? 0.3 : 0.8)
            : disabled
            ? none
            : ghost(rest: 0.3),
      KitPart.tooltip => _clay(theme, p, depth: 0.8, color: clay.secondary),
      KitPart.popover => _clay(theme, p, depth: 1.2),
      KitPart.menuItem =>
        disabled
            ? none
            : pressed
            ? _clay(theme, p, depth: -0.6)
            : hovered
            ? _clay(
                theme,
                p,
                depth: 0.6,
                color: error ? _tint(clay.danger, 0.3) : null,
              )
            : none,
      KitPart.dialog => _clay(theme, p, depth: 1.4),
      KitPart.dialogHeader => none,
      KitPart.avatar => _clay(theme, p, depth: 0.8, color: clay.secondary),
      KitPart.skeleton => Opacity(
        opacity: 0.55 + 0.45 * spec.animation,
        child: _clay(theme, p, depth: -0.5),
      ),
      KitPart.link || KitPart.scrollbarTrack => none,
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _clay(theme, p, depth: 0.7),
      KitPart.menubarItem =>
        selected
            ? _clay(theme, p, depth: -0.55)
            : disabled
            ? none
            : ghost(rest: 0.4),
      KitPart.sheet => _clay(theme, p, depth: 1.2),
      KitPart.sheetHandle => _clay(theme, p, depth: -0.6),
      KitPart.toast => _clay(
        theme,
        p,
        depth: 1.2,
        color: error ? _tint(clay.danger, 0.85) : null,
      ),
      KitPart.accordionTrigger => disabled ? none : ghost(rest: 0.3),
      KitPart.sidebar => _clay(theme, p, depth: 0.7),
      KitPart.navItem || KitPart.listItem =>
        selected
            ? _clay(
                theme,
                p,
                depth: -0.55,
                color: disabled ? null : _tint(clay.primary, 0.4),
              )
            : disabled
            ? none
            : ghost(rest: 0.4),
      KitPart.table => _clay(theme, p, depth: 0.6),
      KitPart.tableHeader || KitPart.tableColumnHeader => _line(),
      KitPart.tableRow => _line(
        fill: selected
            ? _tint(clay.primary, 0.3)
            : (hovered ? _tint(clay.shade, 0.25) : null),
      ),
      KitPart.calendarDay =>
        selected
            ? _clay(
                theme,
                p,
                depth: pressed ? 0.3 : 0.6,
                color: disabled ? clay.disabledFill : clay.primary,
              )
            : disabled
            ? none
            : ghost(rest: 0.4),
      KitPart.calendarToday =>
        selected
            ? _clay(
                theme,
                p,
                depth: pressed ? 0.3 : 0.6,
                color: disabled ? clay.disabledFill : clay.primary,
              )
            : well(depth: hovered ? -0.75 : -0.6),
      KitPart.calendarRange => ColoredBox(color: _tint(clay.primary, 0.35)),
      KitPart.carouselIndicator =>
        selected
            ? _clay(theme, p, depth: 0.6, color: clay.primary)
            : well(depth: -0.6),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hovered || pressed || spec.has(WidgetState.focused)
              ? clay.focusRing
              : _tint(clay.shade, 0.9),
          thickness: hovered || pressed ? 2 : 1,
        ),
      ),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => Padding(
        padding: const EdgeInsets.all(2),
        child: _clay(
          theme,
          p,
          depth: hovered || pressed ? 0.7 : 0.45,
          color: hovered || pressed ? _tint(clay.shade, 0.6) : null,
        ),
      ),
      KitPart.kbd => _clay(theme, p, depth: 0.5, gloss: false),
    };
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) return clay.onSurfaceMuted;
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.badgePrimary ||
      KitPart.sliderRange ||
      KitPart.progressIndicator => clay.onPrimary,
      KitPart.buttonSecondary ||
      KitPart.badgeSecondary ||
      KitPart.tooltip ||
      KitPart.avatar => clay.onSecondary,
      KitPart.buttonDestructive ||
      KitPart.badgeDestructive => clay.foregroundFor(clay.danger),
      KitPart.checkbox => selected ? clay.onPrimary : clay.onSurface,
      KitPart.switchTrack ||
      KitPart.switchThumb => selected ? clay.onPrimary : clay.onSurface,
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? clay.onPrimary : clay.onSurface,
      KitPart.carouselIndicator => selected ? clay.onPrimary : clay.onSurface,
      KitPart.radio => _linkText,
      KitPart.link => _linkText,
      // Pulled further towards the text colour: it sits on a red tint.
      KitPart.alertDestructive => Color.lerp(
        clay.danger,
        clay.onSurface,
        0.65,
      )!,
      KitPart.menuItem when spec.has(WidgetState.error) => _dangerText,
      KitPart.toast when spec.has(WidgetState.error) => clay.foregroundFor(
        _tint(clay.danger, 0.85),
      ),
      // A selected toggle sits on a primary-tinted well.
      KitPart.toggle || KitPart.toolbarButton when selected =>
        clay.foregroundFor(_tint(clay.primary, 0.7)),
      KitPart.tab ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.menubarItem =>
        selected || hovered ? clay.onSurface : clay.onSurfaceMuted,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd => clay.onSurfaceMuted,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.sliderTrack ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.separator ||
      KitPart.tabList ||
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
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => clay.onSurface,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Same ring as ClayDecoration.outline: a soft-cornered band just
    // outside the clay.
    const double gap = 3;
    const double width = 2.5;
    final ShapeBorder ring = _circle(part)
        ? const CircleBorder()
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius(part) + gap),
          );
    final BorderSide side = BorderSide(color: clay.focusRing, width: width);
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
              shape: switch (ring) {
                final OutlinedBorder o => o.copyWith(side: side),
                _ => ring,
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _line({Color? fill}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border(bottom: BorderSide(color: _tint(clay.shade, 0.75))),
    ),
  );

  @override
  Color barrier(KitThemeData theme) => clay.shade.withValues(
    alpha: clay.brightness == Brightness.dark ? 0.7 : 0.55,
  );

  @override
  double get glyphStrokeWidth => 2.4;

  @override
  bool operator ==(Object other) => other is ClaySkin && other.clay == clay;

  @override
  int get hashCode => clay.hashCode;
}

/// Fills its box with a [ClayDecoration] and animates changes to it, so
/// clay sinks and puffs smoothly between states.
class _ClayBox extends StatelessWidget {
  const _ClayBox({
    required this.decoration,
    required this.duration,
    required this.curve,
  });

  final ClayDecoration decoration;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedContainer(
      duration: reduce ? Duration.zero : duration,
      curve: curve,
      decoration: decoration,
    );
  }
}
