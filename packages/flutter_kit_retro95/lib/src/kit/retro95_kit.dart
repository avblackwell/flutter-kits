import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';

/// The Retro95 look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: Retro95Kit.classic(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: beveled grey faces, navy title strips, dotted focus rectangles
/// and no animation.
abstract final class Retro95Kit {
  /// The classic grey-and-navy desktop.
  static KitThemeData classic({String? fontFamily}) =>
      fromPalette(Retro95ThemeData.classic(fontFamily: fontFamily));

  /// The high-contrast desktop: black faces, white text.
  static KitThemeData highContrast({String? fontFamily}) =>
      fromPalette(Retro95ThemeData.highContrast(fontFamily: fontFamily));

  /// Builds a kit theme from any Retro95 palette.
  static KitThemeData fromPalette(Retro95ThemeData p) {
    final bool dark = p.face.computeLuminance() < 0.2;
    return KitThemeData(
      name: dark ? 'Retro95 high contrast' : 'Retro95',
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: Retro95Skin(p),
      motion: KitMotion.none,
      typography: KitTypography(
        fontFamily: p.textStyle.fontFamily,
        medium: FontWeight.w400,
        strong: FontWeight.w700,
      ),
      colors: KitColors(
        background: p.face,
        foreground: p.text,
        card: p.face,
        cardForeground: p.text,
        popover: p.face,
        popoverForeground: p.text,
        primary: p.selection,
        primaryForeground: p.selectionText,
        secondary: p.face,
        secondaryForeground: p.text,
        muted: p.light,
        mutedForeground: Color.lerp(p.text, p.shadow, 0.5)!,
        accent: p.selection,
        accentForeground: p.selectionText,
        destructive: dark ? const Color(0xFFFF0000) : const Color(0xFF800000),
        destructiveForeground: const Color(0xFFFFFFFF),
        border: p.shadow,
        input: p.fieldBackground,
        ring: p.text,
        selection: p.selection,
      ),
    );
  }
}

/// The painter behind [Retro95Kit]: two-pixel bevels drawn on the pixel
/// grid, flat navy highlights and a dotted focus rectangle.
class Retro95Skin extends KitSkin {
  /// Creates the skin for a Retro95 palette.
  const Retro95Skin(this.palette);

  /// The Retro95 colors the bevels are drawn with.
  final Retro95ThemeData palette;

  Retro95BevelColors get _edges => Retro95BevelColors(
    highlight: palette.highlight,
    light: palette.light,
    shadow: palette.shadow,
    darkShadow: palette.darkShadow,
  );

  Widget _bevel(Retro95BevelStyle style, {Color? fill}) => DecoratedBox(
    decoration: ShapeDecoration(
      color: fill ?? palette.face,
      shape: Retro95BevelBorder(style: style, colors: _edges),
    ),
  );

  bool get _highContrast => palette.face.computeLuminance() < 0.2;

  /// The fill of a latched toolbar button or the pushed-in look. The classic
  /// light grey would sit under white text in high contrast, so that palette
  /// keeps its black face.
  Color get _latchedFill => _highContrast ? palette.face : palette.light;

  /// Link text: navy on grey, and the high-contrast desktop's yellow on
  /// black (its purple selection colour is too dark to read as text).
  Color get _linkColor =>
      _highContrast ? const Color(0xFFFFFF00) : palette.selection;

  Widget _flat(Color fill, {Color? border}) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: border == null ? null : Border.all(color: border),
    ),
  );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool pressed = spec.has(WidgetState.pressed);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final Retro95BevelStyle button = pressed
        ? Retro95BevelStyle.pressed
        : Retro95BevelStyle.raised;
    final KitPart p = spec.part;
    return switch (p) {
      KitPart.page => ColoredBox(color: palette.face),
      KitPart.card ||
      KitPart.popover ||
      KitPart.dialog => _bevel(Retro95BevelStyle.window),
      // The default button wears an extra one-pixel black frame.
      KitPart.buttonPrimary => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: palette.darkShadow),
        ),
        child: Padding(padding: const EdgeInsets.all(1), child: _bevel(button)),
      ),
      KitPart.buttonSecondary || KitPart.buttonDestructive => _bevel(button),
      KitPart.buttonOutline => _bevel(
        pressed ? Retro95BevelStyle.sunkenThin : Retro95BevelStyle.raisedThin,
      ),
      // Toolbar-style: flat until hovered.
      // Spinner arrows are small raised buttons that press in.
      KitPart.spinnerButton => _bevel(
        pressed ? Retro95BevelStyle.pressed : Retro95BevelStyle.raised,
      ),
      KitPart.buttonGhost =>
        pressed
            ? _bevel(Retro95BevelStyle.sunkenThin)
            : hovered
            ? _bevel(Retro95BevelStyle.raisedThin)
            : const SizedBox.shrink(),
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _bevel(Retro95BevelStyle.sunkenThin, fill: _latchedFill)
            : hovered
            ? _bevel(Retro95BevelStyle.raisedThin)
            : const SizedBox.shrink(),
      KitPart.badgePrimary => _flat(palette.selection),
      KitPart.badgeSecondary => _bevel(Retro95BevelStyle.sunkenThin),
      KitPart.badgeOutline => _flat(palette.face, border: palette.text),
      KitPart.badgeDestructive => _flat(theme.colors.destructive),
      KitPart.alert ||
      KitPart.alertDestructive => _bevel(Retro95BevelStyle.etched),
      // Status bar panes are shallow wells, as on the classic desktop.
      KitPart.statusField => _bevel(Retro95BevelStyle.sunkenThin),
      KitPart.input || KitPart.checkbox || KitPart.avatar => _bevel(
        Retro95BevelStyle.field,
        fill: disabled ? palette.face : palette.fieldBackground,
      ),
      KitPart.radio => CustomPaint(
        painter: _RadioPainter(
          _edges,
          disabled ? palette.face : palette.fieldBackground,
        ),
      ),
      KitPart.switchTrack => _bevel(
        Retro95BevelStyle.field,
        fill: selected && !disabled
            ? palette.selection
            : (disabled ? palette.face : palette.fieldBackground),
      ),
      KitPart.switchThumb || KitPart.sliderThumb => _bevel(button),
      KitPart.sliderTrack => _bevel(Retro95BevelStyle.field),
      // A 1990s trackbar has no filled range.
      KitPart.sliderRange => const SizedBox.shrink(),
      KitPart.progressTrack => _bevel(Retro95BevelStyle.sunkenThin),
      KitPart.progressIndicator => CustomPaint(
        painter: _BlocksPainter(palette.selection),
      ),
      KitPart.separator => CustomPaint(
        painter: _EtchedLinePainter(palette.shadow, palette.highlight),
      ),
      // A property-sheet tab strip: the panel's top edge runs along the
      // bottom of the strip, and the active tab breaks through it.
      KitPart.tabList => CustomPaint(
        painter: _TabStripPainter(palette.highlight, palette.light),
      ),
      KitPart.tab => CustomPaint(
        painter: _TabPainter(
          colors: _edges,
          face: palette.face,
          selected: selected,
          // The active tab reaches down over the strip's padding so it
          // joins the panel edge drawn by the strip.
          reach: KitMetricsScope.of(context).tabListPadding,
        ),
      ),
      KitPart.tooltip => _flat(palette.tooltip, border: palette.darkShadow),
      KitPart.menuItem =>
        hovered || pressed
            ? ColoredBox(color: palette.selection)
            : const SizedBox.shrink(),
      // The title bar sits inside the window's 3 px frame.
      KitPart.dialogHeader => Padding(
        padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[palette.activeTitleStart, palette.activeTitleEnd],
            ),
          ),
        ),
      ),
      KitPart.skeleton || KitPart.scrollbarTrack => CustomPaint(
        painter: _DitherPainter(palette.face, palette.highlight),
      ),
      KitPart.link ||
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => const SizedBox.shrink(),
      // Menubar titles pop up when hovered and sink while their menu is open.
      KitPart.menubarItem =>
        selected || pressed
            ? _bevel(Retro95BevelStyle.sunkenThin)
            : hovered
            ? _bevel(Retro95BevelStyle.raisedThin)
            : const SizedBox.shrink(),
      KitPart.sheet => _bevel(Retro95BevelStyle.window),
      KitPart.sheetHandle ||
      KitPart.resizeHandle ||
      KitPart.scrollbarThumb => _bevel(Retro95BevelStyle.raised),
      KitPart.scrollbarButton => _bevel(
        pressed ? Retro95BevelStyle.pressed : Retro95BevelStyle.raised,
      ),
      // Toasts look like the old notification balloons.
      KitPart.toast => _flat(palette.tooltip, border: palette.darkShadow),
      KitPart.accordionTrigger => _bevel(
        selected || pressed
            ? Retro95BevelStyle.sunkenThin
            : Retro95BevelStyle.raisedThin,
      ),
      // Sidebars and tables are white list panes, as in a file manager.
      KitPart.sidebar || KitPart.table => _bevel(
        Retro95BevelStyle.field,
        fill: palette.fieldBackground,
      ),
      KitPart.tableHeader ||
      KitPart.tableColumnHeader => _bevel(Retro95BevelStyle.raised),
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay =>
        selected
            ? ColoredBox(color: palette.selection)
            : const SizedBox.shrink(),
      // Today is circled in red, as the old date applet did.
      KitPart.calendarToday => DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? palette.selection : null,
          border: Border.all(color: const Color(0xFFFF0000)),
        ),
      ),
      KitPart.calendarRange => ColoredBox(
        color: palette.selection.withValues(alpha: 0.25),
      ),
      KitPart.carouselIndicator => _bevel(
        Retro95BevelStyle.sunkenThin,
        fill: selected ? palette.text : palette.fieldBackground,
      ),
      KitPart.kbd => _bevel(Retro95BevelStyle.raisedThin),
    };
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return palette.disabledText;
    }
    final bool highlighted =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    return switch (spec.part) {
      KitPart.badgePrimary || KitPart.badgeDestructive => palette.selectionText,
      KitPart.menuItem =>
        highlighted
            ? palette.selectionText
            : (spec.has(WidgetState.error)
                  ? theme.colors.destructive
                  : palette.text),
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday =>
        spec.has(WidgetState.selected) ? palette.selectionText : palette.text,
      KitPart.link => _linkColor,
      KitPart.toast =>
        spec.has(WidgetState.error) ? theme.colors.destructive : palette.text,
      KitPart.dialogHeader => palette.titleText,
      KitPart.buttonDestructive ||
      KitPart.alertDestructive => theme.colors.destructive,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.badgeSecondary ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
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
      KitPart.tab ||
      KitPart.tooltip ||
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
      KitPart.kbd => palette.text,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Small indicators get the dotted rectangle around them; larger
    // controls get it inside their bevel, as the old desktop did. Text
    // fields show focus with their caret alone.
    final double inset = switch (part) {
      KitPart.input => double.nan,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.switchTrack ||
      KitPart.sliderThumb ||
      KitPart.avatar => -3,
      KitPart.link => -1,
      KitPart.resizeHandle => 1,
      KitPart.navItem || KitPart.listItem || KitPart.tableRow => 2,
      KitPart.calendarDay || KitPart.calendarToday || KitPart.menubarItem => 3,
      _ => 4,
    };
    if (inset.isNaN) {
      return const SizedBox.shrink();
    }
    return CustomPaint(painter: _DottedRectPainter(palette.text, inset));
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio => const CircleBorder(),
    _ => const RoundedRectangleBorder(),
  };

  @override
  Color barrier(KitThemeData theme) => const Color(0x00000000);

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is Retro95Skin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter(this.edges, this.fill);

  final Retro95BevelColors edges;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    void arc(Rect rect, double start, Color color) => canvas.drawArc(
      rect,
      start,
      math.pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawOval(r.deflate(2), Paint()..color = fill);
    // Outer ring: grey shadow top-left, white highlight bottom-right.
    arc(r.deflate(0.5), math.pi * 0.75, edges.shadow);
    arc(r.deflate(0.5), -math.pi * 0.25, edges.highlight);
    // Inner ring: black top-left, light grey bottom-right.
    arc(r.deflate(1.5), math.pi * 0.75, edges.darkShadow);
    arc(r.deflate(1.5), -math.pi * 0.25, edges.light);
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.edges != edges || old.fill != fill;
}

class _BlocksPainter extends CustomPainter {
  const _BlocksPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const double block = 8;
    const double gap = 2;
    final Paint paint = Paint()..color = color;
    const double top = 2;
    final double height = size.height - 4;
    canvas.clipRect(Offset.zero & size);
    for (double x = 2; x < size.width - 1; x += block + gap) {
      canvas.drawRect(Rect.fromLTWH(x, top, block, height), paint);
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter old) => old.color != color;
}

/// The bottom edge of a tab strip: the top edge of the panel below it.
class _TabStripPainter extends CustomPainter {
  const _TabStripPainter(this.highlight, this.light);

  final Color highlight;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(
        Rect.fromLTWH(0, size.height - 2, size.width, 1),
        Paint()..color = highlight,
      )
      ..drawRect(
        Rect.fromLTWH(0, size.height - 1, size.width, 1),
        Paint()..color = light,
      );
  }

  @override
  bool shouldRepaint(_TabStripPainter old) =>
      old.highlight != highlight || old.light != light;
}

/// One tab of a property sheet: raised top and sides with clipped corners.
///
/// Every tab reaches down by [reach], over the tab strip's padding, to the
/// panel edge the strip draws along its bottom. Inactive tabs sit two pixels
/// lower and redraw that panel edge under themselves; the active tab is full
/// height and covers it, so it reads as joined to the panel below.
class _TabPainter extends CustomPainter {
  const _TabPainter({
    required this.colors,
    required this.face,
    required this.selected,
    required this.reach,
  });

  final Retro95BevelColors colors;
  final Color face;
  final bool selected;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final double top = selected ? 0 : 2;
    final double bottom = size.height + reach;
    final double w = size.width;
    void px(double x, double y, double pw, double ph, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x, y, pw, ph), Paint()..color = c);
    // Face.
    px(1, top + 1, w - 2, bottom - top - 1, face);
    // Top edge and clipped corners.
    px(2, top, w - 4, 1, colors.highlight);
    px(1, top + 1, 1, 1, colors.highlight);
    px(w - 2, top + 1, 1, 1, colors.darkShadow);
    // Left edge: highlight outside, light inside.
    px(0, top + 2, 1, bottom - top - 2, colors.highlight);
    px(1, top + 2, 1, bottom - top - 2, colors.light);
    // Right edge: dark shadow outside, shadow inside.
    px(w - 1, top + 2, 1, bottom - top - 2, colors.darkShadow);
    px(w - 2, top + 2, 1, bottom - top - 2, colors.shadow);
    if (!selected) {
      // The panel's top edge continues under an inactive tab.
      px(0, bottom - 2, w, 1, colors.highlight);
      px(0, bottom - 1, w, 1, colors.light);
    }
  }

  @override
  bool shouldRepaint(_TabPainter old) =>
      old.colors != colors ||
      old.face != face ||
      old.selected != selected ||
      old.reach != reach;
}

class _EtchedLinePainter extends CustomPainter {
  const _EtchedLinePainter(this.shadow, this.highlight);

  final Color shadow;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final bool horizontal = size.width >= size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = shadow);
    // The highlight sits one pixel below (or right of) the line; it paints
    // outside the box and takes no layout space.
    canvas.drawRect(
      (horizontal ? const Offset(0, 1) : const Offset(1, 0)) & size,
      Paint()..color = highlight,
    );
  }

  @override
  bool shouldRepaint(_EtchedLinePainter old) =>
      old.shadow != shadow || old.highlight != highlight;
}

class _DitherPainter extends CustomPainter {
  const _DitherPainter(this.a, this.b);

  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final Paint p = Paint()
      ..color = b
      ..isAntiAlias = false;
    for (double y = 0; y < size.height; y += 2) {
      for (double x = (y / 2).floor().isEven ? 0 : 2; x < size.width; x += 4) {
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DitherPainter old) => old.a != a || old.b != b;
}

class _DottedRectPainter extends CustomPainter {
  const _DottedRectPainter(this.color, this.inset);

  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(inset);
    if (r.isEmpty) {
      return;
    }
    final Paint p = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (double x = r.left; x < r.right; x += 2) {
      canvas
        ..drawRect(Rect.fromLTWH(x, r.top, 1, 1), p)
        ..drawRect(Rect.fromLTWH(x, r.bottom - 1, 1, 1), p);
    }
    for (double y = r.top; y < r.bottom; y += 2) {
      canvas
        ..drawRect(Rect.fromLTWH(r.left, y, 1, 1), p)
        ..drawRect(Rect.fromLTWH(r.right - 1, y, 1, 1), p);
    }
  }

  @override
  bool shouldRepaint(_DottedRectPainter old) =>
      old.color != color || old.inset != inset;
}
