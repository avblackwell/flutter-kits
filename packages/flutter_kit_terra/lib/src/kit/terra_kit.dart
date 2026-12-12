import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

/// The colors of a Terra theme.
///
/// Terra is a calm desktop look in the spirit of Apache Pivot's theme of the
/// same name, which the Chicago widget set for Flutter carried over: warm
/// off-white panels, white content areas, 1 px grey hairlines, soft
/// top-lit gradients on buttons and headers, deep blue selection and a
/// dotted focus rectangle.
@immutable
class TerraPalette with Diagnosticable {
  /// Creates a palette.
  const TerraPalette({
    required this.page,
    required this.panel,
    required this.content,
    required this.face,
    required this.faceLight,
    required this.faceDark,
    required this.headerTop,
    required this.headerBottom,
    required this.tabTop,
    required this.tabBottom,
    required this.border,
    required this.divider,
    required this.text,
    required this.mutedText,
    required this.disabledText,
    required this.disabledFill,
    required this.hover,
    required this.selection,
    required this.selectionText,
    required this.accent,
    required this.accentBorder,
    required this.mark,
    required this.danger,
    required this.dangerText,
    required this.range,
    required this.sheet,
    required this.shadow,
  });

  /// The light palette, close to the original.
  static const TerraPalette light = TerraPalette(
    page: Color(0xFFEBE9E0),
    panel: Color(0xFFF7F5EE),
    content: Color(0xFFFFFFFF),
    face: Color(0xFFDDDCD5),
    faceLight: Color(0xFFF6F5F0),
    faceDark: Color(0xFFC4C3BC),
    headerTop: Color(0xFFF6F4ED),
    headerBottom: Color(0xFFDFDED7),
    tabTop: Color(0xFFDAD8D0),
    tabBottom: Color(0xFFC4C3BC),
    border: Color(0xFF999999),
    divider: Color(0xFFC4C3BC),
    text: Color(0xFF000000),
    mutedText: Color(0xFF5F5E58),
    disabledText: Color(0xFF8A8A8A),
    disabledFill: Color(0xFFE6E6E6),
    hover: Color(0xFFDDDCD5),
    selection: Color(0xFF14538B),
    selectionText: Color(0xFFFFFFFF),
    accent: Color(0xFF3C77B2),
    accentBorder: Color(0xFF2B5580),
    mark: Color(0xFF2B5580),
    danger: Color(0xFFB0281C),
    dangerText: Color(0xFFFFFFFF),
    range: Color(0xFFC9D8E8),
    sheet: Color(0xEBF6F4ED),
    shadow: Color(0x40000000),
  );

  /// A dark palette with the same structure: charcoal panels, near-black
  /// content areas and a lighter blue selection.
  static const TerraPalette dark = TerraPalette(
    page: Color(0xFF242320),
    panel: Color(0xFF2D2C29),
    content: Color(0xFF1C1B19),
    face: Color(0xFF45443F),
    faceLight: Color(0xFF55544E),
    faceDark: Color(0xFF34332F),
    headerTop: Color(0xFF3D3C38),
    headerBottom: Color(0xFF32312D),
    tabTop: Color(0xFF34332F),
    tabBottom: Color(0xFF2A2926),
    border: Color(0xFF6E6D67),
    divider: Color(0xFF4A4944),
    text: Color(0xFFEDEBE5),
    mutedText: Color(0xFFADABA3),
    disabledText: Color(0xFF7E7C75),
    disabledFill: Color(0xFF2A2926),
    hover: Color(0xFF3A3935),
    selection: Color(0xFF2F6AA6),
    selectionText: Color(0xFFFFFFFF),
    accent: Color(0xFF3C77B2),
    accentBorder: Color(0xFF6E9ACB),
    mark: Color(0xFF9DC0E6),
    danger: Color(0xFFC8473A),
    dangerText: Color(0xFFFFFFFF),
    range: Color(0xFF26405C),
    sheet: Color(0xEB2D2C29),
    shadow: Color(0x80000000),
  );

  /// Behind everything.
  final Color page;

  /// Cards, dialogs and other panels.
  final Color panel;

  /// Text fields, lists, tables and menus.
  final Color content;

  /// The middle of a button's gradient.
  final Color face;

  /// The lit top of a button's gradient.
  final Color faceLight;

  /// A pressed button, an unselected tab and the empty part of a track.
  final Color faceDark;

  /// The top of a header's gradient.
  final Color headerTop;

  /// The bottom of a header's gradient.
  final Color headerBottom;

  /// The top of an unselected tab.
  final Color tabTop;

  /// The bottom of an unselected tab.
  final Color tabBottom;

  /// The hairline around controls and panels.
  final Color border;

  /// Separators and other quiet lines.
  final Color divider;

  /// Text.
  final Color text;

  /// Secondary text.
  final Color mutedText;

  /// Text of disabled controls.
  final Color disabledText;

  /// The face of disabled fields and boxes.
  final Color disabledFill;

  /// A hovered row.
  final Color hover;

  /// Selected rows, highlighted menu items and the like.
  final Color selection;

  /// Text on [selection].
  final Color selectionText;

  /// The default (primary) button.
  final Color accent;

  /// The border of the default button.
  final Color accentBorder;

  /// Check marks and radio dots.
  final Color mark;

  /// Destructive actions and errors.
  final Color danger;

  /// Text on [danger].
  final Color dangerText;

  /// The band behind a range of dates.
  final Color range;

  /// The translucent face of a sheet.
  final Color sheet;

  /// The soft drop shadow of floating panels.
  final Color shadow;

  @override
  bool operator ==(Object other) =>
      other is TerraPalette &&
      other.page == page &&
      other.panel == panel &&
      other.content == content &&
      other.face == face &&
      other.selection == selection &&
      other.text == text &&
      other.border == border;

  @override
  int get hashCode =>
      Object.hash(page, panel, content, face, selection, text, border);
}

/// The Terra look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: TerraKit.light(), density: KitDensity.compact, home: ...);
/// ```
///
/// Terra suits dense desktop tools; pair it with [KitDensity.compact].
/// Density is global and never part of a kit, so that is the app's choice.
abstract final class TerraKit {
  /// Warm off-white panels and deep blue selection.
  static KitThemeData light({String? fontFamily}) =>
      fromPalette(TerraPalette.light, fontFamily: fontFamily);

  /// The same structure in charcoal.
  static KitThemeData dark({String? fontFamily}) => fromPalette(
    TerraPalette.dark,
    name: 'Terra dark',
    fontFamily: fontFamily,
  );

  /// Builds a kit theme from any Terra palette.
  static KitThemeData fromPalette(
    TerraPalette p, {
    String name = 'Terra',
    String? fontFamily,
  }) {
    final bool dark = p.panel.computeLuminance() < 0.2;
    return KitThemeData(
      name: name,
      brightness: dark ? Brightness.dark : Brightness.light,
      skin: TerraSkin(p),
      motion: const KitMotion(
        fast: Duration(milliseconds: 80),
        normal: Duration(milliseconds: 140),
        slow: Duration(milliseconds: 220),
      ),
      typography: KitTypography(
        fontFamily: fontFamily,
        // Verdana-style humanist sans faces, as Pivot used, where installed.
        fontFamilyFallback: const <String>[
          'Verdana',
          'DejaVu Sans',
          'Bitstream Vera Sans',
          'Tahoma',
        ],
        medium: FontWeight.w700,
        strong: FontWeight.w700,
      ),
      colors: KitColors(
        background: p.page,
        foreground: p.text,
        card: p.panel,
        cardForeground: p.text,
        popover: p.content,
        popoverForeground: p.text,
        primary: p.selection,
        primaryForeground: p.selectionText,
        secondary: p.face,
        secondaryForeground: p.text,
        muted: p.faceDark,
        mutedForeground: p.mutedText,
        accent: p.selection,
        accentForeground: p.selectionText,
        destructive: p.danger,
        destructiveForeground: p.dangerText,
        border: p.border,
        input: p.border,
        ring: p.selection,
        selection: p.accent.withValues(alpha: 0.4),
      ),
    );
  }
}

/// The painter behind [TerraKit].
class TerraSkin extends KitSkin {
  /// Creates the skin for [palette].
  const TerraSkin(this.palette);

  /// The colors.
  final TerraPalette palette;

  TerraPalette get _p => palette;

  static Color _shift(Color c, double amount) {
    final HSVColor hsv = HSVColor.fromColor(c);
    return hsv
        .withValue(math.min(math.max(hsv.value + amount, 0), 1))
        .toColor();
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio ||
    KitPart.avatar ||
    KitPart.switchThumb ||
    KitPart.carouselIndicator => const CircleBorder(),
    KitPart.switchTrack ||
    KitPart.badgePrimary ||
    KitPart.badgeSecondary ||
    KitPart.badgeOutline ||
    KitPart.badgeDestructive => const StadiumBorder(),
    KitPart.buttonPrimary ||
    KitPart.buttonSecondary ||
    KitPart.buttonOutline ||
    KitPart.buttonGhost ||
    KitPart.spinnerButton ||
    KitPart.buttonDestructive ||
    KitPart.toggle ||
    KitPart.toolbarButton ||
    KitPart.sliderThumb ||
    KitPart.kbd ||
    KitPart.tooltip => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
    ),
    _ => const RoundedRectangleBorder(),
  };

  /// A box with an optional vertical gradient, lit from the top.
  Widget _box(
    KitThemeData theme,
    KitPart part, {
    Color? fill,
    Color? top,
    Color? border,
    List<BoxShadow>? shadows,
  }) {
    final ShapeBorder base = shape(theme, part);
    final ShapeBorder outlined = switch (base) {
      final OutlinedBorder o when border != null => o.copyWith(
        side: BorderSide(color: border),
      ),
      _ => base,
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: top == null ? fill : null,
        gradient: top == null || fill == null
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: const Alignment(0, 0.4),
                colors: <Color>[top, fill],
              ),
        shape: outlined,
        shadows: shadows,
      ),
    );
  }

  Widget _lines({
    Color? fill,
    Color? top,
    Color? bottom,
    Color? right,
    Color? left,
    Color? topLine,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: top == null ? fill : null,
      gradient: top == null || fill == null
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[top, fill],
            ),
      border: Border(
        top: topLine == null ? BorderSide.none : BorderSide(color: topLine),
        bottom: bottom == null ? BorderSide.none : BorderSide(color: bottom),
        right: right == null ? BorderSide.none : BorderSide(color: right),
        left: left == null ? BorderSide.none : BorderSide(color: left),
      ),
    ),
  );

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool disabled = spec.has(WidgetState.disabled);
    final bool error = spec.has(WidgetState.error);
    final bool focused = spec.has(WidgetState.focused);
    final List<BoxShadow> drop = <BoxShadow>[
      BoxShadow(color: _p.shadow, blurRadius: 3, offset: const Offset(2, 2)),
    ];
    final KitPart part = spec.part;

    // A raised button face: lit from the top, darker when pressed.
    Widget face(Color base, Color border) {
      if (disabled) {
        return _box(theme, part, fill: _p.disabledFill, border: _p.divider);
      }
      if (pressed) {
        return _box(
          theme,
          part,
          fill: base,
          top: _shift(base, -0.1),
          border: border,
        );
      }
      return _box(
        theme,
        part,
        fill: hovered ? _shift(base, 0.04) : base,
        top: _shift(base, hovered ? 0.14 : 0.1),
        border: border,
      );
    }

    final Widget painted = switch (part) {
      KitPart.page => ColoredBox(color: _p.page),
      KitPart.card => _box(theme, part, fill: _p.panel, border: _p.border),
      KitPart.buttonPrimary => face(_p.accent, _p.accentBorder),
      KitPart.buttonSecondary ||
      KitPart.buttonOutline => face(_p.face, _p.border),
      KitPart.buttonGhost =>
        hovered || pressed ? face(_p.face, _p.border) : const SizedBox.shrink(),
      // Spinner arrows: small gradient buttons set into the field's edge.
      KitPart.spinnerButton => _lines(
        fill: disabled
            ? _p.disabledFill
            : (pressed
                  ? _p.faceDark
                  : (hovered ? _shift(_p.face, 0.04) : _p.face)),
        top: disabled
            ? null
            : _shift(pressed ? _p.faceDark : _p.face, pressed ? -0.06 : 0.1),
        left: _p.border,
        bottom: _p.divider,
      ),
      KitPart.buttonDestructive => face(_p.danger, _shift(_p.danger, -0.2)),
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _box(
                theme,
                part,
                fill: _p.faceDark,
                top: _shift(_p.faceDark, -0.08),
                border: _p.border,
              )
            : (hovered ? face(_p.face, _p.border) : const SizedBox.shrink()),
      KitPart.badgePrimary => _box(theme, part, fill: _p.selection),
      KitPart.badgeSecondary => _box(
        theme,
        part,
        fill: _p.face,
        border: _p.border,
      ),
      KitPart.badgeOutline => _box(theme, part, border: _p.border),
      KitPart.badgeDestructive => _box(theme, part, fill: _p.danger),
      // Status panes are divided by hairlines, as in Pivot.
      KitPart.statusField => _lines(right: _p.divider),
      KitPart.alert => _box(theme, part, fill: _p.content, border: _p.border),
      KitPart.alertDestructive => _box(
        theme,
        part,
        fill: _p.content,
        border: _p.danger,
      ),
      KitPart.input => _box(
        theme,
        part,
        fill: disabled ? _p.disabledFill : _p.content,
        border: error ? _p.danger : (focused ? _p.selection : _p.border),
      ),
      KitPart.checkbox || KitPart.radio => _box(
        theme,
        part,
        fill: disabled ? _p.disabledFill : _p.content,
        top: disabled ? null : _shift(_p.content, -0.1),
        border: error ? _p.danger : _p.border,
      ),
      KitPart.switchTrack => _box(
        theme,
        part,
        fill: selected ? _p.selection : _p.faceDark,
        border: selected ? _p.accentBorder : _p.border,
      ),
      KitPart.switchThumb => face(_p.face, _p.border),
      KitPart.sliderTrack => _box(
        theme,
        part,
        fill: _p.faceDark,
        border: _p.border,
      ),
      KitPart.sliderRange => _box(theme, part, fill: _p.accent),
      KitPart.sliderThumb => face(_p.face, _p.border),
      KitPart.progressTrack => _box(
        theme,
        part,
        fill: _p.content,
        border: _p.border,
      ),
      KitPart.progressIndicator => _box(
        theme,
        part,
        fill: _p.accent,
        top: _shift(_p.accent, 0.15),
      ),
      KitPart.separator => ColoredBox(color: _p.divider),
      KitPart.tabList => _lines(bottom: _p.border),
      KitPart.tab =>
        selected
            ? _lines(
                fill: _p.panel,
                top: _p.headerBottom,
                topLine: _p.border,
                left: _p.border,
                right: _p.border,
              )
            : _lines(
                fill: hovered ? _p.face : _p.tabBottom,
                top: _p.tabTop,
                topLine: _p.border,
                left: _p.border,
                right: _p.border,
                bottom: _p.border,
              ),
      KitPart.tooltip => _box(
        theme,
        part,
        fill: _p.content,
        border: _p.border,
        shadows: drop,
      ),
      KitPart.popover => _box(
        theme,
        part,
        fill: _p.content,
        border: _p.border,
        shadows: drop,
      ),
      KitPart.menuItem =>
        hovered || pressed
            ? ColoredBox(color: error ? _p.danger : _p.selection)
            : const SizedBox.shrink(),
      KitPart.dialog => _box(
        theme,
        part,
        fill: _p.panel,
        border: _p.border,
        shadows: drop,
      ),
      KitPart.dialogHeader => _lines(
        fill: _p.headerBottom,
        top: _p.headerTop,
        bottom: _p.border,
      ),
      KitPart.avatar => _box(theme, part, fill: _p.face, border: _p.border),
      KitPart.skeleton => Opacity(
        opacity: 1 - 0.5 * spec.animation,
        child: ColoredBox(color: _p.face),
      ),
      KitPart.link => const SizedBox.shrink(),
      KitPart.menubar || KitPart.toolbar => _lines(
        fill: _p.headerBottom,
        top: _p.headerTop,
        bottom: _p.border,
      ),
      KitPart.statusBar => _lines(
        fill: _p.headerBottom,
        top: _p.headerTop,
        topLine: _p.border,
      ),
      KitPart.menubarItem =>
        hovered || pressed || selected
            ? ColoredBox(color: _p.selection)
            : const SizedBox.shrink(),
      KitPart.sheet => _box(
        theme,
        part,
        fill: _p.sheet,
        border: _p.border,
        shadows: drop,
      ),
      KitPart.sheetHandle => ColoredBox(color: _p.border),
      KitPart.toast => _box(
        theme,
        part,
        fill: error ? _p.danger : _p.panel,
        border: error ? _shift(_p.danger, -0.2) : _p.border,
        shadows: drop,
      ),
      KitPart.accordionTrigger => _lines(
        fill: hovered ? _p.headerBottom : null,
        top: hovered ? _p.headerTop : null,
        bottom: _p.divider,
      ),
      KitPart.sidebar => _lines(fill: _p.panel, right: _p.border),
      KitPart.navItem || KitPart.listItem || KitPart.tableRow =>
        selected
            ? ColoredBox(color: _p.selection)
            : (hovered ? ColoredBox(color: _p.hover) : const SizedBox.shrink()),
      KitPart.table => _box(theme, part, fill: _p.content, border: _p.border),
      KitPart.tableHeader => _lines(
        fill: _p.headerBottom,
        top: _p.headerTop,
        bottom: _p.border,
      ),
      KitPart.tableColumnHeader => _lines(
        fill: pressed ? _p.faceDark : _p.headerBottom,
        top: pressed
            ? _shift(_p.faceDark, 0.06)
            : (hovered ? _shift(_p.headerTop, 0.04) : _p.headerTop),
        bottom: _p.border,
        right: _p.border,
      ),
      KitPart.calendarDay =>
        selected
            ? ColoredBox(color: _p.selection)
            : (hovered ? ColoredBox(color: _p.hover) : const SizedBox.shrink()),
      KitPart.calendarToday => _box(
        theme,
        part,
        fill: selected ? _p.selection : null,
        border: _p.selection,
      ),
      KitPart.calendarRange => ColoredBox(color: _p.range),
      KitPart.carouselIndicator => _box(
        theme,
        part,
        fill: selected ? _p.selection : _p.divider,
      ),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(
          hovered || pressed || focused ? _p.selection : _p.border,
        ),
      ),
      KitPart.scrollbarTrack => _lines(fill: _p.page, left: _p.divider),
      KitPart.scrollbarThumb || KitPart.scrollbarButton => _box(
        theme,
        part,
        fill: pressed ? _p.faceDark : (hovered ? _p.faceLight : _p.face),
        border: _p.border,
      ),
      KitPart.kbd => face(_p.face, _p.border),
    };
    return disabled && part != KitPart.input && part != KitPart.checkbox
        ? Opacity(opacity: 0.6, child: painted)
        : painted;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    if (spec.has(WidgetState.disabled)) {
      return _p.disabledText;
    }
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.badgePrimary ||
      KitPart.buttonDestructive ||
      KitPart.badgeDestructive => _p.selectionText,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.sliderRange ||
      KitPart.sliderThumb => _p.mark,
      KitPart.alertDestructive => _p.danger,
      KitPart.link => _p.mark,
      KitPart.menuItem =>
        hovered || pressed
            ? _p.selectionText
            : (spec.has(WidgetState.error) ? _p.danger : _p.text),
      KitPart.menubarItem =>
        hovered || pressed || selected ? _p.selectionText : _p.text,
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay => selected ? _p.selectionText : _p.text,
      KitPart.calendarToday => selected ? _p.selectionText : _p.selection,
      KitPart.toast => spec.has(WidgetState.error) ? _p.dangerText : _p.text,
      KitPart.tab => selected ? _p.text : _p.mutedText,
      KitPart.toggle => selected ? _p.text : _p.mutedText,
      KitPart.toolbarButton => _p.text,
      KitPart.avatar || KitPart.kbd => _p.mutedText,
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
      KitPart.input ||
      KitPart.switchTrack ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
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
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.calendarRange ||
      KitPart.carouselIndicator ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb ||
      KitPart.scrollbarButton => _p.text,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Pivot's dotted focus rectangle, drawn inside the box. Rows and header
    // cells sit edge to edge, so theirs hugs the edge.
    final double inset = switch (part) {
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.tableColumnHeader ||
      KitPart.navItem ||
      KitPart.menuItem => 1,
      KitPart.input => 0,
      _ => 3,
    };
    return CustomPaint(
      painter: _DottedRectPainter(
        part == KitPart.input ? const Color(0x00000000) : _p.text,
        inset,
      ),
    );
  }

  @override
  Color barrier(KitThemeData theme) => const Color(0x66000000);

  @override
  double get glyphStrokeWidth => 2;

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is TerraSkin && other.palette == palette;

  @override
  int get hashCode => Object.hash(TerraSkin, palette);
}

class _DottedRectPainter extends CustomPainter {
  const _DottedRectPainter(this.color, this.inset);

  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) {
      return;
    }
    final Rect r = (Offset.zero & size).deflate(inset + 0.5);
    if (r.isEmpty) {
      return;
    }
    final Paint dot = Paint()..color = color;
    void run(Offset from, Offset step, int count) {
      for (int i = 0; i < count; i += 2) {
        canvas.drawRect(
          Rect.fromLTWH(from.dx + step.dx * i, from.dy + step.dy * i, 1, 1),
          dot,
        );
      }
    }

    final int w = r.width.floor();
    final int h = r.height.floor();
    run(r.topLeft, const Offset(1, 0), w);
    run(Offset(r.left, r.bottom - 1), const Offset(1, 0), w);
    run(r.topLeft, const Offset(0, 1), h);
    run(Offset(r.right - 1, r.top), const Offset(0, 1), h);
  }

  @override
  bool shouldRepaint(_DottedRectPainter old) =>
      old.color != color || old.inset != inset;
}
