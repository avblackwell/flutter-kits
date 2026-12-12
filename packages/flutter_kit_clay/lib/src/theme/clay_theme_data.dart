/// @docImport 'clay_theme.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The colors, shapes, depths and type styles used by every clay widget.
///
/// Read it with [ClayTheme.of]. Build one with [ClayThemeData.light],
/// [ClayThemeData.dark] or [ClayThemeData.fromSeed], then adjust it with
/// [copyWith]. Two themes can be blended with [lerp], which is what
/// [AnimatedClayTheme] uses to animate between them.
@immutable
class ClayThemeData with Diagnosticable {
  /// Creates a theme from explicit values. Most apps start from one of the
  /// named factories instead.
  const ClayThemeData({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.success,
    required this.danger,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.highlight,
    required this.shade,
    required this.focusRing,
    this.radiusSmall = 12,
    this.radiusMedium = 20,
    this.radiusLarge = 32,
    this.depth = 6,
    this.softness = 1.6,
    this.minTapTarget = 48,
    this.duration = const Duration(milliseconds: 180),
    this.curve = Curves.easeOutCubic,
    this.fontFamily = bundledFontFamily,
  });

  /// A warm off-white clay with peach and lavender accents.
  factory ClayThemeData.light() => const ClayThemeData(
    brightness: Brightness.light,
    background: Color(0xFFF1ECE7),
    surface: Color(0xFFF1ECE7),
    primary: Color(0xFFF4A99B),
    onPrimary: Color(0xFF4A2620),
    secondary: Color(0xFFB9A9EE),
    onSecondary: Color(0xFF2C2350),
    success: Color(0xFF9ED9B6),
    danger: Color(0xFFEE8E98),
    onSurface: Color(0xFF4A4250),
    onSurfaceMuted: Color(0xFF7D7484),
    highlight: Color(0xFFFFFFFF),
    shade: Color(0xFFC9BFB6),
    focusRing: Color(0xFF8C7BE0),
  );

  /// A dusky plum clay for dark mode, keeping the same pastel accents.
  factory ClayThemeData.dark() => const ClayThemeData(
    brightness: Brightness.dark,
    background: Color(0xFF34303D),
    surface: Color(0xFF34303D),
    primary: Color(0xFFF1A596),
    onPrimary: Color(0xFF3B1E19),
    secondary: Color(0xFFAE9CF0),
    onSecondary: Color(0xFF221A45),
    success: Color(0xFF8CCFA8),
    danger: Color(0xFFEA8792),
    onSurface: Color(0xFFEDE6F2),
    onSurfaceMuted: Color(0xFFB4AABD),
    highlight: Color(0xFF453F51),
    shade: Color(0xFF23202A),
    focusRing: Color(0xFFC9BDFF),
  );

  /// Builds a pastel theme whose clay, highlight and shade are all tinted
  /// from [seed]. The seed becomes [primary]; [secondary] is its
  /// complementary-ish neighbour on the hue wheel.
  factory ClayThemeData.fromSeed(
    Color seed, {
    Brightness brightness = Brightness.light,
  }) {
    final HSLColor hsl = HSLColor.fromColor(seed);
    final bool isLight = brightness == Brightness.light;
    HSLColor tone(double hueShift, double saturation, double lightness) =>
        HSLColor.fromAHSL(
          1,
          (hsl.hue + hueShift) % 360,
          saturation.clamp(0, 1),
          lightness.clamp(0, 1),
        );
    final Color surface =
        (isLight
                ? tone(0, hsl.saturation * 0.35, 0.93)
                : tone(0, hsl.saturation * 0.18, 0.22))
            .toColor();
    return ClayThemeData(
      brightness: brightness,
      background: surface,
      surface: surface,
      primary: tone(0, 0.7, isLight ? 0.78 : 0.74).toColor(),
      onPrimary: tone(0, 0.45, 0.18).toColor(),
      secondary: tone(150, 0.6, isLight ? 0.8 : 0.74).toColor(),
      onSecondary: tone(150, 0.45, 0.18).toColor(),
      success: const Color(0xFF9ED9B6),
      danger: const Color(0xFFEE8E98),
      onSurface: (isLight ? tone(0, 0.12, 0.28) : tone(0, 0.2, 0.92)).toColor(),
      onSurfaceMuted: (isLight ? tone(0, 0.08, 0.46) : tone(0, 0.12, 0.72))
          .toColor(),
      highlight: (isLight ? tone(0, 0.4, 0.995) : tone(0, 0.16, 0.28))
          .toColor(),
      shade:
          (isLight
                  ? tone(0, hsl.saturation * 0.3, 0.78)
                  : tone(0, hsl.saturation * 0.2, 0.13))
              .toColor(),
      focusRing: tone(0, 0.6, isLight ? 0.55 : 0.8).toColor(),
    );
  }

  /// Whether this is a light or dark theme.
  final Brightness brightness;

  /// The canvas behind everything. Usually equal to [surface] so that raised
  /// clay appears to be pushed out of the same material.
  final Color background;

  /// The base color of neutral clay surfaces.
  final Color surface;

  /// The main accent, used for filled buttons, active tracks and selections.
  final Color primary;

  /// Text and glyph color drawn on [primary].
  final Color onPrimary;

  /// A second accent, used for secondary buttons and chips.
  final Color secondary;

  /// Text and glyph color drawn on [secondary].
  final Color onSecondary;

  /// A positive status color.
  final Color success;

  /// A destructive or error status color.
  final Color danger;

  /// The main text and glyph color on [surface].
  final Color onSurface;

  /// A softer text color for hints, captions and disabled content.
  final Color onSurfaceMuted;

  /// The color of the light that falls on clay edges facing the light source.
  final Color highlight;

  /// The color of the shadow on clay edges facing away from the light source.
  final Color shade;

  /// The color of the keyboard focus outline.
  final Color focusRing;

  /// Corner radius for small parts such as checkboxes and chips.
  final double radiusSmall;

  /// Corner radius for buttons, fields and list items.
  final double radiusMedium;

  /// Corner radius for cards and dialogs.
  final double radiusLarge;

  /// How far, in logical pixels, fully raised clay appears to stand off the
  /// background. Shadows are offset by this distance.
  final double depth;

  /// How soft the shadows are, as a multiple of [depth] used for blur.
  final double softness;

  /// The smallest interactive size, for accessibility. Defaults to 48.
  final double minTapTarget;

  /// The duration of press, hover and toggle animations.
  final Duration duration;

  /// The curve of press, hover and toggle animations.
  final Curve curve;

  /// The bundled rounded sans (Nunito, SIL Open Font License), the default
  /// [fontFamily].
  static const String bundledFontFamily = 'packages/flutter_kit_clay/Nunito';

  /// The font family for clay text, or null for the platform default.
  /// Defaults to [bundledFontFamily].
  final String? fontFamily;

  /// The fill for the active part of a disabled control: a muted clay that
  /// stays visible in both light and dark themes.
  Color get disabledFill => Color.lerp(surface, onSurfaceMuted, 0.35)!;

  /// Default body text style.
  TextStyle get bodyStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.35,
    color: onSurface,
    fontWeight: FontWeight.w500,
    fontVariations: const <FontVariation>[FontVariation.weight(500)],
  );

  /// Style for button and control labels.
  TextStyle get labelStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.2,
    color: onSurface,
    fontWeight: FontWeight.w700,
    fontVariations: const <FontVariation>[FontVariation.weight(700)],
    letterSpacing: 0.2,
  );

  /// Style for secondary text such as subtitles and hints.
  TextStyle get captionStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 1.3,
    color: onSurfaceMuted,
    fontWeight: FontWeight.w500,
    fontVariations: const <FontVariation>[FontVariation.weight(500)],
  );

  /// Style for dialog and card titles.
  TextStyle get titleStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 1.25,
    color: onSurface,
    fontWeight: FontWeight.w800,
    fontVariations: const <FontVariation>[FontVariation.weight(800)],
  );

  /// Style for large page headings.
  TextStyle get headlineStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    height: 1.15,
    color: onSurface,
    fontWeight: FontWeight.w900,
    fontVariations: const <FontVariation>[FontVariation.weight(900)],
    letterSpacing: -0.4,
  );

  /// The color that reads best on top of [color]: [onPrimary],
  /// [onSecondary] or [onSurface].
  Color foregroundFor(Color color) {
    if (color == primary) return onPrimary;
    if (color == secondary) return onSecondary;
    if (color == surface || color == background) return onSurface;
    return color.computeLuminance() > 0.3
        ? const Color(0xFF3A3340)
        : const Color(0xFFFAF6FB);
  }

  /// Returns a copy of this theme with the given fields replaced.
  ClayThemeData copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? success,
    Color? danger,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? highlight,
    Color? shade,
    Color? focusRing,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    double? depth,
    double? softness,
    double? minTapTarget,
    Duration? duration,
    Curve? curve,
    String? fontFamily,
  }) {
    return ClayThemeData(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      highlight: highlight ?? this.highlight,
      shade: shade ?? this.shade,
      focusRing: focusRing ?? this.focusRing,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      depth: depth ?? this.depth,
      softness: softness ?? this.softness,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  /// Linearly interpolates between two themes. Discrete values (brightness,
  /// curve, font family) switch at the midpoint.
  static ClayThemeData lerp(ClayThemeData a, ClayThemeData b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    double d(double x, double y) => lerpDouble(x, y, t)!;
    final bool first = t < 0.5;
    return ClayThemeData(
      brightness: first ? a.brightness : b.brightness,
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      primary: c(a.primary, b.primary),
      onPrimary: c(a.onPrimary, b.onPrimary),
      secondary: c(a.secondary, b.secondary),
      onSecondary: c(a.onSecondary, b.onSecondary),
      success: c(a.success, b.success),
      danger: c(a.danger, b.danger),
      onSurface: c(a.onSurface, b.onSurface),
      onSurfaceMuted: c(a.onSurfaceMuted, b.onSurfaceMuted),
      highlight: c(a.highlight, b.highlight),
      shade: c(a.shade, b.shade),
      focusRing: c(a.focusRing, b.focusRing),
      radiusSmall: d(a.radiusSmall, b.radiusSmall),
      radiusMedium: d(a.radiusMedium, b.radiusMedium),
      radiusLarge: d(a.radiusLarge, b.radiusLarge),
      depth: d(a.depth, b.depth),
      softness: d(a.softness, b.softness),
      minTapTarget: d(a.minTapTarget, b.minTapTarget),
      duration: first ? a.duration : b.duration,
      curve: first ? a.curve : b.curve,
      fontFamily: first ? a.fontFamily : b.fontFamily,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClayThemeData &&
        other.brightness == brightness &&
        other.background == background &&
        other.surface == surface &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.secondary == secondary &&
        other.onSecondary == onSecondary &&
        other.success == success &&
        other.danger == danger &&
        other.onSurface == onSurface &&
        other.onSurfaceMuted == onSurfaceMuted &&
        other.highlight == highlight &&
        other.shade == shade &&
        other.focusRing == focusRing &&
        other.radiusSmall == radiusSmall &&
        other.radiusMedium == radiusMedium &&
        other.radiusLarge == radiusLarge &&
        other.depth == depth &&
        other.softness == softness &&
        other.minTapTarget == minTapTarget &&
        other.duration == duration &&
        other.curve == curve &&
        other.fontFamily == fontFamily;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    brightness,
    background,
    surface,
    primary,
    onPrimary,
    secondary,
    onSecondary,
    success,
    danger,
    onSurface,
    onSurfaceMuted,
    highlight,
    shade,
    focusRing,
    radiusSmall,
    radiusMedium,
    radiusLarge,
    depth,
    softness,
    minTapTarget,
    duration,
    curve,
    fontFamily,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('primary', primary))
      ..add(ColorProperty('secondary', secondary))
      ..add(ColorProperty('highlight', highlight))
      ..add(ColorProperty('shade', shade))
      ..add(DoubleProperty('depth', depth))
      ..add(DoubleProperty('softness', softness));
  }
}

/// A [Tween] that blends two [ClayThemeData]s with [ClayThemeData.lerp].
class ClayThemeDataTween extends Tween<ClayThemeData> {
  /// Creates a tween between [begin] and [end].
  ClayThemeDataTween({super.begin, super.end});

  @override
  ClayThemeData lerp(double t) => ClayThemeData.lerp(begin!, end!, t);
}
