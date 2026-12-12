import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/cyber_focus.dart';
import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';
import '../widgets/cyber_effects.dart';

/// The Cyberpunk HUD look for the shared `Kit*` widgets in
/// `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: CyberKit.neon(), home: const MyHome());
/// ```
///
/// Neon outlines with a soft glow, chamfered corners, a faint grid behind
/// the page and corner-bracket focus indicators. Swap the theme for any
/// other kit and the same screens repaint without moving.
abstract final class CyberKit {
  /// Cyan and magenta on a near-black blue field.
  static KitThemeData neon() => fromCyber(CyberThemeData.neon);

  /// Acid green and amber on a warm black field.
  static KitThemeData acid() => fromCyber(CyberThemeData.acid);

  /// Builds a kit theme from any [CyberThemeData].
  static KitThemeData fromCyber(CyberThemeData c) {
    return KitThemeData(
      name: c == CyberThemeData.acid ? 'Cyberpunk acid' : 'Cyberpunk',
      brightness: Brightness.dark,
      skin: CyberSkin(c),
      motion: KitMotion(
        normal: c.motionDuration,
        slow: const Duration(milliseconds: 260),
      ),
      typography: KitTypography(
        fontFamily: c.fontFamily,
        fontFamilyFallback: c.fontFamilyFallback,
        monoFontFamily: CyberThemeData.bundledMonoFontFamily,
        medium: FontWeight.w600,
        strong: FontWeight.w700,
      ),
      colors: KitColors(
        background: c.background,
        foreground: c.onSurface,
        card: c.surface,
        cardForeground: c.onSurface,
        popover: c.surfaceRaised,
        popoverForeground: c.onSurface,
        primary: c.primary,
        primaryForeground: c.onPrimary,
        secondary: c.surfaceRaised,
        secondaryForeground: c.onSurface,
        muted: c.surface,
        mutedForeground: c.onSurfaceMuted,
        accent: Color.alphaBlend(c.primary.withValues(alpha: 0.16), c.surface),
        accentForeground: c.onSurface,
        destructive: c.danger,
        destructiveForeground: c.onPrimary,
        border: c.primary.withValues(alpha: 0.35),
        input: c.onSurfaceMuted.withValues(alpha: 0.6),
        ring: c.accent,
        selection: c.primary.withValues(alpha: 0.35),
      ),
    );
  }
}

/// The painter behind [CyberKit]: chamfered neon frames with glow, built on
/// the kit's own [ChamferBorder], [CyberGridBackground] and
/// [CyberFocusPainter].
class CyberSkin extends KitSkin {
  /// Creates the skin for a cyberpunk palette.
  const CyberSkin(this.cyber);

  /// The HUD tokens: colors, cut size, stroke and glow.
  final CyberThemeData cyber;

  static const Color _clear = Color(0x00000000);

  /// How far each part's corners are cut. Very large values make a
  /// diamond, since the cut is clamped to half the shorter side.
  double _cut(KitPart part) => switch (part) {
    KitPart.card ||
    KitPart.dialog ||
    KitPart.popover ||
    KitPart.sheet ||
    KitPart.table ||
    KitPart.toast ||
    KitPart.alert ||
    KitPart.statusField ||
    KitPart.alertDestructive => cyber.cutSize,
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
    KitPart.menubar ||
    KitPart.statusBar ||
    KitPart.toolbar => cyber.cutSize * 0.75,
    KitPart.tab ||
    KitPart.tooltip ||
    KitPart.menuItem ||
    KitPart.menubarItem ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.accordionTrigger ||
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.switchTrack ||
    KitPart.avatar ||
    KitPart.skeleton => 6,
    KitPart.checkbox ||
    KitPart.switchThumb ||
    KitPart.calendarDay ||
    KitPart.calendarToday ||
    KitPart.kbd ||
    KitPart.progressTrack ||
    KitPart.progressIndicator ||
    KitPart.sliderTrack ||
    KitPart.sliderRange => 4,
    KitPart.radio || KitPart.sliderThumb || KitPart.carouselIndicator => 999,
    KitPart.page ||
    KitPart.separator ||
    KitPart.dialogHeader ||
    KitPart.link ||
    KitPart.sheetHandle ||
    KitPart.sidebar ||
    KitPart.tableHeader ||
    KitPart.tableColumnHeader ||
    KitPart.tableRow ||
    KitPart.calendarRange ||
    KitPart.resizeHandle ||
    KitPart.scrollbarTrack ||
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => 0,
  };

  ChamferCorners _corners(KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.sliderThumb ||
    KitPart.carouselIndicator ||
    KitPart.avatar ||
    KitPart.kbd => ChamferCorners.all,
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.tooltip => ChamferCorners.antiDiagonal,
    _ => ChamferCorners.diagonal,
  };

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) {
    final double cut = _cut(part);
    return cut == 0
        ? const RoundedRectangleBorder()
        : ChamferBorder(cut: cut, corners: _corners(part));
  }

  /// A chamfered fill with a neon outline and an optional glow.
  Widget _frame(
    KitPart part, {
    Color fill = _clear,
    Color border = _clear,
    double glow = 0,
    Color? glowColor,
  }) {
    final double cut = _cut(part);
    final BorderSide side = border.a == 0
        ? BorderSide.none
        : BorderSide(color: border, width: cyber.borderWidth);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: cut == 0
            ? RoundedRectangleBorder(side: side)
            : ChamferBorder(side: side, cut: cut, corners: _corners(part)),
        shadows: glow > 0
            ? cyber.glow(glowColor ?? border, strength: glow)
            : null,
      ),
    );
  }

  /// The solid neon button: [color] fill, brighter glow when hot.
  Widget _solid(KitPart part, Set<WidgetState> s, Color color) {
    final bool pressed = s.contains(WidgetState.pressed);
    final bool hot = s.contains(WidgetState.hovered) || pressed;
    return _frame(
      part,
      fill: pressed ? color.withValues(alpha: 0.7) : color,
      border: color,
      glow: pressed ? 1.2 : (hot ? 1 : 0.45),
    );
  }

  /// The outlined neon control: a faint [color] wash that deepens when hot.
  Widget _outline(
    KitPart part,
    Set<WidgetState> s,
    Color color, {
    double rest = 0.04,
    bool glowWhenHot = true,
  }) {
    final bool pressed = s.contains(WidgetState.pressed);
    final bool hovered = s.contains(WidgetState.hovered);
    return _frame(
      part,
      // Kept faint: the label is drawn in the same neon colour.
      fill: color.withValues(alpha: pressed ? 0.12 : (hovered ? 0.08 : rest)),
      border: color,
      glow: glowWhenHot && (hovered || pressed) ? 0.8 : 0,
    );
  }

  /// Fills only while hovered, pressed or selected, like list rows.
  Widget _row(KitPart part, Set<WidgetState> s) {
    final bool selected = s.contains(WidgetState.selected);
    final bool hot =
        s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed);
    if (selected) {
      return _frame(
        part,
        fill: cyber.primary.withValues(alpha: 0.16),
        border: cyber.primary,
        glow: 0.5,
      );
    }
    if (hot) {
      return _frame(part, fill: cyber.primary.withValues(alpha: 0.1));
    }
    return const SizedBox.shrink();
  }

  Widget _line({Color? fill, required Color line}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border(bottom: BorderSide(color: line)),
    ),
  );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final Set<WidgetState> s = spec.states;
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool focused = spec.has(WidgetState.focused);
    final bool error = spec.has(WidgetState.error);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool hot = hovered || pressed;
    final Color muted = cyber.onSurfaceMuted;
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      // The grid backdrop under faint CRT scanlines.
      KitPart.page => CyberTheme(
        data: cyber,
        child: const CyberScanlines(child: CyberGridBackground()),
      ),
      KitPart.card => _frame(
        p,
        fill: cyber.surface.withValues(alpha: 0.92),
        border: cyber.primary,
        glow: 0.6,
      ),
      KitPart.popover || KitPart.dialog || KitPart.sheet => _frame(
        p,
        fill: cyber.surfaceRaised.withValues(alpha: 0.97),
        border: cyber.primary,
        glow: 0.8,
      ),
      KitPart.tooltip => _frame(
        p,
        fill: cyber.surfaceRaised,
        border: cyber.secondary,
        glow: 0.6,
      ),
      KitPart.toast => _frame(
        p,
        fill: cyber.surfaceRaised.withValues(alpha: 0.97),
        border: error ? cyber.danger : cyber.primary,
        glow: 0.8,
      ),
      KitPart.dialogHeader => _line(
        fill: cyber.primary.withValues(alpha: 0.08),
        line: cyber.primary.withValues(alpha: 0.5),
      ),
      KitPart.alert || KitPart.statusField => _frame(
        p,
        fill: cyber.surface.withValues(alpha: 0.92),
        border: cyber.primary.withValues(alpha: 0.6),
      ),
      KitPart.alertDestructive => _frame(
        p,
        fill: Color.alphaBlend(
          cyber.danger.withValues(alpha: 0.1),
          cyber.surface,
        ),
        border: cyber.danger,
        glow: 0.5,
      ),
      KitPart.buttonPrimary => _solid(p, s, cyber.primary),
      KitPart.buttonDestructive => _solid(p, s, cyber.danger),
      KitPart.buttonSecondary => _frame(
        p,
        fill: Color.alphaBlend(
          cyber.secondary.withValues(
            alpha: pressed ? 0.24 : (hovered ? 0.16 : 0.08),
          ),
          cyber.surfaceRaised,
        ),
        border: cyber.secondary.withValues(alpha: hot ? 1 : 0.5),
        glow: hot ? 0.6 : 0,
      ),
      KitPart.buttonOutline => _outline(p, s, cyber.primary),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        hot ? _outline(p, s, cyber.primary) : const SizedBox.shrink(),
      KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? _frame(
                p,
                fill: cyber.primary.withValues(alpha: 0.22),
                border: cyber.primary,
                glow: 0.7,
              )
            : hot
            ? _frame(p, fill: cyber.primary.withValues(alpha: 0.1))
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _frame(p, fill: cyber.primary),
      KitPart.badgeSecondary => _frame(p, fill: cyber.secondary),
      KitPart.badgeOutline => _frame(p, border: cyber.primary),
      KitPart.badgeDestructive => _frame(p, fill: cyber.danger),
      KitPart.input => _frame(
        p,
        fill: cyber.background.withValues(alpha: 0.6),
        border: error
            ? cyber.danger
            : (focused || hovered
                  ? cyber.primary
                  : muted.withValues(alpha: 0.6)),
        glow: focused || error ? 0.8 : 0,
      ),
      KitPart.checkbox =>
        selected
            ? _frame(p, fill: cyber.primary, border: cyber.primary, glow: 0.8)
            : _frame(
                p,
                fill: cyber.primary.withValues(alpha: hot ? 0.14 : 0.04),
                border: error ? cyber.danger : (hot ? cyber.primary : muted),
              ),
      KitPart.radio => _frame(
        p,
        fill: (selected ? cyber.primary : muted).withValues(
          alpha: hot ? 0.16 : 0.04,
        ),
        border: error
            ? cyber.danger
            : (selected || hot ? cyber.primary : muted),
        glow: selected ? 0.8 : 0,
      ),
      KitPart.switchTrack =>
        selected
            ? _frame(
                p,
                fill: cyber.primary.withValues(alpha: 0.22),
                border: cyber.primary,
                glow: 0.7,
              )
            : _frame(
                p,
                fill: muted.withValues(alpha: hot ? 0.14 : 0.06),
                border: hot ? cyber.primary : muted,
              ),
      KitPart.switchThumb => _frame(
        p,
        fill: selected ? cyber.primary : muted,
        glow: selected ? 0.8 : 0,
        glowColor: cyber.primary,
      ),
      KitPart.sliderTrack || KitPart.progressTrack => _frame(
        p,
        fill: cyber.primary.withValues(alpha: 0.06),
        border: muted.withValues(alpha: 0.4),
      ),
      KitPart.sliderRange => _frame(
        p,
        fill: cyber.primary,
        glow: 0.6,
        glowColor: cyber.primary,
      ),
      KitPart.progressIndicator => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _frame(p, fill: cyber.primary, glow: 0.6, glowColor: cyber.primary),
          CustomPaint(painter: _SegmentPainter(cyber.background)),
        ],
      ),
      KitPart.sliderThumb => _frame(
        p,
        fill: cyber.surfaceRaised,
        border: cyber.primary,
        glow: hot ? 1.1 : 0.7,
      ),
      KitPart.separator => ColoredBox(
        color: cyber.primary.withValues(alpha: 0.35),
      ),
      KitPart.tabList => _frame(
        p,
        fill: cyber.background.withValues(alpha: 0.6),
        border: muted.withValues(alpha: 0.4),
      ),
      KitPart.tab =>
        selected
            ? _frame(
                p,
                fill: cyber.primary.withValues(alpha: 0.2),
                border: cyber.primary,
                glow: 0.7,
              )
            : hot
            ? _frame(p, fill: cyber.primary.withValues(alpha: 0.12))
            : const SizedBox.shrink(),
      KitPart.avatar => _frame(
        p,
        fill: cyber.surfaceRaised,
        border: cyber.secondary,
        glow: 0.4,
      ),
      KitPart.skeleton => _frame(
        p,
        fill: cyber.primary.withValues(alpha: 0.05 + 0.1 * spec.animation),
      ),
      KitPart.link || KitPart.scrollbarTrack => const SizedBox.shrink(),
      KitPart.menubar || KitPart.statusBar || KitPart.toolbar => _frame(
        p,
        fill: cyber.surface.withValues(alpha: 0.92),
        border: muted.withValues(alpha: 0.4),
      ),
      KitPart.menuItem =>
        hot
            ? _frame(
                p,
                fill: (error ? cyber.danger : cyber.primary).withValues(
                  alpha: 0.16,
                ),
                border: error ? cyber.danger : cyber.primary,
              )
            : const SizedBox.shrink(),
      KitPart.menubarItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.accordionTrigger => _row(p, s),
      KitPart.sheetHandle => ColoredBox(
        color: cyber.primary.withValues(alpha: 0.6),
      ),
      KitPart.sidebar => DecoratedBox(
        decoration: BoxDecoration(
          color: cyber.surface.withValues(alpha: 0.92),
          border: BorderDirectional(
            end: BorderSide(color: cyber.primary.withValues(alpha: 0.35)),
          ),
        ),
      ),
      KitPart.table => _frame(
        p,
        fill: cyber.surface.withValues(alpha: 0.92),
        border: muted.withValues(alpha: 0.4),
      ),
      KitPart.tableHeader || KitPart.tableColumnHeader => _line(
        fill: cyber.primary.withValues(alpha: 0.06),
        line: cyber.primary.withValues(alpha: 0.5),
      ),
      KitPart.tableRow => _line(
        fill: selected
            ? cyber.primary.withValues(alpha: 0.14)
            : (hovered ? cyber.primary.withValues(alpha: 0.06) : null),
        line: muted.withValues(alpha: 0.2),
      ),
      KitPart.calendarDay =>
        selected
            ? _frame(
                p,
                fill: cyber.primary,
                glow: 0.7,
                glowColor: cyber.primary,
              )
            : hot
            ? _frame(p, fill: cyber.primary.withValues(alpha: 0.12))
            : const SizedBox.shrink(),
      KitPart.calendarToday =>
        selected
            ? _frame(p, fill: cyber.primary, border: cyber.accent, glow: 0.7)
            : _frame(
                p,
                fill: cyber.accent.withValues(alpha: hot ? 0.16 : 0.06),
                border: cyber.accent,
              ),
      KitPart.calendarRange => ColoredBox(
        color: cyber.primary.withValues(alpha: 0.14),
      ),
      KitPart.carouselIndicator =>
        selected
            ? _frame(
                p,
                fill: cyber.primary,
                glow: 0.8,
                glowColor: cyber.primary,
              )
            : _frame(p, fill: muted.withValues(alpha: hot ? 0.8 : 0.45)),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hot ? cyber.primary : muted.withValues(alpha: 0.4),
          thickness: hot ? 2 : 1,
        ),
      ),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => Padding(
        padding: const EdgeInsets.all(2),
        child: ColoredBox(
          color: cyber.primary.withValues(alpha: hot ? 0.6 : 0.35),
        ),
      ),
      KitPart.kbd => _frame(
        p,
        fill: cyber.surfaceRaised,
        border: muted.withValues(alpha: 0.6),
      ),
    };
    // Disabled controls lose their glow and dim, as in the kit's own widgets.
    return disabled ? Opacity(opacity: 0.4, child: painted) : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final bool selected = spec.has(WidgetState.selected);
    final bool hot =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    if (spec.has(WidgetState.disabled)) {
      return cyber.onSurfaceMuted;
    }
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.buttonDestructive ||
      KitPart.badgePrimary ||
      KitPart.badgeSecondary ||
      KitPart.badgeDestructive ||
      KitPart.sliderRange ||
      KitPart.progressIndicator => cyber.onPrimary,
      KitPart.checkbox => selected ? cyber.onPrimary : cyber.onSurface,
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? cyber.onPrimary : cyber.onSurface,
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.badgeOutline ||
      KitPart.radio ||
      KitPart.switchTrack ||
      KitPart.link => cyber.primary,
      KitPart.buttonSecondary => cyber.secondary,
      KitPart.alertDestructive => cyber.danger,
      KitPart.menuItem when spec.has(WidgetState.error) => cyber.danger,
      KitPart.tab || KitPart.toggle || KitPart.toolbarButton =>
        selected
            ? cyber.primary
            : (hot ? cyber.onSurface : cyber.onSurfaceMuted),
      KitPart.navItem || KitPart.listItem || KitPart.menubarItem =>
        selected
            ? cyber.primary
            : (hot ? cyber.onSurface : cyber.onSurfaceMuted),
      KitPart.avatar => cyber.secondary,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd => cyber.onSurfaceMuted,
      KitPart.page ||
      KitPart.card ||
      KitPart.alert ||
      KitPart.statusField ||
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
      KitPart.scrollbarButton => cyber.onSurface,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // The kit's corner brackets, just outside the box. Small parts get
    // shorter arms so the brackets do not meet.
    final bool small = switch (part) {
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.sliderThumb ||
      KitPart.carouselIndicator ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.link ||
      KitPart.kbd => true,
      _ => false,
    };
    return CustomPaint(
      painter: CyberFocusPainter(
        color: cyber.accent,
        gap: small ? 3 : 4,
        length: small ? 5 : 8,
      ),
    );
  }

  @override
  Color barrier(KitThemeData theme) => cyber.background.withValues(alpha: 0.75);

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) => other is CyberSkin && other.cyber == cyber;

  @override
  int get hashCode => cyber.hashCode;
}

/// Cuts a progress fill into segments, like the kit's own progress bar.
class _SegmentPainter extends CustomPainter {
  const _SegmentPainter(this.gap);

  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    const double step = 8;
    final Paint p = Paint()
      ..color = gap
      ..strokeWidth = 2;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_SegmentPainter old) => old.gap != gap;
}
