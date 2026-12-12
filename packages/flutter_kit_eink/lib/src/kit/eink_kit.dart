import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../theme/eink_theme_data.dart';
import '../theme/eink_typography.dart';

/// The e-ink look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: EinkKit.day(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: ink on paper, hairline rules, square corners, the bundled
/// Literata serif and no animation. Pressed and selected controls invert
/// instead of changing color.
abstract final class EinkKit {
  /// The day palette: near-black ink on warm off-white paper.
  static KitThemeData day() => fromPalette(EinkThemeData.day());

  /// The night palette: light ink on dark paper.
  static KitThemeData night() => fromPalette(EinkThemeData.night());

  /// The font family of the bundled Literata face, as the shared widgets
  /// need it spelled when it comes from this package.
  static const String fontFamily =
      'packages/$kEinkFontPackage/$kEinkFontFamily';

  /// Builds a kit theme from any e-ink palette.
  ///
  /// Only the palette and stroke widths of [p] are used. Sizes, spacing and
  /// the type scale come from the shared `KitMetrics`, so every kit lines up.
  static KitThemeData fromPalette(EinkThemeData p) {
    final bool dark = p.paper.computeLuminance() < p.ink.computeLuminance();
    return KitThemeData(
      name: dark ? 'E-ink night' : 'E-ink',
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: EinkSkin(p),
      motion: KitMotion.none,
      typography: const KitTypography(
        fontFamily: fontFamily,
        fontFamilyFallback: kEinkFontFallback,
        medium: FontWeight.w600,
        strong: FontWeight.w700,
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
        secondary: p.wash,
        secondaryForeground: p.ink,
        muted: p.wash,
        mutedForeground: p.faintInk,
        accent: p.wash,
        accentForeground: p.ink,
        // Paper has no red: errors are set in inverted ink.
        destructive: p.ink,
        destructiveForeground: p.paper,
        border: p.ink,
        input: p.ink,
        ring: p.ink,
        selection: p.wash,
      ),
    );
  }
}

/// The painter behind [EinkKit]: flat ink and paper, hairline outlines,
/// heavy rules for emphasis, hard offset shadows for floating panels, and a
/// solid ink focus frame.
class EinkSkin extends KitSkin {
  /// Creates the skin for an e-ink palette.
  const EinkSkin(this.palette);

  /// The e-ink colors and stroke widths the parts are drawn with.
  final EinkThemeData palette;

  Color get _ink => palette.ink;
  Color get _paper => palette.paper;
  Color get _wash => palette.wash;
  Color get _faint => palette.faintInk;
  double get _hair => palette.hairlineWidth;
  double get _rule => palette.ruleWidth;

  Widget _box({
    Color? fill,
    Color? border,
    double? width,
    Offset? shadow,
    BoxShape shape = BoxShape.rectangle,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      shape: shape,
      border: border == null
          ? null
          : Border.all(color: border, width: width ?? _hair),
      boxShadow: shadow == null
          ? null
          : <BoxShadow>[BoxShadow(color: _ink, offset: shadow)],
    ),
  );

  Widget _lines({
    Color? fill,
    BorderSide top = BorderSide.none,
    BorderSide bottom = BorderSide.none,
    BorderSide start = BorderSide.none,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: BorderDirectional(top: top, bottom: bottom, start: start),
    ),
  );

  BorderSide _side(Color color, double width) =>
      BorderSide(color: color, width: width);

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool pressed = spec.has(WidgetState.pressed);
    final bool hovered = spec.has(WidgetState.hovered);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final bool focused = spec.has(WidgetState.focused);
    final Color line = disabled ? _faint : _ink;
    final Color? hover = hovered && !disabled ? _wash : null;
    // Pressed and selected controls invert: ink ground, paper text.
    final bool inverted = _inverted(spec);
    final KitPart p = spec.part;
    return switch (p) {
      KitPart.page => ColoredBox(color: _paper),
      KitPart.card => _box(fill: _paper, border: _ink),
      KitPart.buttonPrimary => _box(
        fill: disabled ? _wash : (inverted ? _ink : _paper),
        border: line,
      ),
      KitPart.buttonSecondary => _box(
        fill: disabled ? _wash : (inverted ? _ink : (hover ?? _wash)),
        border: line,
      ),
      KitPart.buttonOutline => _box(
        fill: inverted ? _ink : (hover ?? _paper),
        border: line,
      ),
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton => _box(fill: inverted ? _ink : hover),
      // A double-weight rule marks the dangerous action.
      // A heavy rule plus an inner hairline: a double frame that stays
      // distinct from the outline button without colour.
      KitPart.buttonDestructive => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _box(
            fill: inverted ? _ink : (hover ?? _paper),
            border: line,
            width: _rule,
          ),
          Padding(
            padding: EdgeInsets.all(_rule + 2),
            child: _box(border: inverted ? _paper : line),
          ),
        ],
      ),
      KitPart.toggle || KitPart.toolbarButton => _box(
        fill: inverted ? _ink : hover,
        border: selected ? line : null,
      ),
      KitPart.badgePrimary => _box(fill: disabled ? _faint : _ink),
      KitPart.badgeSecondary => _box(fill: _wash),
      KitPart.badgeOutline => _box(border: line),
      KitPart.badgeDestructive => _box(
        fill: _paper,
        border: line,
        width: _rule,
      ),
      KitPart.alert || KitPart.statusField => _box(fill: _paper, border: _ink),
      // Errors are an inverted block, as the kit's notices are.
      KitPart.alertDestructive => _box(fill: _ink, border: _ink, width: _rule),
      // Text fields are a ruled line to write on, not a box.
      // An invalid field also gets a heavy margin rule at its start, so it
      // differs from a focused one without colour.
      KitPart.input => _lines(
        fill: focused && !disabled ? _wash.withValues(alpha: 0.4) : null,
        bottom: _side(line, focused || error ? _rule : _hair),
        start: error ? _side(line, _rule) : BorderSide.none,
      ),
      KitPart.checkbox => _box(
        fill: selected && !disabled ? _ink : (hover ?? _paper),
        border: line,
        width: error ? _rule : _hair,
      ),
      KitPart.radio => _box(
        fill: hover ?? _paper,
        border: line,
        width: error ? _rule : _hair,
        shape: BoxShape.circle,
      ),
      KitPart.switchTrack => _box(
        fill: selected && !disabled ? _ink : (hover ?? _paper),
        border: line,
      ),
      KitPart.switchThumb => _box(
        fill: selected && !disabled ? _paper : line,
        border: line,
      ),
      KitPart.sliderTrack => CustomPaint(
        painter: KitCenterLinePainter(line, thickness: _hair),
      ),
      KitPart.sliderRange => CustomPaint(
        painter: KitCenterLinePainter(line, thickness: _rule * 1.5),
      ),
      // A solid ink block with a paper halo, so it cuts through the rule.
      KitPart.sliderThumb => Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            left: -2,
            top: -2,
            right: -2,
            bottom: -2,
            child: ColoredBox(color: _paper),
          ),
          ColoredBox(color: line),
        ],
      ),
      KitPart.progressTrack => _box(fill: _paper, border: line),
      KitPart.progressIndicator => ColoredBox(color: line),
      KitPart.separator => ColoredBox(color: _ink),
      KitPart.tabList => _lines(bottom: _side(_ink, _hair)),
      // The active tab sits on a heavy rule.
      KitPart.tab => _lines(
        fill: pressed ? _ink : hover,
        bottom: selected ? _side(line, _rule * 2) : BorderSide.none,
      ),
      KitPart.tooltip => ColoredBox(color: _ink),
      KitPart.popover => _box(
        fill: _paper,
        border: _ink,
        shadow: const Offset(3, 3),
      ),
      KitPart.menuItem => ColoredBox(
        color: inverted ? _ink : const Color(0x00000000),
      ),
      KitPart.dialog => _box(
        fill: _paper,
        border: _ink,
        width: _rule,
        shadow: const Offset(6, 6),
      ),
      KitPart.dialogHeader => _lines(bottom: _side(_ink, _hair)),
      KitPart.avatar => _box(fill: _wash, border: _ink, shape: BoxShape.circle),
      KitPart.skeleton => CustomPaint(painter: _HatchPainter(_wash, _faint)),
      KitPart.link => const SizedBox.shrink(),
      // The menubar is a masthead: paper over a heavy rule.
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _lines(fill: _paper, bottom: _side(_ink, _rule)),
      KitPart.menubarItem => _box(fill: inverted ? _ink : hover),
      KitPart.sheet => _box(fill: _paper, border: _ink, width: _rule),
      KitPart.sheetHandle => ColoredBox(color: _ink),
      KitPart.toast => _box(
        fill: error ? _ink : _paper,
        border: _ink,
        width: error ? _rule : _hair,
        shadow: const Offset(3, 3),
      ),
      KitPart.accordionTrigger => _lines(
        fill: pressed ? _ink : hover,
        bottom: _side(_ink, _hair),
      ),
      KitPart.sidebar => _box(fill: _paper, border: _ink),
      // Selected entries hang from a heavy rule on the leading edge.
      KitPart.navItem || KitPart.listItem => _lines(
        fill: pressed ? _ink : (hover ?? (selected ? _wash : null)),
        start: selected ? _side(line, _rule * 2) : BorderSide.none,
      ),
      KitPart.table => _box(border: _ink),
      KitPart.tableHeader ||
      KitPart.tableColumnHeader => _lines(bottom: _side(_ink, _rule)),
      KitPart.tableRow => _lines(
        fill: selected ? _ink : hover,
        bottom: _side(_ink, _hair),
      ),
      KitPart.calendarDay => _box(fill: inverted ? _ink : hover),
      KitPart.calendarToday => _box(
        fill: inverted ? _ink : hover,
        border: line,
        width: _rule,
      ),
      KitPart.calendarRange => ColoredBox(color: _wash),
      // Square page markers, filled for the current page.
      KitPart.carouselIndicator => _box(
        fill: selected ? line : _paper,
        border: line,
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          _ink,
          thickness: hovered || pressed || focused ? _rule : _hair,
        ),
      ),
      KitPart.scrollbarTrack => _box(fill: _paper, border: _ink),
      KitPart.scrollbarThumb => Padding(
        padding: const EdgeInsets.all(2),
        child: ColoredBox(color: pressed || hovered ? _ink : _faint),
      ),
      // A keycap: hairline frame with a heavier base.
      KitPart.kbd => DecoratedBox(
        decoration: BoxDecoration(
          color: _paper,
          border: Border(
            top: _side(_ink, _hair),
            left: _side(_ink, _hair),
            right: _side(_ink, _hair),
            bottom: _side(_ink, _rule),
          ),
        ),
      ),
    };
  }

  /// Whether [spec] is drawn inverted (ink ground, paper text).
  bool _inverted(KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return false;
    }
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool hovered = spec.has(WidgetState.hovered);
    return switch (spec.part) {
      // Filled by default; pressing flips it back to paper.
      KitPart.buttonPrimary => !pressed,
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton ||
      KitPart.buttonDestructive ||
      KitPart.tab ||
      KitPart.accordionTrigger ||
      KitPart.navItem ||
      KitPart.listItem => pressed,
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.calendarDay ||
      KitPart.calendarToday => selected != pressed,
      KitPart.menubarItem => selected || pressed,
      // The highlighted row (pointer or keyboard) is set in reverse.
      KitPart.menuItem => hovered || pressed,
      KitPart.tableRow => selected,
      KitPart.checkbox || KitPart.switchTrack => selected,
      KitPart.badgePrimary ||
      KitPart.tooltip ||
      KitPart.alertDestructive ||
      KitPart.sheetHandle => true,
      KitPart.toast => spec.has(WidgetState.error),
      KitPart.page ||
      KitPart.card ||
      KitPart.badgeSecondary ||
      KitPart.badgeOutline ||
      KitPart.badgeDestructive ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.input ||
      KitPart.radio ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderRange ||
      KitPart.sliderThumb ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.separator ||
      KitPart.tabList ||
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
      KitPart.sidebar ||
      KitPart.table ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.kbd => false,
    };
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      // Disabled parts never invert, so faint ink always sits on paper.
      return _faint;
    }
    if (_inverted(spec)) {
      return _paper;
    }
    return switch (spec.part) {
      KitPart.avatar ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd => _faint,
      KitPart.page ||
      KitPart.card ||
      KitPart.buttonPrimary ||
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton ||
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
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb => _ink,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // A solid ink frame. Standalone controls get it outside their bounds;
    // rows and cells packed edge to edge get it inside. Text fields show
    // focus with their heavy rule alone.
    final double gap = switch (part) {
      KitPart.input => double.nan,
      KitPart.menuItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.tab ||
      KitPart.accordionTrigger ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.menubarItem => -palette.focusWidth,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.switchTrack ||
      KitPart.sliderThumb ||
      KitPart.carouselIndicator ||
      KitPart.link => 2,
      _ => 3,
    };
    if (gap.isNaN) {
      return const SizedBox.shrink();
    }
    return CustomPaint(
      painter: _FramePainter(
        color: palette.ink,
        width: palette.focusWidth,
        gap: gap,
        circle: part == KitPart.radio || part == KitPart.avatar,
      ),
    );
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio || KitPart.avatar => const CircleBorder(),
    _ => const RoundedRectangleBorder(),
  };

  /// A translucent sheet of paper: the page behind fades rather than
  /// darkens.
  @override
  Color barrier(KitThemeData theme) => palette.paper.withValues(alpha: 0.72);

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is EinkSkin && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}

class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.color,
    required this.width,
    required this.gap,
    required this.circle,
  });

  final Color color;
  final double width;
  final double gap;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).inflate(gap + width / 2);
    if (rect.isEmpty) {
      return;
    }
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    if (circle) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.color != color ||
      old.width != width ||
      old.gap != gap ||
      old.circle != circle;
}

/// Diagonal hatching over a wash, the kit's placeholder texture.
class _HatchPainter extends CustomPainter {
  const _HatchPainter(this.ground, this.line);

  final Color ground;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    canvas
      ..drawRect(box, Paint()..color = ground)
      ..save()
      ..clipRect(box);
    final Paint hatch = Paint()
      ..color = line.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width + size.height; x += 6) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        hatch,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HatchPainter old) =>
      old.ground != ground || old.line != line;
}
