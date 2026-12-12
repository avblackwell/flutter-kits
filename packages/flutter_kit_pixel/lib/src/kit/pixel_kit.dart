import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// The pixel art look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: PixelKit.dusk(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: notched one-pixel outlines, two-tone bevels, hard drop shadows,
/// blocky progress bars and the bundled bitmap-style font.
abstract final class PixelKit {
  /// The dark palette: deep navy surfaces with warm accents.
  ///
  /// [pixelSize] is the size of one art pixel. It only changes how chunky
  /// the painting is, never the size of anything.
  static KitThemeData dusk({double pixelSize = 2}) =>
      fromPalette(PixelThemeData.dusk(pixelSize: pixelSize));

  /// The light palette: parchment surfaces with grassy and berry accents.
  static KitThemeData daybreak({double pixelSize = 2}) =>
      fromPalette(PixelThemeData.daybreak(pixelSize: pixelSize));

  /// The font family of the bundled pixel font, as the shared widgets need
  /// it (with the package prefix).
  static const String fontFamily =
      'packages/$kPixelFontPackage/$kPixelFontFamily';

  /// Builds a kit theme from any pixel palette.
  static KitThemeData fromPalette(PixelThemeData p) {
    final bool dark = p.brightness == Brightness.dark;
    return KitThemeData(
      name: dark ? 'Pixel dusk' : 'Pixel daybreak',
      brightness: p.brightness,
      skin: PixelSkin(p),
      motion: const KitMotion(
        fast: Duration.zero,
        normal: Duration(milliseconds: 120),
        slow: Duration(milliseconds: 160),
        curve: PixelSteppedCurve(4),
        pulse: Duration(milliseconds: 1000),
      ),
      // The bitmap font has a single weight.
      typography: const KitTypography(
        fontFamily: fontFamily,
        monoFontFamily: fontFamily,
        medium: FontWeight.w400,
        strong: FontWeight.w400,
      ),
      colors: KitColors(
        background: p.background,
        foreground: p.text,
        card: p.surface,
        cardForeground: p.text,
        popover: p.surface,
        popoverForeground: p.text,
        primary: p.primary,
        primaryForeground: p.onPrimary,
        secondary: p.secondary,
        secondaryForeground: p.onSecondary,
        muted: p.surfaceSunken,
        mutedForeground: p.textMuted,
        accent: p.surfaceSunken,
        accentForeground: p.text,
        destructive: p.danger,
        destructiveForeground: p.onDanger,
        border: p.outline,
        input: p.surfaceSunken,
        ring: p.focus,
        selection: p.primary.withValues(alpha: 0.35),
      ),
    );
  }
}

/// The painter behind [PixelKit]: chunky notched frames with bevels and
/// hard shadows, all snapped to the art pixel grid.
class PixelSkin extends KitSkin {
  /// Creates the skin for a pixel palette.
  const PixelSkin(this.palette);

  /// The pixel palette the frames are drawn with.
  final PixelThemeData palette;

  double get _p => palette.pixelSize;

  static Color _lighten(Color c) =>
      Color.lerp(c, const Color(0xFFFFFFFF), 0.15)!;

  /// The hover shade of a filled button: lighter for light fills (which
  /// carry dark text) and darker for dark fills (which carry light text), so
  /// hovering never weakens the label.
  static Color _hoverFill(Color c) => c.computeLuminance() > 0.35
      ? _lighten(c)
      : Color.lerp(c, const Color(0xFF000000), 0.12)!;

  /// A pixel frame. With no [color] it uses the palette's surface colors and
  /// bevels; with a [color] the bevels are derived from it.
  Widget _frame({
    PixelBevel bevel = PixelBevel.raised,
    Color? color,
    Color? outline,
    bool shadow = false,
    bool notched = true,
  }) {
    PixelDecoration d = PixelDecoration.fromTheme(
      palette,
      bevel: bevel,
      color: color,
      shadow: shadow,
      notched: notched,
    );
    if (outline != null) {
      d = d.copyWith(outline: outline);
    }
    return DecoratedBox(decoration: d);
  }

  /// A raised button face that sinks into its drop shadow while pressed.
  ///
  /// The sink is a paint-only translation: the box never moves.
  Widget _button(Color base, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return _frame(color: palette.disabled);
    }
    if (spec.has(WidgetState.pressed)) {
      return Transform.translate(
        offset: Offset(_p, _p),
        child: _frame(bevel: PixelBevel.sunken, color: base),
      );
    }
    return _frame(
      color: spec.has(WidgetState.hovered) ? _hoverFill(base) : base,
      shadow: true,
    );
  }

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final PixelThemeData c = palette;
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => ColoredBox(color: c.background),
      KitPart.card ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.sheet ||
      KitPart.tooltip => _frame(shadow: true),
      KitPart.buttonPrimary => _button(c.primary, spec),
      KitPart.buttonSecondary => _button(c.secondary, spec),
      KitPart.buttonDestructive => _button(c.danger, spec),
      KitPart.buttonOutline => _button(c.surface, spec),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        disabled
            ? const SizedBox.shrink()
            : pressed
            ? _frame(bevel: PixelBevel.sunken)
            : hovered
            ? _frame()
            : const SizedBox.shrink(),
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _frame(bevel: PixelBevel.sunken, color: c.secondary)
            : hovered
            ? _frame()
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _frame(color: c.primary),
      KitPart.badgeSecondary => _frame(color: c.secondary),
      KitPart.badgeOutline => _frame(bevel: PixelBevel.flat, color: c.surface),
      KitPart.badgeDestructive => _frame(color: c.danger),
      KitPart.alert ||
      KitPart.statusField => _frame(bevel: PixelBevel.flat, color: c.surface),
      KitPart.alertDestructive => _frame(
        bevel: PixelBevel.flat,
        color: c.surface,
        outline: c.danger,
      ),
      KitPart.input => _frame(
        bevel: PixelBevel.sunken,
        outline: error ? c.danger : null,
      ),
      KitPart.checkbox => _frame(
        bevel: PixelBevel.sunken,
        color: selected ? c.primary : null,
        outline: error ? c.danger : null,
      ),
      KitPart.radio => CustomPaint(
        painter: _PixelDiscPainter(
          pixel: _p,
          fill: c.surfaceSunken,
          outline: error ? c.danger : c.outline,
          shade: c.shade,
        ),
      ),
      KitPart.switchTrack => _frame(
        bevel: PixelBevel.sunken,
        color: selected ? c.secondary : null,
      ),
      KitPart.switchThumb => _frame(),
      KitPart.sliderTrack || KitPart.progressTrack => _frame(
        bevel: PixelBevel.flat,
        color: c.surfaceSunken,
      ),
      KitPart.sliderRange => _frame(bevel: PixelBevel.flat, color: c.primary),
      KitPart.sliderThumb => _frame(color: c.surface, shadow: !disabled),
      KitPart.progressIndicator => CustomPaint(
        painter: _BlocksPainter(pixel: _p, color: c.success),
      ),
      KitPart.separator => CustomPaint(
        painter: _DashPainter(pixel: _p, color: c.textMuted),
      ),
      KitPart.tabList => _frame(bevel: PixelBevel.sunken),
      KitPart.tab =>
        selected
            ? _frame()
            : hovered || pressed
            ? ColoredBox(color: _lighten(c.surfaceSunken))
            : const SizedBox.shrink(),
      KitPart.menuItem =>
        hovered || pressed
            ? ColoredBox(color: error ? c.danger : c.primary)
            : const SizedBox.shrink(),
      // The title strip sits inside the dialog's outline and bevel.
      KitPart.dialogHeader => Padding(
        padding: EdgeInsets.fromLTRB(_p * 2, _p * 2, _p * 2, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.primary,
            border: Border(
              bottom: BorderSide(color: c.outline, width: _p),
            ),
          ),
        ),
      ),
      KitPart.avatar => _frame(bevel: PixelBevel.sunken, color: c.secondary),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: CustomPaint(
          painter: _DitherPainter(pixel: _p, a: c.surfaceSunken, b: c.shade),
        ),
      ),
      KitPart.link => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _frame(notched: false),
      KitPart.menubarItem =>
        selected || pressed
            ? ColoredBox(color: c.primary)
            : hovered
            ? ColoredBox(color: _lighten(c.surface))
            : const SizedBox.shrink(),
      KitPart.sheetHandle => _frame(bevel: PixelBevel.flat, color: c.shade),
      KitPart.toast => _frame(color: error ? c.danger : null, shadow: true),
      KitPart.accordionTrigger =>
        hovered || pressed
            ? ColoredBox(color: c.surfaceSunken)
            : const SizedBox.shrink(),
      KitPart.sidebar => _frame(notched: false),
      KitPart.navItem || KitPart.listItem =>
        selected
            ? _frame(color: c.primary)
            : hovered || pressed
            ? ColoredBox(color: c.surfaceSunken)
            : const SizedBox.shrink(),
      KitPart.table => _frame(bevel: PixelBevel.flat, color: c.surface),
      KitPart.tableHeader || KitPart.tableColumnHeader => DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          border: Border(
            bottom: BorderSide(color: c.outline, width: _p),
          ),
        ),
      ),
      KitPart.tableRow =>
        selected
            ? ColoredBox(color: c.primary)
            : hovered
            ? ColoredBox(color: c.surfaceSunken)
            : const SizedBox.shrink(),
      KitPart.calendarDay =>
        selected
            ? _frame(color: c.primary)
            : hovered || pressed
            ? _frame(bevel: PixelBevel.sunken)
            : const SizedBox.shrink(),
      KitPart.calendarToday => _frame(
        bevel: PixelBevel.flat,
        color: selected ? c.primary : c.surfaceSunken,
        outline: c.focus,
      ),
      KitPart.calendarRange => ColoredBox(
        color: c.primary.withValues(alpha: 0.3),
      ),
      KitPart.carouselIndicator => _frame(
        bevel: PixelBevel.flat,
        color: selected ? c.primary : c.surfaceSunken,
      ),
      KitPart.resizeHandle => _frame(bevel: PixelBevel.flat, color: c.shade),
      KitPart.scrollbarTrack => ColoredBox(color: c.surfaceSunken),
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => _frame(notched: false),
      KitPart.kbd => _frame(shadow: true),
    };
    // Buttons paint their own disabled face; everything else fades.
    final bool ownDisabled = switch (p) {
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonDestructive ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton => true,
      _ => false,
    };
    return disabled && !ownDisabled
        ? Opacity(opacity: 0.5, child: painted)
        : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final PixelThemeData c = palette;
    if (spec.has(WidgetState.disabled)) {
      return c.textMuted;
    }
    final bool selected = spec.has(WidgetState.selected);
    final bool highlighted =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.badgePrimary ||
      KitPart.dialogHeader => c.onPrimary,
      KitPart.buttonSecondary || KitPart.badgeSecondary => c.onSecondary,
      KitPart.buttonDestructive || KitPart.badgeDestructive => c.onDanger,
      KitPart.toggle ||
      KitPart.toolbarButton => selected ? c.onSecondary : c.text,
      KitPart.checkbox => selected ? c.onPrimary : c.text,
      KitPart.radio => selected ? c.primary : c.text,
      KitPart.menuItem =>
        highlighted
            ? (spec.has(WidgetState.error) ? c.onDanger : c.onPrimary)
            : (spec.has(WidgetState.error) ? c.danger : c.text),
      KitPart.menubarItem =>
        selected || spec.has(WidgetState.pressed) ? c.onPrimary : c.text,
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday => selected ? c.onPrimary : c.text,
      KitPart.avatar => c.onSecondary,
      KitPart.link => c.secondary,
      KitPart.toast => spec.has(WidgetState.error) ? c.onDanger : c.text,
      KitPart.alertDestructive => c.danger,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.switchTrack ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderRange ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.tab ||
      KitPart.tooltip ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.skeleton ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.accordionTrigger ||
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton ||
      KitPart.kbd => c.text,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Rows inside lists and panels get the dashes just inside their box;
    // everything else gets them two art pixels outside, as the original
    // pixel widgets did.
    final double inflate = switch (part) {
      KitPart.menuItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.accordionTrigger ||
      KitPart.menubarItem ||
      KitPart.tab => 0,
      _ => _p * 2,
    };
    return CustomPaint(
      painter: _FocusPainter(color: palette.focus, pixel: _p, inflate: inflate),
    );
  }

  // Square everywhere: clipped content (an avatar image) keeps hard corners,
  // and the radio dot is a square pixel.
  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) =>
      const RoundedRectangleBorder();

  @override
  Color barrier(KitThemeData theme) => palette.outline.withValues(alpha: 0.6);

  @override
  double get glyphStrokeWidth => _p;

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is PixelSkin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

double _snap(double v, double p) => (v / p).floorToDouble() * p;

/// A stepped, circle-like disc: a pixel octagon with an outline and a
/// one-pixel inner shade on the top-left.
class _PixelDiscPainter extends CustomPainter {
  const _PixelDiscPainter({
    required this.pixel,
    required this.fill,
    required this.outline,
    required this.shade,
  });

  final double pixel;
  final Color fill;
  final Color outline;
  final Color shade;

  void _disc(Canvas canvas, Rect r, double cut, Paint paint) {
    // Three stacked rectangles give a stepped circle.
    canvas
      ..drawRect(
        Rect.fromLTRB(r.left + cut, r.top, r.right - cut, r.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(r.left, r.top + cut, r.right, r.bottom - cut),
        paint,
      )
      ..drawRect(r.deflate(cut / 2), paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double p = pixel;
    final double cut = _snap(
      size.shortestSide / 4,
      p,
    ).clamp(p, double.infinity);
    final Paint paint = Paint()..isAntiAlias = false;
    _disc(canvas, r, cut, paint..color = outline);
    final Rect inner = r.deflate(p);
    if (inner.isEmpty) {
      return;
    }
    _disc(canvas, inner, cut, paint..color = shade);
    final Rect face = Rect.fromLTRB(
      inner.left + p,
      inner.top + p,
      inner.right,
      inner.bottom,
    );
    if (!face.isEmpty) {
      _disc(canvas, face, cut - p > 0 ? cut - p : p, paint..color = fill);
    }
  }

  @override
  bool shouldRepaint(_PixelDiscPainter old) =>
      old.pixel != pixel ||
      old.fill != fill ||
      old.outline != outline ||
      old.shade != shade;
}

/// A segmented bar fill with a one-pixel shine along the top.
class _BlocksPainter extends CustomPainter {
  const _BlocksPainter({required this.pixel, required this.color});

  final double pixel;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixel;
    final Rect inner = (Offset.zero & size).deflate(p);
    if (inner.isEmpty) {
      return;
    }
    canvas
      ..save()
      ..clipRect(inner);
    final Paint fill = Paint()
      ..color = color
      ..isAntiAlias = false;
    final Paint shine = Paint()
      ..color = const Color(0x55FFFFFF)
      ..isAntiAlias = false;
    for (double x = inner.left; x < inner.right; x += p * 3) {
      final Rect block = Rect.fromLTWH(x, inner.top, p * 2, inner.height);
      canvas.drawRect(block, fill);
      if (inner.height > p * 2) {
        canvas.drawRect(Rect.fromLTWH(x, inner.top, p * 2, p), shine);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlocksPainter old) =>
      old.pixel != pixel || old.color != color;
}

/// A dashed divider along the long side of its box.
class _DashPainter extends CustomPainter {
  const _DashPainter({required this.pixel, required this.color});

  final double pixel;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final double p = pixel;
    if (size.width >= size.height) {
      for (double x = 0; x < size.width; x += p * 3) {
        final double w = (size.width - x).clamp(0, p * 2).toDouble();
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
    } else {
      for (double y = 0; y < size.height; y += p * 3) {
        final double h = (size.height - y).clamp(0, p * 2).toDouble();
        canvas.drawRect(Rect.fromLTWH(0, y, size.width, h), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.pixel != pixel || old.color != color;
}

/// A checkerboard of art pixels, for loading placeholders.
class _DitherPainter extends CustomPainter {
  const _DitherPainter({required this.pixel, required this.a, required this.b});

  final double pixel;
  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixel;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = a);
    final Paint paint = Paint()
      ..color = b
      ..isAntiAlias = false;
    int row = 0;
    for (double y = 0; y < size.height; y += p, row++) {
      for (double x = row.isEven ? 0 : p; x < size.width; x += p * 2) {
        canvas.drawRect(Rect.fromLTWH(x, y, p, p), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DitherPainter old) =>
      old.pixel != pixel || old.a != a || old.b != b;
}

/// The kit's dashed focus outline, [inflate] logical pixels outside the box.
class _FocusPainter extends CustomPainter {
  const _FocusPainter({
    required this.color,
    required this.pixel,
    required this.inflate,
  });

  final Color color;
  final double pixel;
  final double inflate;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final Rect r = (Offset.zero & size).inflate(inflate);
    final double p = pixel;
    if (r.width < p * 3 || r.height < p * 3) {
      return;
    }
    // Dashed pixel border: every other run of two art pixels.
    for (double x = r.left + p; x < r.right - p; x += p * 4) {
      final double w = (r.right - p - x).clamp(0, p * 2).toDouble();
      canvas
        ..drawRect(Rect.fromLTWH(x, r.top, w, p), paint)
        ..drawRect(Rect.fromLTWH(x, r.bottom - p, w, p), paint);
    }
    for (double y = r.top + p; y < r.bottom - p; y += p * 4) {
      final double h = (r.bottom - p - y).clamp(0, p * 2).toDouble();
      canvas
        ..drawRect(Rect.fromLTWH(r.left, y, p, h), paint)
        ..drawRect(Rect.fromLTWH(r.right - p, y, p, h), paint);
    }
  }

  @override
  bool shouldRepaint(_FocusPainter old) =>
      old.color != color || old.pixel != pixel || old.inflate != inflate;
}
