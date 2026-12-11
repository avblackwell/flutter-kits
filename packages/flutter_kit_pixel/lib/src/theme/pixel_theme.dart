import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The font family of the bundled, original 5x7 pixel font.
const String kPixelFontFamily = 'PixelKitMono';

/// The package that ships [kPixelFontFamily].
const String kPixelFontPackage = 'flutter_kit_pixel';

/// Visual configuration shared by every widget in the kit.
///
/// Provide it with a [PixelTheme] ancestor. All sizes are expressed in
/// multiples of [pixelSize], the size of one "art pixel" in logical pixels,
/// so the whole kit can be scaled up or down by changing one value.
@immutable
class PixelThemeData with Diagnosticable {
  /// Creates a theme with every value given explicitly.
  ///
  /// Prefer [PixelThemeData.dusk] or [PixelThemeData.daybreak] and
  /// [copyWith] unless you are building a palette from scratch.
  const PixelThemeData({
    required this.brightness,
    required this.pixelSize,
    required this.background,
    required this.surface,
    required this.surfaceSunken,
    required this.outline,
    required this.highlight,
    required this.shade,
    required this.dropShadow,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.warning,
    required this.text,
    required this.textMuted,
    required this.focus,
    required this.disabled,
    required this.bodyStyle,
    required this.labelStyle,
    required this.titleStyle,
    required this.typewriterCharDuration,
    required this.blinkDuration,
  });

  /// A dark, dusky palette: deep navy surfaces with warm accents.
  factory PixelThemeData.dusk({double pixelSize = 3}) {
    return PixelThemeData(
      brightness: Brightness.dark,
      pixelSize: pixelSize,
      background: const Color(0xFF14142B),
      surface: const Color(0xFF2B2D5C),
      surfaceSunken: const Color(0xFF1C1D3F),
      outline: const Color(0xFF07070F),
      highlight: const Color(0xFF5B5FA8),
      shade: const Color(0xFF1A1B3A),
      dropShadow: const Color(0xFF07070F),
      primary: const Color(0xFFF2A541),
      onPrimary: const Color(0xFF241405),
      secondary: const Color(0xFF4FC1B6),
      onSecondary: const Color(0xFF06221F),
      danger: const Color(0xFFE5484D),
      onDanger: const Color(0xFFFFF1F1),
      success: const Color(0xFF6CCB5F),
      warning: const Color(0xFFF5D547),
      text: const Color(0xFFF4F1E8),
      textMuted: const Color(0xFFA6A4C8),
      focus: const Color(0xFFFFE066),
      disabled: const Color(0xFF55577A),
      bodyStyle: _baseStyle(16, const Color(0xFFF4F1E8)),
      labelStyle: _baseStyle(16, const Color(0xFFF4F1E8)),
      titleStyle: _baseStyle(24, const Color(0xFFF4F1E8)),
      typewriterCharDuration: const Duration(milliseconds: 35),
      blinkDuration: const Duration(milliseconds: 500),
    );
  }

  /// A light palette: parchment surfaces with grassy and berry accents.
  factory PixelThemeData.daybreak({double pixelSize = 3}) {
    return PixelThemeData(
      brightness: Brightness.light,
      pixelSize: pixelSize,
      background: const Color(0xFF9FD3E8),
      surface: const Color(0xFFF7EBCF),
      surfaceSunken: const Color(0xFFE6D3A8),
      outline: const Color(0xFF2A1E14),
      highlight: const Color(0xFFFFFBEF),
      shade: const Color(0xFFC9AE7C),
      dropShadow: const Color(0x662A1E14),
      primary: const Color(0xFF3E9E4F),
      onPrimary: const Color(0xFFF7FFF4),
      secondary: const Color(0xFF3B6FD1),
      onSecondary: const Color(0xFFF2F6FF),
      danger: const Color(0xFFC93A4F),
      onDanger: const Color(0xFFFFF3F4),
      success: const Color(0xFF3E9E4F),
      warning: const Color(0xFFE0A21B),
      text: const Color(0xFF2A1E14),
      textMuted: const Color(0xFF6E5A44),
      focus: const Color(0xFFD9480F),
      disabled: const Color(0xFFB4A68A),
      bodyStyle: _baseStyle(16, const Color(0xFF2A1E14)),
      labelStyle: _baseStyle(16, const Color(0xFF2A1E14)),
      titleStyle: _baseStyle(24, const Color(0xFF2A1E14)),
      typewriterCharDuration: const Duration(milliseconds: 35),
      blinkDuration: const Duration(milliseconds: 500),
    );
  }

  static TextStyle _baseStyle(double size, Color color) {
    return TextStyle(
      fontFamily: kPixelFontFamily,
      package: kPixelFontPackage,
      fontSize: size,
      height: 1.25,
      color: color,
    );
  }

  /// Whether this palette is light or dark overall.
  final Brightness brightness;

  /// Size of one art pixel in logical pixels. Borders, bevels, shadows and
  /// paddings are all multiples of it.
  final double pixelSize;

  /// Color behind everything, such as a scaffold or game screen.
  final Color background;

  /// Fill of raised panels, buttons and windows.
  final Color surface;

  /// Fill of inset areas: text fields, tracks and wells.
  final Color surfaceSunken;

  /// The dark one-pixel outline around every frame.
  final Color outline;

  /// The light bevel on the top-left inner edge of raised frames.
  final Color highlight;

  /// The dark bevel on the bottom-right inner edge of raised frames.
  final Color shade;

  /// The hard offset shadow under raised frames.
  final Color dropShadow;

  /// The main accent, used for primary buttons and selection.
  final Color primary;

  /// Content color on top of [primary].
  final Color onPrimary;

  /// A secondary accent, used for mana-style bars and toggles.
  final Color secondary;

  /// Content color on top of [secondary].
  final Color onSecondary;

  /// Destructive actions and low health.
  final Color danger;

  /// Content color on top of [danger].
  final Color onDanger;

  /// Healthy or completed states.
  final Color success;

  /// Caution states, such as half health.
  final Color warning;

  /// Default text and icon color.
  final Color text;

  /// Secondary text color.
  final Color textMuted;

  /// The color of keyboard focus indicators.
  final Color focus;

  /// Fill used by disabled controls.
  final Color disabled;

  /// Default text style for body copy.
  final TextStyle bodyStyle;

  /// Text style for button and control labels.
  final TextStyle labelStyle;

  /// Text style for window titles and headings.
  final TextStyle titleStyle;

  /// Delay between characters revealed by typewriter text.
  final Duration typewriterCharDuration;

  /// Half period of blinking cursors and prompts.
  final Duration blinkDuration;

  /// Converts a length in art pixels to logical pixels.
  double px(double units) => units * pixelSize;

  /// Returns a copy with the given fields replaced.
  PixelThemeData copyWith({
    Brightness? brightness,
    double? pixelSize,
    Color? background,
    Color? surface,
    Color? surfaceSunken,
    Color? outline,
    Color? highlight,
    Color? shade,
    Color? dropShadow,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? danger,
    Color? onDanger,
    Color? success,
    Color? warning,
    Color? text,
    Color? textMuted,
    Color? focus,
    Color? disabled,
    TextStyle? bodyStyle,
    TextStyle? labelStyle,
    TextStyle? titleStyle,
    Duration? typewriterCharDuration,
    Duration? blinkDuration,
  }) {
    return PixelThemeData(
      brightness: brightness ?? this.brightness,
      pixelSize: pixelSize ?? this.pixelSize,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      outline: outline ?? this.outline,
      highlight: highlight ?? this.highlight,
      shade: shade ?? this.shade,
      dropShadow: dropShadow ?? this.dropShadow,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      focus: focus ?? this.focus,
      disabled: disabled ?? this.disabled,
      bodyStyle: bodyStyle ?? this.bodyStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      typewriterCharDuration:
          typewriterCharDuration ?? this.typewriterCharDuration,
      blinkDuration: blinkDuration ?? this.blinkDuration,
    );
  }

  /// Linearly interpolates between two themes, for animated theme changes.
  static PixelThemeData lerp(PixelThemeData a, PixelThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return PixelThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      pixelSize: lerpDouble(a.pixelSize, b.pixelSize, t)!,
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      surfaceSunken: c(a.surfaceSunken, b.surfaceSunken),
      outline: c(a.outline, b.outline),
      highlight: c(a.highlight, b.highlight),
      shade: c(a.shade, b.shade),
      dropShadow: c(a.dropShadow, b.dropShadow),
      primary: c(a.primary, b.primary),
      onPrimary: c(a.onPrimary, b.onPrimary),
      secondary: c(a.secondary, b.secondary),
      onSecondary: c(a.onSecondary, b.onSecondary),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      success: c(a.success, b.success),
      warning: c(a.warning, b.warning),
      text: c(a.text, b.text),
      textMuted: c(a.textMuted, b.textMuted),
      focus: c(a.focus, b.focus),
      disabled: c(a.disabled, b.disabled),
      bodyStyle: TextStyle.lerp(a.bodyStyle, b.bodyStyle, t)!,
      labelStyle: TextStyle.lerp(a.labelStyle, b.labelStyle, t)!,
      titleStyle: TextStyle.lerp(a.titleStyle, b.titleStyle, t)!,
      typewriterCharDuration: t < 0.5
          ? a.typewriterCharDuration
          : b.typewriterCharDuration,
      blinkDuration: t < 0.5 ? a.blinkDuration : b.blinkDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PixelThemeData &&
        other.brightness == brightness &&
        other.pixelSize == pixelSize &&
        other.background == background &&
        other.surface == surface &&
        other.surfaceSunken == surfaceSunken &&
        other.outline == outline &&
        other.highlight == highlight &&
        other.shade == shade &&
        other.dropShadow == dropShadow &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.secondary == secondary &&
        other.onSecondary == onSecondary &&
        other.danger == danger &&
        other.onDanger == onDanger &&
        other.success == success &&
        other.warning == warning &&
        other.text == text &&
        other.textMuted == textMuted &&
        other.focus == focus &&
        other.disabled == disabled &&
        other.bodyStyle == bodyStyle &&
        other.labelStyle == labelStyle &&
        other.titleStyle == titleStyle &&
        other.typewriterCharDuration == typewriterCharDuration &&
        other.blinkDuration == blinkDuration;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    brightness,
    pixelSize,
    background,
    surface,
    surfaceSunken,
    outline,
    highlight,
    shade,
    dropShadow,
    primary,
    onPrimary,
    secondary,
    onSecondary,
    danger,
    onDanger,
    success,
    warning,
    text,
    textMuted,
    focus,
    disabled,
    bodyStyle,
    labelStyle,
    titleStyle,
    typewriterCharDuration,
    blinkDuration,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(DoubleProperty('pixelSize', pixelSize))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('primary', primary))
      ..add(ColorProperty('text', text));
  }
}

/// Makes a [PixelThemeData] available to the kit's widgets below it.
///
/// Also sets a [DefaultTextStyle] using [PixelThemeData.bodyStyle] so plain
/// [Text] widgets pick up the pixel font.
class PixelTheme extends StatelessWidget {
  /// Creates a pixel theme scope.
  const PixelTheme({super.key, required this.data, required this.child});

  /// The theme for descendant widgets.
  final PixelThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  static final PixelThemeData _fallback = PixelThemeData.dusk();

  /// The closest theme, or the default [PixelThemeData.dusk] if none.
  static PixelThemeData of(BuildContext context) {
    return maybeOf(context) ?? _fallback;
  }

  /// The closest theme, or null if there is no [PixelTheme] ancestor.
  static PixelThemeData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_InheritedPixelTheme>()
        ?.theme
        .data;
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedPixelTheme(
      theme: this,
      child: DefaultTextStyle.merge(style: data.bodyStyle, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelThemeData>('data', data));
  }
}

class _InheritedPixelTheme extends InheritedTheme {
  const _InheritedPixelTheme({required this.theme, required super.child});

  final PixelTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return PixelTheme(data: theme.data, child: child);
  }

  @override
  bool updateShouldNotify(_InheritedPixelTheme oldWidget) {
    return theme.data != oldWidget.theme.data;
  }
}

/// Animates changes to a [PixelTheme], interpolating colors and sizes.
class AnimatedPixelTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated pixel theme.
  const AnimatedPixelTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = const Duration(milliseconds: 200),
    super.curve,
    super.onEnd,
  });

  /// The target theme.
  final PixelThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedPixelTheme> createState() =>
      _AnimatedPixelThemeState();
}

class _PixelThemeDataTween extends Tween<PixelThemeData> {
  _PixelThemeDataTween({super.begin});

  @override
  PixelThemeData lerp(double t) => PixelThemeData.lerp(begin!, end!, t);
}

class _AnimatedPixelThemeState
    extends AnimatedWidgetBaseState<AnimatedPixelTheme> {
  _PixelThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => _PixelThemeDataTween(begin: value as PixelThemeData),
    ) as _PixelThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    return PixelTheme(data: _data!.evaluate(animation), child: widget.child);
  }
}
