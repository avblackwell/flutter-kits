/// @docImport '../widgets/mono_desktop.dart';
/// @docImport '../widgets/mono_text_field.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../painting/mono_pattern.dart';

/// Visual configuration for every widget in the monochrome kit.
///
/// A one-bit look needs only two colors: [ink] and [paper]. Everything else
/// (grays, disabled states, shadows) is produced from those two with dither
/// patterns, so swapping them (see [MonoThemeData.inverted]) re-skins the
/// whole kit, including phosphor-style green or amber screens.
@immutable
class MonoThemeData with Diagnosticable {
  /// The bundled bitmap-era system face (ChicagoFLF, public domain), used
  /// for all text by default. It is already heavy, so titles stay at its one
  /// weight instead of a faked bold.
  static const String bundledFontFamily =
      'packages/flutter_kit_monochrome/ChicagoFLF';

  /// Creates a theme. All values have sensible one-bit defaults.
  const MonoThemeData({
    this.ink = const Color(0xFF000000),
    this.paper = const Color(0xFFFFFFFF),
    this.pixel = 1,
    this.borderWidth = 1,
    this.shadowDepth = 1,
    this.buttonRadius = 6,
    this.desktopPattern = MonoPattern.gray50,
    this.disabledPattern = MonoPattern.gray50,
    this.textStyle = const TextStyle(
      fontFamily: bundledFontFamily,
      fontSize: 13,
      height: 1.25,
    ),
    this.titleTextStyle = const TextStyle(
      fontFamily: bundledFontFamily,
      fontSize: 13,
      height: 1.25,
    ),
    this.selectionColor = const Color(0x66000000),
    this.controlSize = 13,
    this.animationDuration = const Duration(milliseconds: 120),
  });

  /// A white-on-black version of the default theme.
  const MonoThemeData.inverted()
    : this(
        ink: const Color(0xFFFFFFFF),
        paper: const Color(0xFF000000),
        selectionColor: const Color(0x66FFFFFF),
      );

  /// Foreground color: outlines, text, set pattern pixels.
  final Color ink;

  /// Background color: fills, unset pattern pixels.
  final Color paper;

  /// Size of one "screen pixel" in logical pixels. Raise to 2 for a chunky,
  /// zoomed look. Line widths, dither patterns and icons scale with it.
  final double pixel;

  /// Width of control outlines, in [pixel]s.
  final double borderWidth;

  /// Depth of one-bit drop shadows under windows, menus and pop-ups, in
  /// [pixel]s. Set to 0 to disable.
  final double shadowDepth;

  /// Corner radius of push buttons in logical pixels.
  final double buttonRadius;

  /// Pattern painted behind [MonoDesktop] windows.
  final MonoPattern desktopPattern;

  /// Pattern used to "gray out" disabled controls by masking their ink.
  final MonoPattern disabledPattern;

  /// Base text style. Its color is ignored; [ink] is applied on top.
  final TextStyle textStyle;

  /// Style for window titles, menu titles and dialog headings.
  final TextStyle titleTextStyle;

  /// Highlight behind selected text in [MonoTextField]. A translucent ink is
  /// the one deliberate non-one-bit value, because an opaque highlight would
  /// hide the selected glyphs.
  final Color selectionColor;

  /// Edge length of check boxes and radio buttons, in logical pixels.
  final double controlSize;

  /// Duration of the few animations the kit uses (switch knob, progress).
  /// Animations are skipped when the platform asks to reduce motion.
  final Duration animationDuration;

  /// [textStyle] with [ink] applied.
  TextStyle get bodyStyle => textStyle.copyWith(color: ink);

  /// [titleTextStyle] with [ink] applied.
  TextStyle get titleStyle => titleTextStyle.copyWith(color: ink);

  /// Outline width in logical pixels.
  double get stroke => borderWidth * pixel;

  /// Shadow depth in logical pixels.
  double get shadow => shadowDepth * pixel;

  /// Returns a copy with the given fields replaced.
  MonoThemeData copyWith({
    Color? ink,
    Color? paper,
    double? pixel,
    double? borderWidth,
    double? shadowDepth,
    double? buttonRadius,
    MonoPattern? desktopPattern,
    MonoPattern? disabledPattern,
    TextStyle? textStyle,
    TextStyle? titleTextStyle,
    Color? selectionColor,
    double? controlSize,
    Duration? animationDuration,
  }) {
    return MonoThemeData(
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      pixel: pixel ?? this.pixel,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowDepth: shadowDepth ?? this.shadowDepth,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      desktopPattern: desktopPattern ?? this.desktopPattern,
      disabledPattern: disabledPattern ?? this.disabledPattern,
      textStyle: textStyle ?? this.textStyle,
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      selectionColor: selectionColor ?? this.selectionColor,
      controlSize: controlSize ?? this.controlSize,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  /// Linearly interpolates between two themes. Discrete values (patterns,
  /// durations) switch at the midpoint.
  static MonoThemeData lerp(MonoThemeData a, MonoThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    final bool first = t < 0.5;
    return MonoThemeData(
      ink: Color.lerp(a.ink, b.ink, t)!,
      paper: Color.lerp(a.paper, b.paper, t)!,
      pixel: lerpDouble(a.pixel, b.pixel, t)!,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      shadowDepth: lerpDouble(a.shadowDepth, b.shadowDepth, t)!,
      buttonRadius: lerpDouble(a.buttonRadius, b.buttonRadius, t)!,
      desktopPattern: first ? a.desktopPattern : b.desktopPattern,
      disabledPattern: first ? a.disabledPattern : b.disabledPattern,
      textStyle: TextStyle.lerp(a.textStyle, b.textStyle, t)!,
      titleTextStyle: TextStyle.lerp(a.titleTextStyle, b.titleTextStyle, t)!,
      selectionColor: Color.lerp(a.selectionColor, b.selectionColor, t)!,
      controlSize: lerpDouble(a.controlSize, b.controlSize, t)!,
      animationDuration: first ? a.animationDuration : b.animationDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is MonoThemeData &&
        other.ink == ink &&
        other.paper == paper &&
        other.pixel == pixel &&
        other.borderWidth == borderWidth &&
        other.shadowDepth == shadowDepth &&
        other.buttonRadius == buttonRadius &&
        other.desktopPattern == desktopPattern &&
        other.disabledPattern == disabledPattern &&
        other.textStyle == textStyle &&
        other.titleTextStyle == titleTextStyle &&
        other.selectionColor == selectionColor &&
        other.controlSize == controlSize &&
        other.animationDuration == animationDuration;
  }

  @override
  int get hashCode => Object.hash(
    ink,
    paper,
    pixel,
    borderWidth,
    shadowDepth,
    buttonRadius,
    desktopPattern,
    disabledPattern,
    textStyle,
    titleTextStyle,
    selectionColor,
    controlSize,
    animationDuration,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const MonoThemeData d = MonoThemeData();
    properties
      ..add(ColorProperty('ink', ink, defaultValue: d.ink))
      ..add(ColorProperty('paper', paper, defaultValue: d.paper))
      ..add(DoubleProperty('pixel', pixel, defaultValue: d.pixel))
      ..add(
        DoubleProperty('borderWidth', borderWidth, defaultValue: d.borderWidth),
      )
      ..add(
        DoubleProperty('shadowDepth', shadowDepth, defaultValue: d.shadowDepth),
      )
      ..add(
        DoubleProperty(
          'buttonRadius',
          buttonRadius,
          defaultValue: d.buttonRadius,
        ),
      )
      ..add(
        EnumProperty<MonoPattern>(
          'desktopPattern',
          desktopPattern,
          defaultValue: d.desktopPattern,
        ),
      )
      ..add(
        EnumProperty<MonoPattern>(
          'disabledPattern',
          disabledPattern,
          defaultValue: d.disabledPattern,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: d.textStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleTextStyle',
          titleTextStyle,
          defaultValue: d.titleTextStyle,
        ),
      )
      ..add(
        ColorProperty(
          'selectionColor',
          selectionColor,
          defaultValue: d.selectionColor,
        ),
      )
      ..add(
        DoubleProperty('controlSize', controlSize, defaultValue: d.controlSize),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'animationDuration',
          animationDuration,
          defaultValue: d.animationDuration,
        ),
      );
  }
}
