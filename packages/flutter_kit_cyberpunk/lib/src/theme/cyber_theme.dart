import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Design tokens for the Cyberpunk HUD kit.
///
/// Every widget in this package reads its colors, geometry and motion from the
/// nearest [CyberTheme] widget. Look the tokens up with [CyberTheme.of]. If no
/// [CyberTheme] is above a widget, [CyberThemeData.neon] is used so widgets
/// always render.
///
/// The kit depends only on `package:flutter/widgets.dart`, so it works in a
/// `WidgetsApp`, alongside `package:material_ui`, or with any other design
/// library.
@immutable
class CyberThemeData with Diagnosticable {
  /// Creates a set of HUD tokens. Prefer starting from [neon] or [acid] and calling [copyWith].
  const CyberThemeData({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.danger,
    required this.success,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.onPrimary,
    required this.gridLine,
    required this.cutSize,
    required this.borderWidth,
    required this.glowBlur,
    required this.glowOpacity,
    required this.fontFamily,
    required this.fontFamilyFallback,
    required this.motionDuration,
    required this.glitchInterval,
  });

  /// Cyan and magenta on a near-black blue field. The default palette.
  static const CyberThemeData neon = CyberThemeData(
    background: Color(0xFF05060B),
    surface: Color(0xFF0B0F1A),
    surfaceRaised: Color(0xFF121829),
    primary: Color(0xFF00F0FF),
    secondary: Color(0xFFFF2BD6),
    accent: Color(0xFFF7F43B),
    danger: Color(0xFFFF3B5C),
    success: Color(0xFF3BFF9A),
    onSurface: Color(0xFFE4F8FF),
    onSurfaceMuted: Color(0xFF7D93A8),
    onPrimary: Color(0xFF020308),
    gridLine: Color(0x2200F0FF),
    cutSize: 12,
    borderWidth: 1.5,
    glowBlur: 10,
    glowOpacity: 0.55,
    fontFamily: bundledFontFamily,
    fontFamilyFallback: _monoFallback,
    motionDuration: Duration(milliseconds: 180),
    glitchInterval: Duration(milliseconds: 3200),
  );

  /// Acid green and amber on a warm black field. An alternate palette that
  /// shows the kit is fully token driven.
  static const CyberThemeData acid = CyberThemeData(
    background: Color(0xFF070806),
    surface: Color(0xFF0F120C),
    surfaceRaised: Color(0xFF181D12),
    primary: Color(0xFFB6FF1A),
    secondary: Color(0xFFFF9F1C),
    accent: Color(0xFF26F7FF),
    danger: Color(0xFFFF4040),
    success: Color(0xFFB6FF1A),
    onSurface: Color(0xFFF1FFE0),
    onSurfaceMuted: Color(0xFF8C9A78),
    onPrimary: Color(0xFF070806),
    gridLine: Color(0x22B6FF1A),
    cutSize: 10,
    borderWidth: 1.5,
    glowBlur: 8,
    glowOpacity: 0.5,
    fontFamily: bundledFontFamily,
    fontFamilyFallback: _monoFallback,
    motionDuration: Duration(milliseconds: 180),
    glitchInterval: Duration(milliseconds: 2800),
  );

  /// The bundled squared display family (Chakra Petch, SIL Open Font
  /// License), used for all text by default.
  static const String bundledFontFamily =
      'packages/flutter_kit_cyberpunk/ChakraPetch';

  /// The bundled monospace family (Share Tech Mono, SIL Open Font License),
  /// used for code and numbers.
  static const String bundledMonoFontFamily =
      'packages/flutter_kit_cyberpunk/ShareTechMono';

  static const List<String> _monoFallback = <String>[
    'JetBrains Mono',
    'Fira Code',
    'Menlo',
    'Consolas',
    'Roboto Mono',
    'monospace',
  ];

  /// Deepest backdrop color, used behind panels.
  final Color background;

  /// Default fill of panels, fields and controls.
  final Color surface;

  /// Fill of elevated elements such as dialogs and menus.
  final Color surfaceRaised;

  /// Main neon color: borders, active states, focus.
  final Color primary;

  /// Second neon color, used for emphasis and glitch offsets.
  final Color secondary;

  /// Warning or highlight color.
  final Color accent;

  /// Destructive and error color.
  final Color danger;

  /// Positive status color.
  final Color success;

  /// Body text on [surface].
  final Color onSurface;

  /// Secondary text and disabled outlines.
  final Color onSurfaceMuted;

  /// Text drawn on top of a [primary] fill.
  final Color onPrimary;

  /// Faint lines for backdrops, dividers and tick marks.
  final Color gridLine;

  /// Size of the chamfered (cut) corner, in logical pixels.
  final double cutSize;

  /// Stroke width of outlines.
  final double borderWidth;

  /// Blur radius of the neon glow. Set to 0 to disable glow.
  final double glowBlur;

  /// Opacity of the neon glow, from 0 to 1.
  final double glowOpacity;

  /// The font family. Defaults to the bundled [bundledFontFamily]; `null`
  /// uses [fontFamilyFallback] only.
  final String? fontFamily;

  /// Fallback families tried in order. Monospace faces suit the HUD look.
  final List<String> fontFamilyFallback;

  /// Base duration for state transitions.
  final Duration motionDuration;

  /// Average time between glitch bursts in `CyberGlitchText`.
  final Duration glitchInterval;

  /// Shared text style for HUD labels: uppercase-friendly, tracked out.
  TextStyle labelStyle({double size = 13, Color? color, FontWeight? weight}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: size,
      letterSpacing: size * 0.12,
      fontWeight: weight ?? FontWeight.w600,
      color: color ?? onSurface,
      height: 1.2,
    );
  }

  /// Glow shadows for [color]. Empty when glow is disabled.
  List<BoxShadow> glow(Color color, {double strength = 1}) {
    if (glowBlur <= 0 || glowOpacity <= 0 || strength <= 0) {
      return const <BoxShadow>[];
    }
    return <BoxShadow>[
      BoxShadow(
        color: color.withValues(alpha: glowOpacity * strength.clamp(0, 1)),
        blurRadius: glowBlur * strength,
      ),
    ];
  }

  /// Returns a copy with the given fields replaced.
  CyberThemeData copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? danger,
    Color? success,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? onPrimary,
    Color? gridLine,
    double? cutSize,
    double? borderWidth,
    double? glowBlur,
    double? glowOpacity,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    Duration? motionDuration,
    Duration? glitchInterval,
  }) {
    return CyberThemeData(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      onPrimary: onPrimary ?? this.onPrimary,
      gridLine: gridLine ?? this.gridLine,
      cutSize: cutSize ?? this.cutSize,
      borderWidth: borderWidth ?? this.borderWidth,
      glowBlur: glowBlur ?? this.glowBlur,
      glowOpacity: glowOpacity ?? this.glowOpacity,
      fontFamily: fontFamily ?? this.fontFamily,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      motionDuration: motionDuration ?? this.motionDuration,
      glitchInterval: glitchInterval ?? this.glitchInterval,
    );
  }

  /// Linearly interpolates between two token sets, for animated theme
  /// changes.
  static CyberThemeData lerp(CyberThemeData a, CyberThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    return a._lerpTo(b, t);
  }

  CyberThemeData _lerpTo(CyberThemeData other, double t) {
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    return CyberThemeData(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      primary: c(primary, other.primary),
      secondary: c(secondary, other.secondary),
      accent: c(accent, other.accent),
      danger: c(danger, other.danger),
      success: c(success, other.success),
      onSurface: c(onSurface, other.onSurface),
      onSurfaceMuted: c(onSurfaceMuted, other.onSurfaceMuted),
      onPrimary: c(onPrimary, other.onPrimary),
      gridLine: c(gridLine, other.gridLine),
      cutSize: d(cutSize, other.cutSize),
      borderWidth: d(borderWidth, other.borderWidth),
      glowBlur: d(glowBlur, other.glowBlur),
      glowOpacity: d(glowOpacity, other.glowOpacity),
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
      fontFamilyFallback: t < 0.5
          ? fontFamilyFallback
          : other.fontFamilyFallback,
      motionDuration: t < 0.5 ? motionDuration : other.motionDuration,
      glitchInterval: t < 0.5 ? glitchInterval : other.glitchInterval,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberThemeData &&
      other.background == background &&
      other.surface == surface &&
      other.surfaceRaised == surfaceRaised &&
      other.primary == primary &&
      other.secondary == secondary &&
      other.accent == accent &&
      other.danger == danger &&
      other.success == success &&
      other.onSurface == onSurface &&
      other.onSurfaceMuted == onSurfaceMuted &&
      other.onPrimary == onPrimary &&
      other.gridLine == gridLine &&
      other.cutSize == cutSize &&
      other.borderWidth == borderWidth &&
      other.glowBlur == glowBlur &&
      other.glowOpacity == glowOpacity &&
      other.fontFamily == fontFamily &&
      other.motionDuration == motionDuration &&
      other.glitchInterval == glitchInterval &&
      listEquals(other.fontFamilyFallback, fontFamilyFallback);

  @override
  int get hashCode => Object.hashAll(<Object?>[
    background,
    surface,
    surfaceRaised,
    primary,
    secondary,
    accent,
    danger,
    success,
    onSurface,
    onSurfaceMuted,
    onPrimary,
    gridLine,
    cutSize,
    borderWidth,
    glowBlur,
    glowOpacity,
    fontFamily,
    motionDuration,
    glitchInterval,
    Object.hashAll(fontFamilyFallback),
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('surfaceRaised', surfaceRaised))
      ..add(ColorProperty('primary', primary))
      ..add(ColorProperty('secondary', secondary))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('onSurface', onSurface))
      ..add(ColorProperty('onSurfaceMuted', onSurfaceMuted))
      ..add(ColorProperty('onPrimary', onPrimary))
      ..add(ColorProperty('gridLine', gridLine))
      ..add(DoubleProperty('cutSize', cutSize))
      ..add(DoubleProperty('borderWidth', borderWidth))
      ..add(DoubleProperty('glowBlur', glowBlur))
      ..add(DoubleProperty('glowOpacity', glowOpacity))
      ..add(StringProperty('fontFamily', fontFamily))
      ..add(DiagnosticsProperty<Duration>('motionDuration', motionDuration))
      ..add(DiagnosticsProperty<Duration>('glitchInterval', glitchInterval));
  }
}

/// Provides [CyberThemeData] to descendant kit widgets.
///
/// ```dart
/// CyberTheme(
///   data: CyberThemeData.neon,
///   child: MyHud(),
/// )
/// ```
class CyberTheme extends InheritedTheme {
  /// Places [data] above [child].
  const CyberTheme({super.key, required this.data, required super.child});

  /// The tokens for this subtree.
  final CyberThemeData data;

  /// The nearest [CyberThemeData], or [CyberThemeData.neon] if there is none.
  static CyberThemeData of(BuildContext context) =>
      maybeOf(context) ?? CyberThemeData.neon;

  /// The nearest [CyberThemeData], or null.
  static CyberThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberTheme>()?.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      CyberTheme(data: data, child: child);

  @override
  bool updateShouldNotify(CyberTheme oldWidget) => data != oldWidget.data;
}

/// Semantic color role for kit widgets that come in several tones.
enum CyberTone {
  /// Uses [CyberThemeData.primary].
  primary,

  /// Uses [CyberThemeData.secondary].
  secondary,

  /// Uses [CyberThemeData.accent].
  accent,

  /// Uses [CyberThemeData.danger].
  danger,

  /// Uses [CyberThemeData.success].
  success;

  /// Resolves this tone to a color from [theme].
  Color resolve(CyberThemeData theme) => switch (this) {
    CyberTone.primary => theme.primary,
    CyberTone.secondary => theme.secondary,
    CyberTone.accent => theme.accent,
    CyberTone.danger => theme.danger,
    CyberTone.success => theme.success,
  };
}
