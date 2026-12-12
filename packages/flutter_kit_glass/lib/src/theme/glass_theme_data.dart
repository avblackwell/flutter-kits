/// @docImport 'glass_theme.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Text styles used by the glass widgets.
///
/// Colors are intentionally left out of these styles: widgets apply
/// [GlassThemeData.foregroundColor] or [GlassThemeData.secondaryForegroundColor]
/// on top, so a single text theme works for light and dark glass.
@immutable
class GlassTextTheme with Diagnosticable {
  /// Creates a text theme for glass widgets.
  const GlassTextTheme({
    this.display = const TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.6,
    ),
    this.title = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.25,
      letterSpacing: -0.2,
    ),
    this.body = const TextStyle(fontSize: 15, height: 1.4),
    this.label = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: 0.1,
    ),
    this.caption = const TextStyle(fontSize: 12, height: 1.3),
  });

  /// Large headline text, such as a page heading.
  final TextStyle display;

  /// Titles for panels, dialogs and sections.
  final TextStyle title;

  /// Default paragraph text.
  final TextStyle body;

  /// Text on buttons, tabs, chips and other controls.
  final TextStyle label;

  /// Small supporting text such as subtitles and helper text.
  final TextStyle caption;

  /// Returns a copy of this text theme with the given fields replaced.
  GlassTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return GlassTextTheme(
      display: display ?? this.display,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
    );
  }

  /// Applies [fontFamily] to every style in this theme.
  GlassTextTheme apply({String? fontFamily}) {
    if (fontFamily == null) {
      return this;
    }
    return GlassTextTheme(
      display: display.apply(fontFamily: fontFamily),
      title: title.apply(fontFamily: fontFamily),
      body: body.apply(fontFamily: fontFamily),
      label: label.apply(fontFamily: fontFamily),
      caption: caption.apply(fontFamily: fontFamily),
    );
  }

  /// Linearly interpolates between two text themes.
  static GlassTextTheme lerp(GlassTextTheme a, GlassTextTheme b, double t) {
    if (identical(a, b)) {
      return a;
    }
    return GlassTextTheme(
      display: TextStyle.lerp(a.display, b.display, t)!,
      title: TextStyle.lerp(a.title, b.title, t)!,
      body: TextStyle.lerp(a.body, b.body, t)!,
      label: TextStyle.lerp(a.label, b.label, t)!,
      caption: TextStyle.lerp(a.caption, b.caption, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassTextTheme &&
        other.display == display &&
        other.title == title &&
        other.body == body &&
        other.label == label &&
        other.caption == caption;
  }

  @override
  int get hashCode => Object.hash(display, title, body, label, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption));
  }
}

/// The visual configuration shared by every widget in the glass kit.
///
/// Obtain the closest instance with [GlassTheme.of]. Use [GlassThemeData.light]
/// or [GlassThemeData.dark] as a starting point and adjust with [copyWith].
@immutable
class GlassThemeData with Diagnosticable {
  /// Creates a glass theme. Most apps should start from [GlassThemeData.light]
  /// or [GlassThemeData.dark] instead.
  const GlassThemeData({
    required this.brightness,
    required this.accentColor,
    required this.onAccentColor,
    required this.dangerColor,
    required this.foregroundColor,
    required this.secondaryForegroundColor,
    required this.surfaceColor,
    required this.elevatedSurfaceColor,
    required this.highlightColor,
    required this.borderColor,
    required this.shadowColor,
    required this.focusColor,
    required this.barrierColor,
    this.blurSigma = 18,
    this.elevatedBlurSigma = 32,
    this.borderWidth = 1,
    this.radiusSmall = 10,
    this.radiusMedium = 16,
    this.radiusLarge = 26,
    this.motionDuration = const Duration(milliseconds: 220),
    this.textTheme = const GlassTextTheme(),
  });

  /// Frosted white glass for light or colorful backdrops.
  factory GlassThemeData.light({
    Color accentColor = const Color(0xFF3D6BFF),
    GlassTextTheme textTheme = const GlassTextTheme(),
  }) {
    return GlassThemeData(
      brightness: Brightness.light,
      accentColor: accentColor,
      onAccentColor: const Color(0xFFFFFFFF),
      dangerColor: const Color(0xFFD93A42),
      foregroundColor: const Color(0xFF111827),
      secondaryForegroundColor: const Color(0xB3111827),
      surfaceColor: const Color(0x59FFFFFF),
      elevatedSurfaceColor: const Color(0xB8FFFFFF),
      highlightColor: const Color(0xB3FFFFFF),
      borderColor: const Color(0x8CFFFFFF),
      shadowColor: const Color(0x1F0B1230),
      focusColor: accentColor,
      barrierColor: const Color(0x330B1230),
      textTheme: textTheme,
    );
  }

  /// Smoky dark glass for dark or night-time backdrops.
  factory GlassThemeData.dark({
    Color accentColor = const Color(0xFF7FA6FF),
    GlassTextTheme textTheme = const GlassTextTheme(),
  }) {
    return GlassThemeData(
      brightness: Brightness.dark,
      accentColor: accentColor,
      onAccentColor: const Color(0xFF0B1020),
      dangerColor: const Color(0xFFFF7A80),
      foregroundColor: const Color(0xFFF5F7FF),
      secondaryForegroundColor: const Color(0xB3F5F7FF),
      surfaceColor: const Color(0x26FFFFFF),
      // Kept low so white text on a raised layer (a selected tab, a
      // toast) stays readable.
      elevatedSurfaceColor: const Color(0x38FFFFFF),
      highlightColor: const Color(0x52FFFFFF),
      borderColor: const Color(0x40FFFFFF),
      shadowColor: const Color(0x4D000000),
      focusColor: accentColor,
      barrierColor: const Color(0x66000000),
      textTheme: textTheme,
    );
  }

  /// Whether this is light glass (dark text) or dark glass (light text).
  final Brightness brightness;

  /// The color of selected, active and primary elements.
  final Color accentColor;

  /// Text and icon color drawn on top of [accentColor].
  final Color onAccentColor;

  /// The color used for destructive actions and errors.
  final Color dangerColor;

  /// Primary text and icon color.
  final Color foregroundColor;

  /// Text and icon color for less important content.
  final Color secondaryForegroundColor;

  /// The translucent fill of ordinary panels and controls.
  final Color surfaceColor;

  /// The fill of floating layers such as dialogs, menus and tooltips.
  final Color elevatedSurfaceColor;

  /// The sheen at the lit (top-left) edge of glass, used in fills and borders.
  final Color highlightColor;

  /// The thin border around glass surfaces.
  final Color borderColor;

  /// The color of soft drop shadows under floating glass.
  final Color shadowColor;

  /// The color of keyboard focus rings.
  final Color focusColor;

  /// The scrim drawn behind modal dialogs.
  final Color barrierColor;

  /// Backdrop blur strength for ordinary surfaces, in logical pixels.
  final double blurSigma;

  /// Backdrop blur strength for floating layers.
  final double elevatedBlurSigma;

  /// Width of the border around glass surfaces.
  final double borderWidth;

  /// Corner radius for small controls such as checkboxes and chips.
  final double radiusSmall;

  /// Corner radius for buttons, fields and list items.
  final double radiusMedium;

  /// Corner radius for panels, cards and dialogs.
  final double radiusLarge;

  /// Default duration of state-change animations.
  final Duration motionDuration;

  /// Text styles used by the kit.
  final GlassTextTheme textTheme;

  /// Whether [foregroundColor] is light, which is the case for dark glass.
  bool get isDark => brightness == Brightness.dark;

  /// A more opaque variant of this theme for users who ask for high contrast
  /// or reduced transparency.
  ///
  /// [GlassTheme.of] applies this automatically when
  /// [MediaQueryData.highContrast] is set.
  GlassThemeData toHighContrast() {
    final Color solid = isDark
        ? const Color(0xF2161A26)
        : const Color(0xF2FFFFFF);
    return copyWith(
      surfaceColor: solid,
      elevatedSurfaceColor: solid,
      borderColor: foregroundColor.withValues(alpha: 0.6),
      secondaryForegroundColor: foregroundColor,
      highlightColor: const Color(0x00FFFFFF),
      borderWidth: borderWidth < 1.5 ? 1.5 : borderWidth,
    );
  }

  /// Returns a copy of this theme with the given fields replaced.
  GlassThemeData copyWith({
    Brightness? brightness,
    Color? accentColor,
    Color? onAccentColor,
    Color? dangerColor,
    Color? foregroundColor,
    Color? secondaryForegroundColor,
    Color? surfaceColor,
    Color? elevatedSurfaceColor,
    Color? highlightColor,
    Color? borderColor,
    Color? shadowColor,
    Color? focusColor,
    Color? barrierColor,
    double? blurSigma,
    double? elevatedBlurSigma,
    double? borderWidth,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    Duration? motionDuration,
    GlassTextTheme? textTheme,
  }) {
    return GlassThemeData(
      brightness: brightness ?? this.brightness,
      accentColor: accentColor ?? this.accentColor,
      onAccentColor: onAccentColor ?? this.onAccentColor,
      dangerColor: dangerColor ?? this.dangerColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      secondaryForegroundColor:
          secondaryForegroundColor ?? this.secondaryForegroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      elevatedSurfaceColor: elevatedSurfaceColor ?? this.elevatedSurfaceColor,
      highlightColor: highlightColor ?? this.highlightColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      focusColor: focusColor ?? this.focusColor,
      barrierColor: barrierColor ?? this.barrierColor,
      blurSigma: blurSigma ?? this.blurSigma,
      elevatedBlurSigma: elevatedBlurSigma ?? this.elevatedBlurSigma,
      borderWidth: borderWidth ?? this.borderWidth,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      motionDuration: motionDuration ?? this.motionDuration,
      textTheme: textTheme ?? this.textTheme,
    );
  }

  /// Linearly interpolates between two glass themes, for animated theme
  /// changes such as switching between light and dark glass.
  static GlassThemeData lerp(GlassThemeData a, GlassThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    return GlassThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      accentColor: Color.lerp(a.accentColor, b.accentColor, t)!,
      onAccentColor: Color.lerp(a.onAccentColor, b.onAccentColor, t)!,
      dangerColor: Color.lerp(a.dangerColor, b.dangerColor, t)!,
      foregroundColor: Color.lerp(a.foregroundColor, b.foregroundColor, t)!,
      secondaryForegroundColor: Color.lerp(
        a.secondaryForegroundColor,
        b.secondaryForegroundColor,
        t,
      )!,
      surfaceColor: Color.lerp(a.surfaceColor, b.surfaceColor, t)!,
      elevatedSurfaceColor: Color.lerp(
        a.elevatedSurfaceColor,
        b.elevatedSurfaceColor,
        t,
      )!,
      highlightColor: Color.lerp(a.highlightColor, b.highlightColor, t)!,
      borderColor: Color.lerp(a.borderColor, b.borderColor, t)!,
      shadowColor: Color.lerp(a.shadowColor, b.shadowColor, t)!,
      focusColor: Color.lerp(a.focusColor, b.focusColor, t)!,
      barrierColor: Color.lerp(a.barrierColor, b.barrierColor, t)!,
      blurSigma: lerpDouble(a.blurSigma, b.blurSigma, t)!,
      elevatedBlurSigma: lerpDouble(
        a.elevatedBlurSigma,
        b.elevatedBlurSigma,
        t,
      )!,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      radiusSmall: lerpDouble(a.radiusSmall, b.radiusSmall, t)!,
      radiusMedium: lerpDouble(a.radiusMedium, b.radiusMedium, t)!,
      radiusLarge: lerpDouble(a.radiusLarge, b.radiusLarge, t)!,
      motionDuration: t < 0.5 ? a.motionDuration : b.motionDuration,
      textTheme: GlassTextTheme.lerp(a.textTheme, b.textTheme, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is GlassThemeData &&
        other.brightness == brightness &&
        other.accentColor == accentColor &&
        other.onAccentColor == onAccentColor &&
        other.dangerColor == dangerColor &&
        other.foregroundColor == foregroundColor &&
        other.secondaryForegroundColor == secondaryForegroundColor &&
        other.surfaceColor == surfaceColor &&
        other.elevatedSurfaceColor == elevatedSurfaceColor &&
        other.highlightColor == highlightColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.focusColor == focusColor &&
        other.barrierColor == barrierColor &&
        other.blurSigma == blurSigma &&
        other.elevatedBlurSigma == elevatedBlurSigma &&
        other.borderWidth == borderWidth &&
        other.radiusSmall == radiusSmall &&
        other.radiusMedium == radiusMedium &&
        other.radiusLarge == radiusLarge &&
        other.motionDuration == motionDuration &&
        other.textTheme == textTheme;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    brightness,
    accentColor,
    onAccentColor,
    dangerColor,
    foregroundColor,
    secondaryForegroundColor,
    surfaceColor,
    elevatedSurfaceColor,
    highlightColor,
    borderColor,
    shadowColor,
    focusColor,
    barrierColor,
    blurSigma,
    elevatedBlurSigma,
    borderWidth,
    radiusSmall,
    radiusMedium,
    radiusLarge,
    motionDuration,
    textTheme,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('accentColor', accentColor))
      ..add(ColorProperty('onAccentColor', onAccentColor))
      ..add(ColorProperty('dangerColor', dangerColor))
      ..add(ColorProperty('foregroundColor', foregroundColor))
      ..add(ColorProperty('secondaryForegroundColor', secondaryForegroundColor))
      ..add(ColorProperty('surfaceColor', surfaceColor))
      ..add(ColorProperty('elevatedSurfaceColor', elevatedSurfaceColor))
      ..add(ColorProperty('highlightColor', highlightColor))
      ..add(ColorProperty('borderColor', borderColor))
      ..add(ColorProperty('shadowColor', shadowColor))
      ..add(ColorProperty('focusColor', focusColor))
      ..add(ColorProperty('barrierColor', barrierColor))
      ..add(DoubleProperty('blurSigma', blurSigma))
      ..add(DoubleProperty('elevatedBlurSigma', elevatedBlurSigma))
      ..add(DoubleProperty('borderWidth', borderWidth))
      ..add(DoubleProperty('radiusSmall', radiusSmall))
      ..add(DoubleProperty('radiusMedium', radiusMedium))
      ..add(DoubleProperty('radiusLarge', radiusLarge))
      ..add(DiagnosticsProperty<Duration>('motionDuration', motionDuration))
      ..add(DiagnosticsProperty<GlassTextTheme>('textTheme', textTheme));
  }
}
