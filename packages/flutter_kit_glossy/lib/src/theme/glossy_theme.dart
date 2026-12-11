import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Named accent palettes that ship with the kit.
///
/// Each one is just a convenient starting [Color]; any color can be used as a
/// [GlossyThemeData.accent].
enum GlossyAccent {
  /// A cool sky blue gel.
  ocean(Color(0xFF1766C8)),

  /// A fresh lime green gel.
  lime(Color(0xFF2F7D0E)),

  /// A warm tangerine gel.
  tangerine(Color(0xFFB85200)),

  /// A deep grape purple gel.
  grape(Color(0xFF7B3AC0)),

  /// A bright bubblegum pink gel.
  bubblegum(Color(0xFFBF2D68)),

  /// A neutral smoky graphite gel.
  graphite(Color(0xFF5A626D));

  const GlossyAccent(this.color);

  // Every accent keeps at least 4.5:1 contrast against white labels, so
  // text on gel stays readable (WCAG AA).

  /// The base color of this accent.
  final Color color;
}

/// The design tokens used by every widget in `flutter_kit_glossy`.
///
/// Provide it to a subtree with [GlossyTheme] and read it with
/// [GlossyTheme.of]. The kit depends only on `package:flutter/widgets.dart`,
/// so it works in a plain [WidgetsApp] or alongside any design system.
@immutable
class GlossyThemeData with Diagnosticable {
  /// Creates a fully specified glossy theme.
  ///
  /// Prefer [GlossyThemeData.light] or [GlossyThemeData.dark], which derive
  /// every token from a single accent color.
  const GlossyThemeData({
    required this.brightness,
    required this.accent,
    required this.onAccent,
    required this.neutral,
    required this.background,
    required this.surface,
    required this.surfaceSunken,
    required this.metalLight,
    required this.metalDark,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.shadow,
    required this.focusRing,
    required this.radius,
    required this.controlHeight,
    required this.glossStrength,
    required this.shadowBlur,
    required this.disabledOpacity,
    required this.animationDuration,
  });

  /// A bright, airy theme derived from [accent].
  factory GlossyThemeData.light({Color accent = const Color(0xFF1766C8)}) {
    return GlossyThemeData(
      brightness: Brightness.light,
      accent: accent,
      onAccent: const Color(0xFFFFFFFF),
      neutral: const Color(0xFFDCE1E8),
      background: const Color(0xFFE9EDF2),
      surface: const Color(0xFFF7F9FB),
      surfaceSunken: const Color(0xFFFFFFFF),
      metalLight: const Color(0xFFE4E6EA),
      metalDark: const Color(0xFFB4B9C1),
      border: const Color(0xFF8C939D),
      text: const Color(0xFF1C2330),
      textMuted: const Color(0xFF5B6574),
      shadow: const Color(0x55000000),
      focusRing: accent.withValues(alpha: 0.55),
      radius: 10,
      controlHeight: 32,
      glossStrength: 0.85,
      shadowBlur: 6,
      disabledOpacity: 0.45,
      animationDuration: const Duration(milliseconds: 180),
    );
  }

  /// A smoky, low-light theme derived from [accent].
  factory GlossyThemeData.dark({Color accent = const Color(0xFF1766C8)}) {
    return GlossyThemeData(
      brightness: Brightness.dark,
      accent: accent,
      onAccent: const Color(0xFFFFFFFF),
      neutral: const Color(0xFF4A5260),
      background: const Color(0xFF1B1F26),
      surface: const Color(0xFF2A3039),
      surfaceSunken: const Color(0xFF15181D),
      metalLight: const Color(0xFF5C636E),
      metalDark: const Color(0xFF2E333B),
      border: const Color(0xFF0D0F12),
      text: const Color(0xFFEFF2F6),
      textMuted: const Color(0xFFA7B0BD),
      shadow: const Color(0x99000000),
      focusRing: accent.withValues(alpha: 0.7),
      radius: 10,
      controlHeight: 32,
      glossStrength: 0.6,
      shadowBlur: 8,
      disabledOpacity: 0.4,
      animationDuration: const Duration(milliseconds: 180),
    );
  }

  /// Whether this is a light or dark theme.
  final Brightness brightness;

  /// The primary gel color used for active and selected controls.
  final Color accent;

  /// Foreground color for text and glyphs drawn on [accent].
  final Color onAccent;

  /// The gel color for inactive controls such as secondary buttons.
  final Color neutral;

  /// The page background behind panels.
  final Color background;

  /// The fill of raised surfaces such as dialogs, menus and lists.
  final Color surface;

  /// The fill of recessed surfaces such as text fields and tracks.
  final Color surfaceSunken;

  /// The lightest tone of brushed metal.
  final Color metalLight;

  /// The darkest tone of brushed metal.
  final Color metalDark;

  /// Hairline outline color around controls.
  final Color border;

  /// Primary text color.
  final Color text;

  /// Secondary text color for hints and subtitles.
  final Color textMuted;

  /// Color of the soft drop shadows.
  final Color shadow;

  /// Color of the keyboard focus glow.
  final Color focusRing;

  /// Corner radius for rectangular controls.
  final double radius;

  /// Default height of single-line controls.
  final double controlHeight;

  /// Opacity, from 0 to 1, of the specular highlight on gel surfaces.
  final double glossStrength;

  /// Blur radius of drop shadows.
  final double shadowBlur;

  /// Opacity applied to disabled controls.
  final double disabledOpacity;

  /// Duration of state-change animations.
  final Duration animationDuration;

  /// Base text style for controls.
  TextStyle get labelStyle => TextStyle(
    color: text,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  /// Returns a copy with the given fields replaced.
  GlossyThemeData copyWith({
    Brightness? brightness,
    Color? accent,
    Color? onAccent,
    Color? neutral,
    Color? background,
    Color? surface,
    Color? surfaceSunken,
    Color? metalLight,
    Color? metalDark,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? shadow,
    Color? focusRing,
    double? radius,
    double? controlHeight,
    double? glossStrength,
    double? shadowBlur,
    double? disabledOpacity,
    Duration? animationDuration,
  }) {
    return GlossyThemeData(
      brightness: brightness ?? this.brightness,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      neutral: neutral ?? this.neutral,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      metalLight: metalLight ?? this.metalLight,
      metalDark: metalDark ?? this.metalDark,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      shadow: shadow ?? this.shadow,
      focusRing: focusRing ?? this.focusRing,
      radius: radius ?? this.radius,
      controlHeight: controlHeight ?? this.controlHeight,
      glossStrength: glossStrength ?? this.glossStrength,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      disabledOpacity: disabledOpacity ?? this.disabledOpacity,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  /// Linearly interpolates between two themes, for animated theme changes.
  static GlossyThemeData lerp(GlossyThemeData a, GlossyThemeData b, double t) {
    if (identical(a, b)) return a;
    return a._lerpTo(b, t);
  }

  GlossyThemeData _lerpTo(GlossyThemeData other, double t) {
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    return GlossyThemeData(
      brightness: t < 0.5 ? brightness : other.brightness,
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      neutral: c(neutral, other.neutral),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceSunken: c(surfaceSunken, other.surfaceSunken),
      metalLight: c(metalLight, other.metalLight),
      metalDark: c(metalDark, other.metalDark),
      border: c(border, other.border),
      text: c(text, other.text),
      textMuted: c(textMuted, other.textMuted),
      shadow: c(shadow, other.shadow),
      focusRing: c(focusRing, other.focusRing),
      radius: d(radius, other.radius),
      controlHeight: d(controlHeight, other.controlHeight),
      glossStrength: d(glossStrength, other.glossStrength),
      shadowBlur: d(shadowBlur, other.shadowBlur),
      disabledOpacity: d(disabledOpacity, other.disabledOpacity),
      animationDuration: t < 0.5 ? animationDuration : other.animationDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GlossyThemeData &&
        other.brightness == brightness &&
        other.accent == accent &&
        other.onAccent == onAccent &&
        other.neutral == neutral &&
        other.background == background &&
        other.surface == surface &&
        other.surfaceSunken == surfaceSunken &&
        other.metalLight == metalLight &&
        other.metalDark == metalDark &&
        other.border == border &&
        other.text == text &&
        other.textMuted == textMuted &&
        other.shadow == shadow &&
        other.focusRing == focusRing &&
        other.radius == radius &&
        other.controlHeight == controlHeight &&
        other.glossStrength == glossStrength &&
        other.shadowBlur == shadowBlur &&
        other.disabledOpacity == disabledOpacity &&
        other.animationDuration == animationDuration;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    brightness,
    accent,
    onAccent,
    neutral,
    background,
    surface,
    surfaceSunken,
    metalLight,
    metalDark,
    border,
    text,
    textMuted,
    shadow,
    focusRing,
    radius,
    controlHeight,
    glossStrength,
    shadowBlur,
    disabledOpacity,
    animationDuration,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('neutral', neutral))
      ..add(ColorProperty('surface', surface))
      ..add(DoubleProperty('radius', radius))
      ..add(DoubleProperty('glossStrength', glossStrength));
  }
}

/// Provides a [GlossyThemeData] to descendants and looks the active one up.
class GlossyTheme extends InheritedTheme {
  /// Applies [data] to [child].
  const GlossyTheme({super.key, required this.data, required super.child});

  /// The tokens for this subtree.
  final GlossyThemeData data;

  /// Returns the closest [GlossyThemeData], or a default light theme when
  /// there is no [GlossyTheme] above [context].
  static GlossyThemeData of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<GlossyTheme>();
    return inherited?.data ?? _fallback;
  }

  static final GlossyThemeData _fallback = GlossyThemeData.light();

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GlossyTheme(data: data, child: child);

  @override
  bool updateShouldNotify(GlossyTheme oldWidget) => data != oldWidget.data;
}

/// Animates changes to the [GlossyThemeData] provided to [child].
class AnimatedGlossyTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated glossy theme.
  const AnimatedGlossyTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = const Duration(milliseconds: 250),
    super.curve,
  });

  /// The target theme.
  final GlossyThemeData data;

  /// The subtree to theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedGlossyTheme> createState() =>
      _AnimatedGlossyThemeState();
}

class _GlossyThemeDataTween extends Tween<GlossyThemeData> {
  _GlossyThemeDataTween({super.begin});

  @override
  GlossyThemeData lerp(double t) => GlossyThemeData.lerp(begin!, end!, t);
}

class _AnimatedGlossyThemeState
    extends AnimatedWidgetBaseState<AnimatedGlossyTheme> {
  _GlossyThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (dynamic value) =>
                  _GlossyThemeDataTween(begin: value as GlossyThemeData),
            )
            as _GlossyThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      GlossyTheme(data: _data!.evaluate(animation), child: widget.child);
}
