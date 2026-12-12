import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import '../painting/terminal_painters.dart';
import '../theme/terminal_theme.dart';

/// The terminal look for the shared `Kit*` widgets in `flutter_kit_core`.
///
/// ```dart
/// KitApp(theme: TerminalKit.green(), home: const MyHome());
/// ```
///
/// Swap the theme for any other kit and the same screens repaint without
/// moving: phosphor text on a dark screen with scanlines, box-drawing
/// frames, inverse video for hover and selection, and block-cell meters.
///
/// The animated `CrtScreen` (flicker and refresh band) and the `Terminal*`
/// widgets stay available as optional extras; the shared widgets never need
/// them.
abstract final class TerminalKit {
  /// Classic green phosphor.
  static KitThemeData green() =>
      fromTerminal(TerminalThemeData.phosphor(TerminalPhosphor.green));

  /// Warm amber phosphor.
  static KitThemeData amber() => fromTerminal(
    TerminalThemeData.phosphor(TerminalPhosphor.amber),
    name: 'Terminal amber',
  );

  /// Cool white phosphor.
  static KitThemeData white() => fromTerminal(
    TerminalThemeData.phosphor(TerminalPhosphor.white),
    name: 'Terminal white',
  );

  /// Builds a kit theme from any [TerminalThemeData].
  ///
  /// Only colors, line style, glow and scanlines are taken from [t]; its
  /// text size and spacing are ignored, because sizes in the shared widgets
  /// come from `KitMetrics` and are the same in every kit.
  static KitThemeData fromTerminal(
    TerminalThemeData t, {
    String name = 'Terminal',
  }) {
    final Color muted = Color.alphaBlend(
      t.dim.withValues(alpha: 0.16),
      t.background,
    );
    return KitThemeData(
      name: name,
      brightness: Brightness.dark,
      skin: TerminalSkin(t),
      // Text-mode screens redraw at once; only the skeleton blinks, at the
      // cursor's rate.
      motion: KitMotion(
        fast: Duration.zero,
        normal: const Duration(milliseconds: 60),
        slow: const Duration(milliseconds: 90),
        curve: Curves.linear,
        pulse: t.cursorBlinkInterval * 2,
      ),
      typography: KitTypography(
        fontFamily: t.textStyle.fontFamily,
        fontFamilyFallback: t.textStyle.fontFamilyFallback,
        monoFontFamily: t.textStyle.fontFamily,
        regular: FontWeight.w500,
        strong: FontWeight.w700,
      ),
      colors: KitColors(
        background: t.background,
        foreground: t.foreground,
        card: t.background,
        cardForeground: t.foreground,
        popover: t.background,
        popoverForeground: t.foreground,
        primary: t.foreground,
        primaryForeground: t.background,
        secondary: muted,
        secondaryForeground: t.foreground,
        muted: muted,
        mutedForeground: t.dim,
        accent: t.foreground,
        accentForeground: t.background,
        destructive: t.error,
        destructiveForeground: t.background,
        border: t.dim,
        input: t.foreground,
        ring: t.accent,
        selection: t.foreground.withValues(alpha: 0.35),
      ),
    );
  }
}

/// The painter behind [TerminalKit]: box-drawing frames with a phosphor
/// glow, inverse video for highlighted controls and cell-block meters.
class TerminalSkin extends KitSkin {
  /// Creates the skin for a terminal palette.
  const TerminalSkin(this.terminal);

  /// The terminal colors, line style, glow and scanline settings.
  final TerminalThemeData terminal;

  TerminalThemeData get _t => terminal;

  bool get _rounded => _t.borderStyle == TerminalBorderStyle.rounded;

  /// A box-drawing frame in the theme's line style.
  Widget _frame(
    Color line, {
    Color? fill,
    TerminalBorderStyle? style,
    bool glow = true,
  }) => CustomPaint(
    painter: TerminalBorderPainter(
      color: line,
      style: style ?? _t.borderStyle,
      strokeWidth: _t.borderWidth,
      glowRadius: glow ? _t.glowRadius : 0,
      glowOpacity: glow ? _t.glowOpacity * 0.6 : 0,
      fill: fill ?? _t.background,
    ),
  );

  /// A thin single frame for small controls, where a double or heavy line
  /// would swallow the content.
  Widget _thin(Color line, {Color? fill}) => _frame(
    line,
    fill: fill,
    style: _rounded ? TerminalBorderStyle.rounded : TerminalBorderStyle.single,
  );

  /// A solid block of phosphor with a soft glow: inverse video.
  Widget _inverse(Color fill) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      boxShadow: _t.glowRadius > 0
          ? <BoxShadow>[
              BoxShadow(
                color: fill.withValues(alpha: _t.glowOpacity * 0.6),
                blurRadius: _t.glowRadius,
              ),
            ]
          : null,
    ),
  );

  Widget _fill(Color color) => ColoredBox(color: color);

  Widget _rule(Color color, {Color? fill, bool dotted = false}) => CustomPaint(
    painter: _BottomRulePainter(color, fill: fill, dotted: dotted),
  );

  static const Widget _none = SizedBox.shrink();

  @override
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec) {
    final Color fg = _t.foreground;
    final Color dim = _t.dim;
    final Color muted = theme.colors.muted;
    final bool hovered = spec.has(WidgetState.hovered);
    final bool pressed = spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool focused = spec.has(WidgetState.focused);
    final bool error = spec.has(WidgetState.error);
    final bool lit = hovered || pressed;
    final KitPart p = spec.part;
    final Widget painted = switch (p) {
      KitPart.page => CustomPaint(
        painter: TerminalScreenPainter(
          background: _t.background,
          scanlineOpacity: _t.scanlineOpacity,
          scanlineSpacing: _t.scanlineSpacing,
          vignette: _t.vignetteStrength,
        ),
      ),
      // Panels use the double box-drawing frame of a text-mode UI; floating
      // and list surfaces keep the single line.
      KitPart.card => _frame(
        fg,
        style: _t.borderStyle == TerminalBorderStyle.single
            ? TerminalBorderStyle.double
            : null,
      ),
      KitPart.popover ||
      KitPart.sheet ||
      KitPart.sidebar ||
      KitPart.table => _frame(fg),
      // Dialogs wear the double frame of the kit's TerminalWindow.
      KitPart.dialog => _frame(
        fg,
        style: _t.borderStyle == TerminalBorderStyle.single
            ? TerminalBorderStyle.double
            : null,
      ),
      KitPart.alert || KitPart.statusField => _frame(fg),
      KitPart.alertDestructive => _frame(_t.error),
      // The default action is drawn in inverse video; it brightens to the
      // accent phosphor while hovered or pressed.
      KitPart.buttonPrimary => _inverse(lit ? _t.accent : fg),
      KitPart.buttonSecondary => lit ? _inverse(fg) : _thin(fg, fill: muted),
      KitPart.buttonOutline => lit ? _inverse(fg) : _thin(fg),
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton => lit ? _inverse(fg) : _none,
      KitPart.buttonDestructive => _inverse(
        lit ? Color.lerp(_t.error, _t.accent, 0.35)! : _t.error,
      ),
      KitPart.toggle || KitPart.toolbarButton =>
        selected || pressed
            ? _inverse(fg)
            : hovered
            ? _thin(dim)
            : _none,
      KitPart.badgePrimary => _fill(fg),
      KitPart.badgeSecondary => _thin(dim, fill: muted),
      KitPart.badgeOutline => _thin(fg),
      KitPart.badgeDestructive => _fill(_t.error),
      KitPart.input => _thin(
        error
            ? _t.error
            : focused
            ? _t.accent
            : fg,
      ),
      // A disabled box is drawn as an outline with a dim mark, not in
      // inverse video, so it does not read as an active, checked box.
      KitPart.checkbox =>
        selected && !spec.has(WidgetState.disabled)
            ? _inverse(error ? _t.error : fg)
            : _thin(error ? _t.error : fg),
      KitPart.radio => CustomPaint(
        painter: _RingPainter(error ? _t.error : fg, _t.borderWidth),
      ),
      KitPart.switchTrack => selected ? _inverse(fg) : _thin(fg),
      // The thumb is a solid cell, dark on a lit track.
      KitPart.switchThumb => Padding(
        padding: const EdgeInsets.all(1),
        child: _fill(selected ? _t.background : fg),
      ),
      KitPart.sliderTrack || KitPart.progressTrack => CustomPaint(
        painter: _CellsPainter(fg, dim, filled: false),
      ),
      KitPart.sliderRange || KitPart.progressIndicator => CustomPaint(
        painter: _CellsPainter(
          fg,
          dim,
          filled: true,
          glowRadius: _t.glowRadius,
          glowOpacity: _t.glowOpacity,
        ),
      ),
      KitPart.sliderThumb => _inverse(lit ? _t.accent : fg),
      KitPart.separator => _fill(dim),
      KitPart.tabList => _rule(dim),
      KitPart.tab =>
        selected || pressed
            ? _inverse(fg)
            : hovered
            ? _thin(dim)
            : _none,
      KitPart.tooltip => _thin(fg),
      KitPart.menuItem => lit ? _inverse(error ? _t.error : fg) : _none,
      // A Midnight-Commander-style title bar, inset to clear the frame.
      KitPart.dialogHeader => Padding(
        padding: EdgeInsets.fromLTRB(_inset, _inset, _inset, 0),
        child: _fill(fg),
      ),
      KitPart.avatar => _thin(fg, fill: muted),
      // A light-shade block that blinks with the cursor.
      KitPart.skeleton => Opacity(
        opacity: spec.animation < 0.5 ? 1 : 0.45,
        child: CustomPaint(painter: _ShadePainter(dim, fill: muted)),
      ),
      KitPart.link => _none,
      KitPart.menubar ||
      KitPart.statusBar ||
      KitPart.toolbar => _rule(fg, fill: muted),
      KitPart.menubarItem => selected || lit ? _inverse(fg) : _none,
      KitPart.sheetHandle => _fill(dim),
      KitPart.toast => _frame(error ? _t.error : fg),
      KitPart.accordionTrigger => lit ? _fill(muted) : _none,
      KitPart.navItem || KitPart.listItem =>
        selected || pressed
            ? _inverse(fg)
            : hovered
            ? _fill(muted)
            : _none,
      KitPart.tableHeader ||
      KitPart.tableColumnHeader => _rule(fg, fill: muted),
      KitPart.tableRow =>
        selected
            ? _inverse(fg)
            : _rule(dim, fill: hovered ? muted : null, dotted: true),
      KitPart.calendarDay =>
        selected
            ? _inverse(fg)
            : hovered
            ? _thin(dim)
            : _none,
      KitPart.calendarToday =>
        selected ? _inverse(fg) : _thin(_t.accent, fill: muted),
      KitPart.calendarRange => _fill(muted),
      KitPart.carouselIndicator => selected ? _inverse(fg) : _thin(dim),
      KitPart.resizeHandle => CustomPaint(
        painter: KitCenterLinePainter(lit || focused ? fg : dim),
      ),
      KitPart.scrollbarTrack => CustomPaint(
        painter: _ShadePainter(dim.withValues(alpha: 0.6)),
      ),
      KitPart.scrollbarThumb => Padding(
        padding: const EdgeInsets.all(2),
        child: _fill(lit ? fg : dim),
      ),
      KitPart.kbd => _thin(dim, fill: muted),
    };
    return spec.has(WidgetState.disabled)
        ? Opacity(opacity: 0.45, child: painted)
        : painted;
  }

  /// How far the dialog's frame reaches into the box.
  double get _inset {
    final TerminalBorderStyle style =
        _t.borderStyle == TerminalBorderStyle.single
        ? TerminalBorderStyle.double
        : _t.borderStyle;
    return TerminalBorderPainter.insetFor(style, _t.borderWidth) +
        _t.borderWidth;
  }

  @override
  Color foreground(KitThemeData theme, KitSurfaceSpec spec) {
    if (spec.has(WidgetState.disabled)) {
      return _t.dim.withValues(alpha: 0.75);
    }
    final Color fg = _t.foreground;
    final Color paper = _t.background;
    final bool lit =
        spec.has(WidgetState.hovered) || spec.has(WidgetState.pressed);
    final bool selected = spec.has(WidgetState.selected);
    final bool error = spec.has(WidgetState.error);
    return switch (spec.part) {
      KitPart.buttonPrimary ||
      KitPart.buttonDestructive ||
      KitPart.badgePrimary ||
      KitPart.badgeDestructive ||
      KitPart.dialogHeader ||
      KitPart.sliderThumb => paper,
      KitPart.buttonSecondary ||
      KitPart.buttonOutline ||
      KitPart.buttonGhost ||
      KitPart.spinnerButton ||
      KitPart.scrollbarButton ||
      KitPart.menubarItem => lit || selected ? paper : fg,
      KitPart.toggle ||
      KitPart.toolbarButton ||
      KitPart.tab => selected || spec.has(WidgetState.pressed) ? paper : _t.dim,
      KitPart.navItem || KitPart.listItem =>
        selected || spec.has(WidgetState.pressed) ? paper : fg,
      KitPart.menuItem =>
        lit
            ? paper
            : error
            ? _t.error
            : fg,
      KitPart.checkbox || KitPart.switchTrack => selected ? paper : fg,
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.carouselIndicator => selected ? paper : fg,
      KitPart.radio => error ? _t.error : fg,
      KitPart.alertDestructive => _t.error,
      KitPart.toast => error ? _t.error : fg,
      KitPart.input => error ? _t.error : fg,
      KitPart.link => _t.accent,
      KitPart.badgeSecondary ||
      KitPart.tableHeader ||
      KitPart.tableColumnHeader ||
      KitPart.kbd ||
      KitPart.avatar => _t.dim,
      KitPart.page ||
      KitPart.card ||
      KitPart.badgeOutline ||
      KitPart.alert ||
      KitPart.statusField ||
      KitPart.switchThumb ||
      KitPart.sliderTrack ||
      KitPart.sliderRange ||
      KitPart.progressTrack ||
      KitPart.progressIndicator ||
      KitPart.separator ||
      KitPart.tabList ||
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
      KitPart.calendarRange ||
      KitPart.resizeHandle ||
      KitPart.scrollbarTrack ||
      KitPart.scrollbarThumb => fg,
    };
  }

  @override
  Widget focus(BuildContext context, KitThemeData theme, KitPart part) {
    // Text fields show focus with their own bright frame and caret.
    final double outset = switch (part) {
      KitPart.input => double.nan,
      KitPart.checkbox ||
      KitPart.radio ||
      KitPart.switchTrack ||
      KitPart.sliderThumb ||
      KitPart.avatar ||
      KitPart.carouselIndicator => 3,
      KitPart.menuItem ||
      KitPart.navItem ||
      KitPart.listItem ||
      KitPart.tableRow ||
      KitPart.calendarDay ||
      KitPart.calendarToday ||
      KitPart.accordionTrigger ||
      KitPart.resizeHandle => 0,
      _ => 2,
    };
    if (outset.isNaN) {
      return _none;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          left: -outset,
          top: -outset,
          right: -outset,
          bottom: -outset,
          child: CustomPaint(
            painter: TerminalBorderPainter(
              color: _t.accent,
              style: _rounded && part != KitPart.radio
                  ? TerminalBorderStyle.rounded
                  : TerminalBorderStyle.single,
              strokeWidth: _t.borderWidth,
              glowRadius: _t.glowRadius,
              glowOpacity: _t.glowOpacity,
            ),
          ),
        ),
      ],
    );
  }

  @override
  ShapeBorder shape(KitThemeData theme, KitPart part) => switch (part) {
    KitPart.radio => const CircleBorder(),
    _ =>
      _rounded
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
          : const RoundedRectangleBorder(),
  };

  @override
  Color barrier(KitThemeData theme) => _t.background.withValues(alpha: 0.7);

  @override
  double get glyphStrokeWidth => math.max(2, _t.borderWidth * 1.25);

  @override
  StrokeCap get glyphStrokeCap => StrokeCap.square;

  @override
  bool operator ==(Object other) =>
      other is TerminalSkin && other.terminal == terminal;

  @override
  int get hashCode => terminal.hashCode;
}

/// A ring for radio buttons, in the kit's line width.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      (Offset.zero & size).deflate(width / 2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.width != width;
}

/// Character-cell blocks on a fixed pitch from the left edge, so a filled
/// range lines up with the empty track behind it.
class _CellsPainter extends CustomPainter {
  const _CellsPainter(
    this.color,
    this.emptyColor, {
    required this.filled,
    this.glowRadius = 0,
    this.glowOpacity = 0,
  });

  static const double pitch = 9;

  final Color color;
  final Color emptyColor;
  final bool filled;
  final double glowRadius;
  final double glowOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    const double gap = 1.5;
    final Paint solid = Paint()..color = color;
    final Paint dot = Paint()..color = emptyColor;
    final Paint? glow = filled && glowRadius > 0 && glowOpacity > 0
        ? (Paint()
            ..color = color.withValues(alpha: glowOpacity * color.a)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius / 2))
        : null;
    for (double x = 0; x < size.width; x += pitch) {
      final Rect cell = Rect.fromLTWH(x + gap / 2, 0, pitch - gap, size.height);
      if (filled) {
        if (glow != null) canvas.drawRect(cell, glow);
        canvas.drawRect(cell, solid);
      } else {
        final double step = math.max(2, cell.width / 3);
        for (double y = step / 2; y < size.height; y += step) {
          for (double dx = cell.left + step / 2; dx < cell.right; dx += step) {
            canvas.drawRect(
              Rect.fromCenter(center: Offset(dx, y), width: 1.2, height: 1.2),
              dot,
            );
          }
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CellsPainter old) =>
      old.color != color ||
      old.emptyColor != emptyColor ||
      old.filled != filled ||
      old.glowRadius != glowRadius ||
      old.glowOpacity != glowOpacity;
}

/// A light-shade fill (a sparse dot grid), as in the `░` block character.
class _ShadePainter extends CustomPainter {
  const _ShadePainter(this.color, {this.fill});

  final Color color;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    if (fill != null) {
      canvas.drawRect(r, Paint()..color = fill!);
    }
    final Paint p = Paint()..color = color;
    const double step = 3;
    for (double y = 1; y < size.height; y += step) {
      final double start = ((y - 1) / step).round().isEven ? 1 : 2.5;
      for (double x = start; x < size.width; x += step) {
        canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), p);
      }
    }
  }

  @override
  bool shouldRepaint(_ShadePainter old) =>
      old.color != color || old.fill != fill;
}

/// An optional fill with a line along the bottom edge.
class _BottomRulePainter extends CustomPainter {
  const _BottomRulePainter(this.color, {this.fill, this.dotted = false});

  final Color color;
  final Color? fill;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    if (fill != null) {
      canvas.drawRect(r, Paint()..color = fill!);
    }
    final Paint p = Paint()..color = color;
    final double y = size.height - 1;
    if (!dotted) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
      return;
    }
    for (double x = 0; x < size.width; x += 4) {
      canvas.drawRect(Rect.fromLTWH(x, y, 2, 1), p);
    }
  }

  @override
  bool shouldRepaint(_BottomRulePainter old) =>
      old.color != color || old.fill != fill || old.dotted != dotted;
}
