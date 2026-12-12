import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';

/// The hand-drawn sketch look for the shared `Kit*` widgets in
/// `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: SketchKit.paper(), home: const MyHome());
/// ```
///
/// Every outline is a seeded, wobbly pencil stroke drawn with the kit's own
/// [SketchDecoration], so it looks hand-made but stays still between frames.
/// Selected things get a highlighter wash, raised things a hatched shadow.
abstract final class SketchKit {
  /// Graphite on off-white paper.
  static KitThemeData paper({
    String? fontFamily = SketchThemeData.bundledFontFamily,
    List<String>? fontFamilyFallback,
  }) => fromSketch(
    SketchThemeData.paper(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
    ),
  );

  /// Chalk on a dark slate board.
  static KitThemeData chalkboard({
    String? fontFamily = SketchThemeData.bundledFontFamily,
    List<String>? fontFamilyFallback,
  }) => fromSketch(
    SketchThemeData.chalkboard(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
    ),
    name: 'Sketch chalkboard',
  );

  /// Builds a kit theme from any [SketchThemeData].
  static KitThemeData fromSketch(SketchThemeData s, {String? name}) {
    final bool dark = _brightnessOf(s.paperColor) == Brightness.dark;
    return KitThemeData(
      name: name ?? (dark ? 'Sketch dark' : 'Sketch'),
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: SketchSkin(s),
      motion: KitMotion(
        fast: const Duration(milliseconds: 100),
        normal: s.animationDuration,
        slow: const Duration(milliseconds: 260),
      ),
      typography: KitTypography(
        fontFamily: s.fontFamily,
        fontFamilyFallback: s.fontFamilyFallback,
        // The handwriting face has one weight; a faked bold smudges it, so
        // emphasis comes from size alone.
        medium: FontWeight.w400,
        strong: FontWeight.w400,
      ),
      colors: KitColors(
        background: s.paperColor,
        foreground: s.inkColor,
        card: s.surfaceColor,
        cardForeground: s.inkColor,
        popover: s.surfaceColor,
        popoverForeground: s.inkColor,
        primary: s.highlightColor,
        primaryForeground: s.onHighlightColor,
        secondary: s.surfaceColor,
        secondaryForeground: s.inkColor,
        muted: Color.alphaBlend(
          s.mutedInkColor.withValues(alpha: 0.15),
          s.paperColor,
        ),
        mutedForeground: s.mutedInkColor,
        accent: s.highlightColor.withValues(alpha: 0.35),
        accentForeground: s.inkColor,
        destructive: s.dangerColor,
        destructiveForeground: s.paperColor,
        border: s.mutedInkColor,
        input: s.inkColor,
        ring: s.focusColor,
        selection: s.highlightColor.withValues(alpha: 0.6),
      ),
    );
  }

  // Picks light or dark from the paper's luminance, the same test as
  // Material's ThemeData.estimateBrightnessForColor.
  static Brightness _brightnessOf(Color color) {
    final double l = color.computeLuminance();
    return (l + 0.05) * (l + 0.05) > 0.15 ? Brightness.light : Brightness.dark;
  }
}

/// The painter behind [SketchKit], built on the kit's own
/// [SketchDecoration] and [Sketcher].
class SketchSkin extends KitSkin {
  /// Creates the skin for a sketch theme.
  const SketchSkin(this.sketch);

  /// The sketch settings: pencil, paper, highlighter, stroke and wobble.
  final SketchThemeData sketch;

  static const double _pill = 999;

  bool _round(KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator => true,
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
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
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
    KitPart.sheetHandle ||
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
    KitPart.resizeHandle ||
    KitPart.scrollbarTrack ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton ||
    KitPart.kbd => false,
  };

  bool _pillShaped(KitPart part) => switch (part) {
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.switchTrack ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.sheetHandle ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => true,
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
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive ||
    KitPart.input ||
    KitPart.checkbox ||
    KitPart.radio ||
    KitPart.switchThumb ||
    KitPart.sliderThumb ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.separator ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.tooltip ||
    KitPart.popover ||
    KitPart.menuItem ||
    KitPart.dialog ||
    KitPart.dialogHeader ||
    KitPart.avatar ||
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
    KitPart.carouselIndicator ||
    KitPart.resizeHandle ||
    KitPart.scrollbarTrack ||
    KitPart.kbd => false,
  };

  // Square-cornered parts: the original kit draws these with four crossing
  // strokes rather than one looping one.
  bool _square(KitPart part) => switch (part) {
    KitPart.page ||
    KitPart.checkbox ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.tooltip ||
    KitPart.dialog ||
    KitPart.sheet ||
    KitPart.sidebar ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange ||
    KitPart.kbd ||
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar ||
    KitPart.input => true,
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
    KitPart.radio ||
    KitPart.switchTrack ||
    KitPart.switchThumb ||
    KitPart.sliderTrack ||
    KitPart.sliderRange ||
    KitPart.sliderThumb ||
    KitPart.separator ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.popover ||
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
    KitPart.table ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.carouselIndicator ||
    KitPart.resizeHandle ||
    KitPart.scrollbarTrack ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => false,
  };

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) {
    if (_round(part)) {
      return const CircleBorder();
    }
    if (_pillShaped(part)) {
      return const StadiumBorder();
    }
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(
        _square(part) ? 0 : sketch.cornerRadius,
      ),
    );
  }

  SketchShape _outline(KitPart part) => _round(part)
      ? SketchShape.ellipse
      : _square(part)
      ? SketchShape.rectangle
      : SketchShape.roundedRectangle;

  /// One sketched layer for [part]: outline, fill and optional shadow.
  SketchDecoration _layer(
    KitPart part, {
    SketchShape? shape,
    Color? ink,
    double? strokeWidth,
    SketchFill fill = SketchFill.none,
    Color? fillColor,
    Offset shadow = Offset.zero,
    int seed = 0,
    bool calm = false,
  }) {
    final SketchDecoration d = SketchDecoration.fromTheme(
      sketch,
      shape: shape ?? _outline(part),
      color: ink,
      strokeWidth: strokeWidth,
      fill: fill,
      fillColor: fillColor,
      shadowOffset: shadow,
      seed: part.index * 97 + seed,
    );
    return d.copyWith(
      cornerRadius: _pillShaped(part) ? _pill : null,
      // Background washes wobble less, like SketchBox's backgroundColor.
      roughness: calm ? sketch.roughness * 0.3 : null,
    );
  }

  /// A flat paper fill under the outline, like SketchBox's backgroundColor.
  SketchDecoration _paper(KitPart part, Color color) => _layer(
    part,
    shape: SketchShape.none,
    fill: SketchFill.solid,
    fillColor: color,
    seed: 1,
    calm: true,
  );

  /// A highlighter wash with no outline.
  SketchDecoration _wash(KitPart part, double alpha, {Color? color}) => _layer(
    part,
    shape: SketchShape.none,
    fill: SketchFill.solid,
    fillColor: (color ?? sketch.highlightColor).withValues(alpha: alpha),
    seed: 2,
    calm: true,
  );

  Widget _draw(List<SketchDecoration> layers, {bool clipFill = false}) =>
      CustomPaint(painter: _SketchSurfacePainter(layers, clipFill: clipFill));

  Widget _line(KitPart part, Color color, {double widthFactor = 1}) =>
      CustomPaint(
        painter: _SketchLinePainter(
          color: color,
          strokeWidth: sketch.strokeWidth * widthFactor,
          roughness: sketch.roughness,
          seed: part.index * 97,
        ),
      );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final SketchThemeData s = sketch;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final Color ink = disabled ? s.mutedInkColor : s.inkColor;
    final Color danger = disabled ? s.mutedInkColor : s.dangerColor;
    final double? bold = hovered ? s.strokeWidth + 0.7 : null;
    // Raised things cast a hatched shadow; pressing pushes them flat.
    final Offset raised = disabled || pressed
        ? Offset.zero
        : const Offset(3, 4);
    final KitPart p = spec.part;
    return switch (p) {
      KitPart.page => ColoredBox(color: s.paperColor),
      KitPart.card => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: ink, strokeWidth: bold, shadow: const Offset(4, 4)),
      ]),
      KitPart.buttonPrimary => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: ink,
          strokeWidth: bold,
          fill: disabled ? SketchFill.hatch : SketchFill.solid,
          fillColor: disabled
              ? s.mutedInkColor.withValues(alpha: 0.3)
              : s.highlightColor,
          shadow: raised,
        ),
      ]),
      KitPart.buttonSecondary => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: ink,
          strokeWidth: bold,
          fill: hovered || pressed ? SketchFill.hatch : SketchFill.none,
          fillColor: s.mutedInkColor.withValues(alpha: 0.3),
          shadow: raised,
        ),
      ]),
      KitPart.buttonOutline => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: ink,
          strokeWidth: bold,
          fill: hovered || pressed ? SketchFill.hatch : SketchFill.none,
          fillColor: ink.withValues(alpha: 0.2),
        ),
      ]),
      KitPart.buttonGhost =>
        hovered || pressed
            ? _draw(<SketchDecoration>[_wash(p, pressed ? 0.7 : 0.45)])
            : const SizedBox.shrink(),
      // Spinner arrows are small and held down: a lighter wash keeps the
      // glyph readable while pressed.
      KitPart.spinnerButton =>
        hovered || pressed
            ? _draw(<SketchDecoration>[_wash(p, 0.45)])
            : const SizedBox.shrink(),
      KitPart.buttonDestructive => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: danger,
          strokeWidth: bold,
          fill: hovered || pressed ? SketchFill.hatch : SketchFill.solid,
          fillColor: danger.withValues(alpha: hovered || pressed ? 0.35 : 0.14),
          shadow: raised,
        ),
      ]),
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? _draw(<SketchDecoration>[
                _layer(
                  p,
                  ink: ink,
                  fill: SketchFill.solid,
                  fillColor: s.highlightColor,
                ),
              ])
            : hovered || pressed
            ? _draw(<SketchDecoration>[
                _layer(
                  p,
                  shape: SketchShape.none,
                  fill: SketchFill.hatch,
                  fillColor: ink.withValues(alpha: 0.25),
                ),
              ])
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: ink,
          fill: SketchFill.solid,
          fillColor: s.highlightColor,
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.badgeSecondary => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: s.mutedInkColor,
          fill: SketchFill.hatch,
          fillColor: s.mutedInkColor.withValues(alpha: 0.3),
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.badgeOutline => _draw(<SketchDecoration>[
        _layer(p, ink: ink).copyWith(doubleStroke: false),
      ]),
      KitPart.badgeDestructive => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: danger,
          fill: SketchFill.solid,
          fillColor: danger.withValues(alpha: 0.2),
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.alert || KitPart.statusField => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: ink),
      ]),
      KitPart.alertDestructive => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: danger,
          fill: SketchFill.hatch,
          fillColor: danger.withValues(alpha: 0.12),
        ),
      ]),
      KitPart.input => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: error ? danger : ink,
          strokeWidth: error || spec.has(WidgetState.focused)
              ? s.strokeWidth + 0.5
              : bold,
          fill: disabled ? SketchFill.hatch : SketchFill.none,
          fillColor: s.mutedInkColor.withValues(alpha: 0.2),
        ),
      ]),
      KitPart.checkbox || KitPart.radio => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: error ? danger : ink,
          fill: hovered || pressed ? SketchFill.hatch : SketchFill.none,
          fillColor: ink.withValues(alpha: 0.25),
        ),
      ]),
      KitPart.switchTrack => _draw(<SketchDecoration>[
        if (selected)
          _layer(
            p,
            shape: SketchShape.none,
            fill: SketchFill.scribble,
            fillColor: (disabled ? s.mutedInkColor : s.accentColor).withValues(
              alpha: 0.7,
            ),
          ),
        _layer(p, ink: ink),
      ], clipFill: true),
      KitPart.switchThumb || KitPart.sliderThumb => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: ink,
          strokeWidth: bold,
          fill: p == KitPart.sliderThumb
              ? SketchFill.crossHatch
              : SketchFill.none,
          fillColor: (disabled ? s.mutedInkColor : s.accentColor).withValues(
            alpha: 0.6,
          ),
        ),
      ]),
      KitPart.sliderTrack => _draw(<SketchDecoration>[
        _layer(p, ink: ink).copyWith(doubleStroke: false),
      ]),
      KitPart.sliderRange || KitPart.progressIndicator => _draw(
        <SketchDecoration>[
          _layer(
            p,
            shape: SketchShape.none,
            fill: SketchFill.hatch,
            fillColor: disabled ? s.mutedInkColor : s.accentColor,
          ).copyWith(hatchGap: s.hatchGap * 0.6),
        ],
      ),
      KitPart.progressTrack => _draw(<SketchDecoration>[_layer(p, ink: ink)]),
      KitPart.separator => _line(p, s.mutedInkColor),
      KitPart.tabList => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: s.mutedInkColor,
          fill: SketchFill.hatch,
          fillColor: s.mutedInkColor.withValues(alpha: 0.15),
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.tab =>
        selected
            ? _draw(<SketchDecoration>[
                _paper(p, s.surfaceColor),
                _layer(p, ink: ink),
              ])
            : hovered || pressed
            ? _draw(<SketchDecoration>[_wash(p, 0.35)])
            : const SizedBox.shrink(),
      KitPart.tooltip => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: ink).copyWith(doubleStroke: false),
      ]),
      KitPart.popover || KitPart.sheet => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: ink, shadow: const Offset(4, 4)),
      ]),
      KitPart.dialog => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: ink, shadow: const Offset(6, 6)),
      ]),
      KitPart.menuItem =>
        hovered || pressed
            ? _draw(<SketchDecoration>[
                if (error)
                  _wash(p, 0.15, color: s.dangerColor)
                else
                  _wash(p, 0.8),
              ])
            : const SizedBox.shrink(),
      KitPart.dialogHeader => _draw(<SketchDecoration>[
        _layer(
          p,
          shape: SketchShape.underline,
          ink: s.mutedInkColor,
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.avatar => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: ink,
          fill: SketchFill.hatch,
          fillColor: s.mutedInkColor.withValues(alpha: 0.35),
        ),
      ]),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: _draw(<SketchDecoration>[
          _layer(
            p,
            ink: s.mutedInkColor.withValues(alpha: 0.6),
            fill: SketchFill.hatch,
            fillColor: s.mutedInkColor.withValues(alpha: 0.4),
          ).copyWith(doubleStroke: false),
        ]),
      ),
      KitPart.link || KitPart.scrollbarTrack => const SizedBox.shrink(),
      KitPart.menubar || KitPart.statusBar || KitPart.toolbar => _draw(
        <SketchDecoration>[_paper(p, s.surfaceColor), _layer(p, ink: ink)],
      ),
      KitPart.menubarItem || KitPart.navItem || KitPart.listItem =>
        selected
            ? _draw(<SketchDecoration>[_wash(p, 0.85)])
            : hovered || pressed
            ? _draw(<SketchDecoration>[_wash(p, 0.4)])
            : const SizedBox.shrink(),
      KitPart.accordionTrigger =>
        hovered || pressed
            ? _draw(<SketchDecoration>[_wash(p, 0.35)])
            : const SizedBox.shrink(),
      KitPart.sheetHandle => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: s.mutedInkColor,
          fill: SketchFill.scribble,
          fillColor: s.mutedInkColor,
        ).copyWith(doubleStroke: false),
      ], clipFill: true),
      KitPart.toast => _draw(<SketchDecoration>[
        _paper(
          p,
          error
              ? Color.alphaBlend(
                  s.dangerColor.withValues(alpha: 0.12),
                  s.surfaceColor,
                )
              : s.surfaceColor,
        ),
        _layer(p, ink: error ? danger : ink, shadow: const Offset(4, 4)),
      ]),
      KitPart.sidebar => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(p, ink: s.mutedInkColor).copyWith(doubleStroke: false),
      ]),
      KitPart.table => _draw(<SketchDecoration>[_layer(p, ink: ink)]),
      KitPart.tableHeader || KitPart.tableColumnHeader => _draw(
        <SketchDecoration>[_layer(p, shape: SketchShape.underline, ink: ink)],
      ),
      KitPart.tableRow => _draw(<SketchDecoration>[
        if (selected) _wash(p, 0.75) else if (hovered) _wash(p, 0.25),
        _layer(
          p,
          shape: SketchShape.underline,
          ink: s.mutedInkColor,
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.calendarDay =>
        selected
            ? _draw(<SketchDecoration>[
                _layer(
                  p,
                  shape: SketchShape.ellipse,
                  ink: ink,
                  fill: SketchFill.solid,
                  fillColor: s.highlightColor,
                ),
              ])
            : hovered || pressed
            ? _draw(<SketchDecoration>[
                _layer(
                  p,
                  shape: SketchShape.ellipse,
                  ink: ink.withValues(alpha: 0),
                  fill: SketchFill.hatch,
                  fillColor: ink.withValues(alpha: 0.25),
                ),
              ])
            : const SizedBox.shrink(),
      // Today is circled in pencil, the way you would mark a paper calendar.
      KitPart.calendarToday => _draw(<SketchDecoration>[
        _layer(
          p,
          shape: SketchShape.ellipse,
          ink: disabled ? s.mutedInkColor : s.accentColor,
          fill: selected ? SketchFill.solid : SketchFill.none,
          fillColor: s.highlightColor,
        ),
      ]),
      KitPart.calendarRange => _draw(<SketchDecoration>[_wash(p, 0.45)]),
      KitPart.carouselIndicator => _draw(<SketchDecoration>[
        _layer(
          p,
          ink: selected ? ink : s.mutedInkColor,
          fill: selected ? SketchFill.solid : SketchFill.none,
          fillColor: ink,
        ).copyWith(doubleStroke: false),
      ]),
      KitPart.resizeHandle => _line(
        p,
        hovered || pressed || spec.has(WidgetState.focused)
            ? s.focusColor
            : s.mutedInkColor,
        widthFactor: hovered || pressed ? 1.4 : 1,
      ),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => Padding(
        padding: const EdgeInsets.all(2),
        child: _draw(<SketchDecoration>[
          _layer(
            p,
            ink: s.inkColor.withValues(alpha: 0.6),
            fill: hovered || pressed ? SketchFill.crossHatch : SketchFill.hatch,
            fillColor: s.inkColor.withValues(alpha: 0.35),
          ).copyWith(doubleStroke: false),
        ]),
      ),
      KitPart.kbd => _draw(<SketchDecoration>[
        _paper(p, s.surfaceColor),
        _layer(
          p,
          ink: ink,
          shadow: const Offset(2, 2),
        ).copyWith(doubleStroke: false),
      ]),
    };
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final SketchThemeData s = sketch;
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    if (spec.has(WidgetState.disabled)) {
      // A selected toggle keeps its highlighter wash when disabled; muted
      // chalk on yellow vanishes, so it gets faded dark ink instead.
      return selected && spec.part == KitPart.toggle
          ? s.onHighlightColor.withValues(alpha: 0.6)
          : s.mutedInkColor;
    }
    return switch (spec.part) {
      // Text on a full highlighter wash.
      KitPart.buttonPrimary || KitPart.badgePrimary => s.onHighlightColor,
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.menubarItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.tableRow => selected ? s.onHighlightColor : s.inkColor,
      KitPart.menuItem =>
        spec.has(WidgetState.error)
            ? s.dangerColor
            : (hovered || pressed ? s.onHighlightColor : s.inkColor),
      KitPart.buttonDestructive ||
      KitPart.badgeDestructive ||
      KitPart.alertDestructive => s.dangerColor,
      KitPart.toast => spec.has(WidgetState.error) ? s.dangerColor : s.inkColor,
      KitPart.tab => selected ? s.inkColor : s.mutedInkColor,
      KitPart.radio || KitPart.link => s.accentColor,
      KitPart.avatar ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd ||
      KitPart.badgeSecondary => s.mutedInkColor,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.checkbox ||
      KitPart.switchTrack ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderRange ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.tooltip ||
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
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => s.inkColor,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // The scribbled focus outline of the original SketchFocusRing.
    const double outset = 4;
    final SketchDecoration ring =
        SketchDecoration.fromTheme(
          sketch,
          shape: _outline(part) == SketchShape.ellipse
              ? SketchShape.ellipse
              : SketchShape.roundedRectangle,
          color: sketch.focusColor,
          strokeWidth: sketch.strokeWidth * 1.1,
          seed: 991,
        ).copyWith(
          doubleStroke: false,
          cornerRadius: _pillShaped(part) ? _pill : null,
        );
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: -outset,
          top: -outset,
          right: -outset,
          bottom: -outset,
          child: CustomPaint(
            painter: _SketchSurfacePainter(<SketchDecoration>[ring]),
          ),
        ),
      ],
    );
  }

  @override
  Color barrier(KitThemeData theme) => sketch.scrimColor;

  @override
  double get glyphStrokeWidth => sketch.strokeWidth + 0.4;

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.round;

  @override
  bool operator ==(Object other) =>
      other is SketchSkin && other.sketch == sketch;

  @override
  int get hashCode => sketch.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('sketch', sketch));
  }
}

/// Paints a stack of [SketchDecoration]s over the whole box.
///
/// The wobble seed mixes in the box size, so two buttons of different
/// widths do not share the same outline, yet a box keeps its look between
/// frames.
class _SketchSurfacePainter extends CustomPainter {
  _SketchSurfacePainter(this.layers, {this.clipFill = false});

  final List<SketchDecoration> layers;

  /// Clips outline-less fills to the pill or rounded shape of the outline
  /// that follows them, so a scribble stays inside its track.
  final bool clipFill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final Rect rect = Offset.zero & size;
    final int sizeSeed = size.width.round() * 131 + size.height.round();
    for (final SketchDecoration layer in layers) {
      SketchDecoration d = layer.copyWith(
        seed: (layer.seed * 31 + sizeSeed) & 0x7fffffff,
      );
      // Thin boxes (tracks, handles) cannot fit a full pencil wobble.
      final double room = size.shortestSide;
      final double needed = 2 * (d.strokeWidth + d.roughness) + 2;
      if (room < needed) {
        d = d.copyWith(
          strokeWidth: math.max(1, room / 4),
          roughness: d.roughness * 0.25,
          doubleStroke: false,
        );
      }
      if (clipFill && d.shape == SketchShape.none) {
        canvas
          ..save()
          ..clipRRect(
            RRect.fromRectAndRadius(
              rect,
              Radius.circular(math.min(d.cornerRadius, room / 2)),
            ),
          );
        d.paintInto(canvas, rect);
        canvas.restore();
      } else {
        d.paintInto(canvas, rect);
      }
    }
  }

  @override
  bool shouldRepaint(_SketchSurfacePainter oldDelegate) =>
      !listEquals(oldDelegate.layers, layers) ||
      oldDelegate.clipFill != clipFill;
}

/// One wobbly pencil line through the middle of the box, along its longer
/// side. Used for separators and resize handles.
class _SketchLinePainter extends CustomPainter {
  _SketchLinePainter({
    required this.color,
    required this.strokeWidth,
    required this.roughness,
    required this.seed,
  });

  final Color color;
  final double strokeWidth;
  final double roughness;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final int sizeSeed = size.width.round() * 131 + size.height.round();
    final Sketcher sketcher = Sketcher(
      seed: (seed * 31 + sizeSeed) & 0x7fffffff,
      roughness: roughness * 0.6,
    );
    final Path path = Path();
    if (size.height > size.width) {
      final double x = size.width / 2;
      sketcher.line(path, Offset(x, 0), Offset(x, size.height));
    } else {
      final double y = size.height / 2;
      sketcher.line(path, Offset(0, y), Offset(size.width, y));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.min(strokeWidth, math.max(1, size.shortestSide)),
    );
  }

  @override
  bool shouldRepaint(_SketchLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.roughness != roughness ||
      oldDelegate.seed != seed;
}
