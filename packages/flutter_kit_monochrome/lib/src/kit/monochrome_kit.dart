import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme_data.dart';

/// The Monochrome look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: MonochromeKit.light(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: one-bit ink on paper, dithered grays, pinstriped title strips,
/// hard drop shadows and dotted focus rectangles.
abstract final class MonochromeKit {
  /// Black ink on white paper.
  static KitThemeData light() => fromPalette(const MonoThemeData());

  /// White ink on black paper.
  static KitThemeData dark() => fromPalette(const MonoThemeData.inverted());

  /// Builds a kit theme from any monochrome palette, such as a green or
  /// amber phosphor made with [MonoThemeData.copyWith].
  ///
  /// Only the colors, [MonoThemeData.pixel], [MonoThemeData.borderWidth],
  /// [MonoThemeData.shadowDepth], [MonoThemeData.buttonRadius],
  /// [MonoThemeData.disabledPattern] and [MonoThemeData.selectionColor] are
  /// used. Sizes and text sizes come from `KitMetrics`, as in every kit.
  static KitThemeData fromPalette(MonoThemeData p) {
    final bool dark = p.paper.computeLuminance() < p.ink.computeLuminance();
    // A one-bit screen has no gray. The few tokens that shared widgets read
    // directly (muted text, placeholders) get a half-strength ink so they
    // still read as secondary.
    final Color mutedInk = p.ink.withValues(alpha: p.ink.a * 0.6);
    final Color tint = Color.lerp(p.paper, p.ink, 0.12)!;
    return KitThemeData(
      name: dark ? 'Monochrome dark' : 'Monochrome',
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: MonochromeSkin(p),
      motion: KitMotion(
        fast: Duration.zero,
        normal: p.animationDuration,
        slow: Duration.zero,
        curve: Curves.linear,
        pulse: const Duration(milliseconds: 1600),
      ),
      typography: KitTypography(
        fontFamily: p.textStyle.fontFamily,
        fontFamilyFallback: p.textStyle.fontFamilyFallback,
        // The bundled face has a single, already heavy weight.
        medium: FontWeight.w400,
        strong: FontWeight.w400,
      ),
      colors: KitColors(
        background: p.paper,
        foreground: p.ink,
        card: p.paper,
        cardForeground: p.ink,
        popover: p.paper,
        popoverForeground: p.ink,
        primary: p.ink,
        primaryForeground: p.paper,
        secondary: p.paper,
        secondaryForeground: p.ink,
        muted: tint,
        mutedForeground: mutedInk,
        accent: p.ink,
        accentForeground: p.paper,
        destructive: p.ink,
        destructiveForeground: p.paper,
        border: p.ink,
        input: p.ink,
        ring: p.ink,
        selection: p.selectionColor,
      ),
    );
  }
}

/// How a monochrome surface is filled.
enum _Fill { none, paper, ink, pattern }

/// Which edges a surface outlines.
enum _Edges { all, bottom, topAndBottom }

/// The painter behind [MonochromeKit]: strictly one-bit ink and paper,
/// dithered fills, stair-stepped corners and dotted focus rectangles.
///
/// Selection and pressing invert a surface (ink fill, paper text), as on
/// the classic one-bit desktops. Disabled surfaces drop their ink fill and
/// are grayed out with the palette's [MonoThemeData.disabledPattern].
class MonochromeSkin extends KitSkin {
  /// Creates the skin for a monochrome palette.
  const MonochromeSkin(this.palette);

  /// The ink, paper and pixel settings everything is drawn with.
  final MonoThemeData palette;

  double get _px => palette.pixel;
  double get _s => palette.stroke;

  double _radius(KitPart part) => switch (part) {
    KitPart.buttonPrimary ||
    KitPart.buttonSecondary ||
    KitPart.buttonOutline ||
    KitPart.buttonGhost ||
    KitPart.spinnerButton ||
    KitPart.buttonDestructive ||
    KitPart.toggle ||
    KitPart.toolbarButton => palette.buttonRadius,
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive ||
    KitPart.tabList ||
    KitPart.tab ||
    KitPart.navItem ||
    KitPart.listItem ||
    KitPart.kbd => 4 * _px,
    KitPart.page ||
    KitPart.card ||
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
    KitPart.separator ||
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
    KitPart.sheetHandle ||
    KitPart.toast ||
    KitPart.accordionTrigger ||
    KitPart.sidebar ||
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
    KitPart.scrollbarThumb ||
    KitPart.scrollbarButton => 0,
  };

  /// Whether [spec] is drawn inverted: an ink fill with paper text on it.
  ///
  /// [paint] and [foreground] both read this, so text always lands on the
  /// opposite color. Disabled surfaces are never inverted.
  bool _inverted(KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return false;
    }
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.buttonDestructive => pressed,
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.tab => selected || pressed,
      KitPart.badgePrimary || KitPart.badgeDestructive => true,
      KitPart.menuItem => hovered || pressed,
      KitPart.menubarItem => selected || pressed,
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday => selected,
      KitPart.toast => spec.has(WidgetState.error),
      KitPart.page ||
      KitPart.card ||
      KitPart.badgeSecondary ||
      KitPart.badgeOutline ||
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
      KitPart.separator ||
      KitPart.tabList ||
      KitPart.tooltip ||
      KitPart.popover ||
      KitPart.dialog ||
      KitPart.dialogHeader ||
      KitPart.avatar ||
      KitPart.skeleton ||
      KitPart.link ||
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
      KitPart.kbd => false,
    };
  }

  Widget _box(
    KitPart part, {
    _Fill fill = _Fill.paper,
    MonoPattern pattern = MonoPattern.gray50,
    double frame = 0,
    bool dotted = false,
    bool shadow = false,
    double inner = 0,
    double ring = 0,
    bool round = false,
    _Edges edges = _Edges.all,
    Offset origin = Offset.zero,
  }) => CustomPaint(
    painter: _BoxPainter(
      palette: palette,
      fill: fill,
      pattern: pattern,
      frame: frame,
      dotted: dotted,
      shadow: shadow,
      inner: inner,
      ring: ring,
      radius: _radius(part),
      round: round,
      edges: edges,
      origin: origin,
    ),
  );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool focused = spec.has(WidgetState.focused);
    final bool error = spec.has(WidgetState.error);
    final bool disabled = spec.has(WidgetState.disabled);
    final _Fill face = _inverted(spec) ? _Fill.ink : _Fill.paper;
    final double s = _s;
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => ColoredBox(color: palette.paper),
      KitPart.card ||
      KitPart.popover ||
      KitPart.sheet => _box(p, frame: s, shadow: true),
      // The default button wears the heavy outer ring.
      KitPart.buttonPrimary => _box(
        p,
        fill: face,
        frame: hovered && !pressed ? 2 * s : s,
        ring: 4 * _px,
      ),
      // A hard one-pixel shadow lifts the lower-emphasis button off the
      // page; it drops when pressed.
      KitPart.buttonSecondary => _box(
        p,
        fill: face,
        frame: hovered && !pressed ? 2 * s : s,
        shadow: !pressed,
      ),
      KitPart.buttonOutline => _box(
        p,
        fill: face,
        frame: hovered && !pressed ? 2 * s : s,
      ),
      // A dangerous action gets the alert's double keyline. It used to be
      // solid ink, which made it louder than the default button.
      KitPart.buttonDestructive => _box(
        p,
        fill: face,
        frame: hovered && !pressed ? 2 * s : s,
        inner: s,
      ),
      KitPart.buttonGhost || KitPart.spinnerButton =>
        pressed || hovered
            ? _box(p, fill: face, frame: s)
            : const SizedBox.shrink(),
      KitPart.toggle || KitPart.toolbarButton =>
        face == _Fill.ink || hovered
            ? _box(p, fill: face, frame: s)
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _box(p, fill: face, frame: s),
      KitPart.badgeSecondary => _box(p, frame: s, dotted: true),
      KitPart.badgeOutline => _box(p, fill: _Fill.none, frame: s),
      // Ink, with a paper keyline just inside the edge.
      KitPart.badgeDestructive => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _box(p, fill: face, frame: s),
          if (face == _Fill.ink)
            Padding(
              padding: EdgeInsets.all(2 * s),
              child: CustomPaint(
                painter: _BoxPainter(
                  palette: palette.copyWith(
                    ink: palette.paper,
                    paper: palette.ink,
                  ),
                  fill: _Fill.none,
                  frame: s,
                  radius: _radius(p) - 2 * s,
                ),
              ),
            ),
        ],
      ),
      KitPart.alert || KitPart.statusField => _box(p, frame: s),
      KitPart.alertDestructive => _box(p, frame: s, inner: s),
      // An invalid field gets a heavy frame plus a keyline, so it differs
      // clearly from a focused one (heavy frame alone).
      KitPart.input => _box(
        p,
        frame: focused || error ? 2 * s : s,
        inner: error ? s : 0,
      ),
      KitPart.checkbox => _box(p, frame: pressed || error ? 2 * s : s),
      KitPart.radio => _box(
        p,
        frame: pressed || error ? 2 * s : s,
        round: true,
      ),
      // Dithered on the "on" side, as the kit's own switch is.
      KitPart.switchTrack => _box(
        p,
        fill: selected ? _Fill.pattern : _Fill.paper,
        frame: s,
      ),
      KitPart.switchThumb => CustomPaint(painter: _SwitchThumbPainter(palette)),
      KitPart.sliderTrack => _box(p, frame: s),
      KitPart.sliderRange => _box(p, fill: _Fill.pattern, frame: s),
      KitPart.sliderThumb => CustomPaint(
        painter: _SliderThumbPainter(palette, heavy: pressed || hovered),
      ),
      KitPart.progressTrack => _box(p, frame: s),
      KitPart.progressIndicator => _box(
        p,
        fill: _Fill.pattern,
        pattern: MonoPattern.gray75,
        frame: s,
      ),
      KitPart.separator => ColoredBox(color: palette.ink),
      KitPart.tabList => _box(p, frame: s),
      KitPart.tab =>
        face == _Fill.ink || hovered
            ? _box(p, fill: face, frame: s)
            : const SizedBox.shrink(),
      KitPart.tooltip => _box(p, frame: s, shadow: true),
      KitPart.menuItem =>
        face == _Fill.ink ? _box(p, fill: face) : const SizedBox.shrink(),
      KitPart.dialog => _box(p, frame: s, shadow: true),
      KitPart.dialogHeader => CustomPaint(painter: _TitleBarPainter(palette)),
      KitPart.avatar => _box(p, frame: s, round: true),
      // The dither marches sideways as the pulse runs.
      KitPart.skeleton => ClipRect(
        child: _box(
          p,
          fill: _Fill.pattern,
          pattern: MonoPattern.gray25,
          origin: Offset((spec.animation * 8).floorToDouble() * _px, 0),
        ),
      ),
      KitPart.link || KitPart.accordionTrigger => const SizedBox.shrink(),
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _box(p, frame: s, edges: _Edges.bottom),
      KitPart.menubarItem =>
        face == _Fill.ink
            ? _box(p, fill: face)
            : hovered
            ? _box(p, fill: _Fill.none, frame: s)
            : const SizedBox.shrink(),
      KitPart.sheetHandle => _box(p, fill: _Fill.ink),
      KitPart.toast => _box(p, fill: face, frame: s, shadow: true),
      KitPart.sidebar => _box(p, frame: s),
      KitPart.navItem || KitPart.listItem || KitPart.calendarDay =>
        face == _Fill.ink
            ? _box(p, fill: face)
            : hovered
            ? _box(p, fill: _Fill.none, frame: s)
            : const SizedBox.shrink(),
      KitPart.table => _box(p, fill: _Fill.none, frame: s),
      KitPart.tableHeader || KitPart.tableColumnHeader => _box(
        p,
        fill: _Fill.none,
        frame: 2 * s,
        edges: _Edges.bottom,
      ),
      KitPart.tableRow =>
        face == _Fill.ink
            ? _box(p, fill: face)
            : _box(
                p,
                fill: _Fill.none,
                frame: hovered ? 2 * s : s,
                dotted: !hovered,
                edges: _Edges.bottom,
              ),
      KitPart.calendarToday => _box(p, fill: face, frame: s),
      // Dotted rules above and below the run of days.
      KitPart.calendarRange => _box(
        p,
        fill: _Fill.none,
        frame: s,
        dotted: true,
        edges: _Edges.topAndBottom,
      ),
      KitPart.carouselIndicator => _box(
        p,
        fill: selected ? _Fill.ink : _Fill.paper,
        frame: s,
        round: true,
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          palette.ink,
          thickness: hovered || pressed || focused ? 2 * s : s,
        ),
      ),
      KitPart.scrollbarTrack => _box(p, fill: _Fill.pattern, frame: s),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => _box(p, frame: s),
      // A keycap: framed, with a one-pixel shadow under it.
      KitPart.kbd => _box(p, frame: s, shadow: true),
    };
    if (!disabled) {
      return painted;
    }
    // Gray out with the disabled dither: paper over every other pixel.
    return CustomPaint(
      foregroundPainter: _MaskPainter(palette),
      child: painted,
    );
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return theme.colors.mutedForeground;
    }
    return _inverted(spec) ? palette.paper : palette.ink;
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Rows and cells get the dotted rectangle inside their box; small
    // controls get it two pixels outside. Text fields show focus with their
    // heavier frame and caret.
    final double inset = switch (part) {
      KitPart.input => double.nan,
      KitPart.menuItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.menubarItem ||
      KitPart.accordionTrigger ||
      KitPart.tab => 2 * _px,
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
      KitPart.checkbox ||
      KitPart.radio ||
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
      KitPart.avatar ||
      KitPart.skeleton ||
      KitPart.link ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar ||
      KitPart.sheet ||
      KitPart.sheetHandle ||
      KitPart.toast ||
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
      KitPart.kbd => -2 * _px,
    };
    if (inset.isNaN) {
      return const SizedBox.shrink();
    }
    return CustomPaint(painter: _DottedRectPainter(palette, inset));
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.carouselIndicator => const CircleBorder(),
    _ => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius(part)),
    ),
  };

  /// One-bit screens have no translucent scrim; the dialog's frame and hard
  /// shadow set it apart instead.
  @override
  Color barrier(KitThemeData theme) => const Color(0x00000000);

  @override
  double get glyphStrokeWidth => 2 * _px;

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is MonochromeSkin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

/// Fills, outlines and shadows one box, without antialiasing.
class _BoxPainter extends CustomPainter {
  const _BoxPainter({
    required this.palette,
    this.fill = _Fill.paper,
    this.pattern = MonoPattern.gray50,
    this.frame = 0,
    this.dotted = false,
    this.shadow = false,
    this.inner = 0,
    this.ring = 0,
    this.radius = 0,
    this.round = false,
    this.edges = _Edges.all,
    this.origin = Offset.zero,
  });

  final MonoThemeData palette;
  final _Fill fill;
  final MonoPattern pattern;
  final double frame;
  final bool dotted;
  final bool shadow;
  final double inner;
  final double ring;
  final double radius;
  final bool round;
  final _Edges edges;
  final Offset origin;

  Paint _solid(Color color) => Paint()
    ..color = color
    ..isAntiAlias = false;

  Paint _pattern(MonoPattern pattern) => MonoPatternCache.paint(
    pattern,
    ink: palette.ink,
    paper: palette.paper,
    pixel: palette.pixel,
    origin: origin,
  );

  RRect _shape(Rect r, double radius) => RRect.fromRectAndRadius(
    r,
    Radius.circular(radius.clamp(0, r.shortestSide / 2)),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outer = Offset.zero & size;
    final double px = palette.pixel;
    if (shadow) {
      MonoPainting.dropShadow(canvas, outer, palette.ink, palette.shadow);
    }
    if (ring > 0) {
      final RRect ringShape = _shape(outer, radius + ring);
      canvas.drawDRRect(
        ringShape,
        ringShape.deflate(3 * px),
        _solid(palette.ink),
      );
    }
    final Rect box = outer.deflate(ring);
    if (box.isEmpty) {
      return;
    }
    final RRect shape = _shape(box, round ? box.shortestSide / 2 : radius);
    switch (fill) {
      case _Fill.none:
        break;
      case _Fill.paper:
        canvas.drawRRect(shape, _solid(palette.paper));
      case _Fill.ink:
        canvas.drawRRect(shape, _solid(palette.ink));
      case _Fill.pattern:
        canvas.drawRRect(shape, _pattern(pattern));
    }
    if (frame <= 0) {
      return;
    }
    final Paint line = dotted
        ? MonoPatternCache.paint(
            MonoPattern.gray50,
            ink: palette.ink,
            paper: const Color(0x00000000),
            pixel: px,
          )
        : _solid(palette.ink);
    switch (edges) {
      case _Edges.bottom:
        canvas.drawRect(
          Rect.fromLTWH(box.left, box.bottom - frame, box.width, frame),
          line,
        );
      case _Edges.topAndBottom:
        canvas
          ..drawRect(Rect.fromLTWH(box.left, box.top, box.width, frame), line)
          ..drawRect(
            Rect.fromLTWH(box.left, box.bottom - frame, box.width, frame),
            line,
          );
      case _Edges.all:
        if (shape.deflate(frame).isEmpty) {
          canvas.drawRRect(shape, line);
          return;
        }
        canvas.drawDRRect(shape, shape.deflate(frame), line);
        if (inner > 0) {
          final RRect second = shape.deflate(frame + 2 * px);
          if (!second.deflate(inner).isEmpty) {
            canvas.drawDRRect(second, second.deflate(inner), line);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.palette != palette ||
      old.fill != fill ||
      old.pattern != pattern ||
      old.frame != frame ||
      old.dotted != dotted ||
      old.shadow != shadow ||
      old.inner != inner ||
      old.ring != ring ||
      old.radius != radius ||
      old.round != round ||
      old.edges != edges ||
      old.origin != origin;
}

/// The title strip of a dialog: pinstripes above and below a clear band
/// for the title, and a rule along the bottom.
class _TitleBarPainter extends CustomPainter {
  const _TitleBarPainter(this.palette);

  final MonoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final double px = palette.pixel;
    final double s = palette.stroke;
    // The strip sits inside the dialog's frame.
    final Rect r = Rect.fromLTRB(s, s, size.width - s, size.height);
    if (r.isEmpty) {
      return;
    }
    MonoPainting.fill(canvas, r, palette.paper);
    // Leave a band in the middle for the title text and close button.
    final double band = (r.height * 0.6 / px).floorToDouble() * px;
    final double top = r.top + ((r.height - s - band) / 2 / px).floor() * px;
    final List<Rect> stripes = <Rect>[
      Rect.fromLTRB(r.left + 2 * px, r.top + 2 * px, r.right - 2 * px, top),
      Rect.fromLTRB(
        r.left + 2 * px,
        top + band,
        r.right - 2 * px,
        r.bottom - s - 2 * px,
      ),
    ];
    for (final Rect stripe in stripes) {
      if (stripe.height >= px) {
        MonoPainting.fillPattern(
          canvas,
          stripe,
          MonoPattern.pinstripe,
          ink: palette.ink,
          paper: palette.paper,
          pixel: px,
          origin: stripe.topLeft,
        );
      }
    }
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(0, size.height - s, size.width, s),
      palette.ink,
    );
  }

  @override
  bool shouldRepaint(_TitleBarPainter old) => old.palette != palette;
}

/// A square switch knob with three grip lines.
class _SwitchThumbPainter extends CustomPainter {
  const _SwitchThumbPainter(this.palette);

  final MonoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect k = Offset.zero & size;
    final double px = palette.pixel;
    MonoPainting.fill(canvas, k, palette.paper);
    MonoPainting.frame(canvas, k, palette.ink, palette.stroke);
    final double grip = k.height - 8 * px;
    if (grip <= 0) {
      return;
    }
    for (int i = -1; i <= 1; i++) {
      final double x = (k.center.dx / px).floorToDouble() * px + i * 2 * px;
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(x, k.top + 4 * px, px, grip),
        palette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchThumbPainter old) => old.palette != palette;
}

/// The kit's slider thumb: a box with a pointed bottom and a center mark.
class _SliderThumbPainter extends CustomPainter {
  const _SliderThumbPainter(this.palette, {required this.heavy});

  final MonoThemeData palette;
  final bool heavy;

  @override
  void paint(Canvas canvas, Size size) {
    final double px = palette.pixel;
    final double w = size.width;
    final double h = size.height;
    final double body = (h * 0.65 / px).floorToDouble() * px;
    final Path thumb = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, body)
      ..lineTo(w / 2, h)
      ..lineTo(0, body)
      ..close();
    final double stroke = palette.stroke * (heavy ? 2 : 1);
    canvas
      ..drawPath(
        thumb,
        Paint()
          ..color = palette.paper
          ..isAntiAlias = false,
      )
      ..save()
      ..clipPath(thumb, doAntiAlias: false)
      ..drawPath(
        thumb,
        Paint()
          ..color = palette.ink
          ..isAntiAlias = false
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 2,
      )
      ..restore();
    final double cx = (w / 2 / px).floorToDouble() * px;
    if (body > 6 * px) {
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(cx - px / 2, 3 * px, px, body - 4 * px),
        palette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_SliderThumbPainter old) =>
      old.palette != palette || old.heavy != heavy;
}

/// Paints paper over every other pixel to gray a surface out.
class _MaskPainter extends CustomPainter {
  const _MaskPainter(this.palette);

  final MonoThemeData palette;

  @override
  void paint(Canvas canvas, Size size) {
    MonoPainting.fillPattern(
      canvas,
      Offset.zero & size,
      palette.disabledPattern,
      ink: palette.paper,
      paper: const Color(0x00000000),
      pixel: palette.pixel,
    );
  }

  @override
  bool shouldRepaint(_MaskPainter old) => old.palette != palette;
}

/// The kit's focus ring: a dotted rectangle, [inset] inside the box (or
/// outside it when negative).
class _DottedRectPainter extends CustomPainter {
  const _DottedRectPainter(this.palette, this.inset);

  final MonoThemeData palette;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(inset);
    if (r.isEmpty) {
      return;
    }
    MonoPainting.dottedFrame(canvas, r, palette.ink, palette.pixel);
  }

  @override
  bool shouldRepaint(_DottedRectPainter old) =>
      old.palette != palette || old.inset != inset;
}
