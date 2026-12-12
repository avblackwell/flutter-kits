/// @docImport '../effects/crt_screen.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The line style used when drawing box borders and dividers.
///
/// These mimic the box-drawing character sets found in text-mode UIs, but are
/// painted with vector lines so they line up at any size and never depend on
/// the glyph coverage of the user's monospace font.
enum TerminalBorderStyle {
  /// A single thin line.
  single,

  /// Two parallel thin lines.
  double,

  /// A single thick line.
  heavy,

  /// A single thin line with rounded corners.
  rounded,
}

/// Built-in phosphor colour presets.
enum TerminalPhosphor {
  /// Classic green phosphor.
  green,

  /// Warm amber phosphor.
  amber,

  /// Cool white phosphor.
  white,
}

/// Visual configuration for every widget in this kit.
///
/// Provide it to a subtree with [TerminalTheme], read it with
/// [TerminalTheme.of]. All colours, type, spacing and effect strengths come
/// from here so nothing in the widgets is hard-coded.
@immutable
class TerminalThemeData with Diagnosticable {
  /// Creates a theme from explicit values.
  const TerminalThemeData({
    required this.foreground,
    required this.dim,
    required this.background,
    required this.accent,
    required this.error,
    this.textStyle = defaultTextStyle,
    this.glowRadius = 5,
    this.glowOpacity = 0.4,
    this.scanlineOpacity = 0.12,
    this.scanlineSpacing = 3,
    this.vignetteStrength = 0.35,
    this.flicker = true,
    this.borderStyle = TerminalBorderStyle.single,
    this.borderWidth = 1.5,
    this.spacing = 8,
    this.cursorBlinkInterval = const Duration(milliseconds: 530),
  });

  /// Creates a theme from one of the built-in [TerminalPhosphor] presets.
  factory TerminalThemeData.phosphor(TerminalPhosphor phosphor) {
    return switch (phosphor) {
      TerminalPhosphor.green => const TerminalThemeData(
        foreground: Color(0xFF41FF7A),
        dim: Color(0xFF33C463),
        background: Color(0xFF040B06),
        accent: Color(0xFFB8FFCB),
        error: Color(0xFFFF6B5E),
      ),
      TerminalPhosphor.amber => const TerminalThemeData(
        foreground: Color(0xFFFFB000),
        dim: Color(0xFFCC8A00),
        background: Color(0xFF0D0700),
        accent: Color(0xFFFFE0A0),
        error: Color(0xFFFF5F4A),
      ),
      TerminalPhosphor.white => const TerminalThemeData(
        foreground: Color(0xFFE4F1FF),
        dim: Color(0xFFA8B8CA),
        background: Color(0xFF080A0E),
        accent: Color(0xFFFFFFFF),
        error: Color(0xFFFF7A7A),
      ),
    };
  }

  /// The default green-phosphor theme.
  factory TerminalThemeData.fallback() =>
      TerminalThemeData.phosphor(TerminalPhosphor.green);

  /// The bundled monospace family (IBM Plex Mono, SIL Open Font License).
  static const String bundledFontFamily =
      'packages/flutter_kit_terminal/IBMPlexMono';

  /// Default monospace text style: the bundled IBM Plex Mono, so the kit looks
  /// the same on every platform, including the web. The fallbacks only cover
  /// glyphs it lacks.
  static const TextStyle defaultTextStyle = TextStyle(
    fontFamily: bundledFontFamily,
    fontFamilyFallback: <String>[
      'Cascadia Mono',
      'Consolas',
      'Menlo',
      'SF Mono',
      'DejaVu Sans Mono',
      'Liberation Mono',
      'Courier New',
    ],
    fontSize: 15,
    height: 1.35,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w500,
  );

  /// The main phosphor colour used for text and lines.
  final Color foreground;

  /// A dimmer phosphor for secondary text, hints and disabled controls.
  final Color dim;

  /// The screen colour.
  final Color background;

  /// A brighter highlight colour for emphasis.
  final Color accent;

  /// Colour used for errors and destructive actions.
  final Color error;

  /// Base text style. Colour and glow are applied on top of it.
  final TextStyle textStyle;

  /// Blur radius of the phosphor glow on text and lines. Zero disables it.
  final double glowRadius;

  /// Opacity of the phosphor glow.
  final double glowOpacity;

  /// Darkness of the scanline overlay, from 0 (off) to 1.
  final double scanlineOpacity;

  /// Distance in logical pixels between scanlines.
  final double scanlineSpacing;

  /// Strength of the darkened screen edges, from 0 (off) to 1.
  final double vignetteStrength;

  /// Whether [CrtScreen] adds a subtle brightness flicker and refresh band.
  ///
  /// It is always disabled when the platform asks to reduce motion.
  final bool flicker;

  /// Default line style for boxes and dividers.
  final TerminalBorderStyle borderStyle;

  /// Stroke width of box borders.
  final double borderWidth;

  /// Base spacing unit in logical pixels.
  final double spacing;

  /// How long the cursor stays on (and off) when blinking.
  final Duration cursorBlinkInterval;

  /// The base text style with [foreground] colour and glow applied.
  TextStyle get baseTextStyle =>
      textStyle.copyWith(color: foreground, shadows: glowShadows(foreground));

  /// Height in logical pixels of one line of [textStyle].
  double get lineHeight =>
      (textStyle.fontSize ?? 15) * (textStyle.height ?? 1.2);

  /// Approximate width of one character cell of [textStyle].
  double get cellWidth => (textStyle.fontSize ?? 15) * 0.6;

  /// Returns [textStyle] in [color] with a matching phosphor glow.
  TextStyle styleFor(Color color) =>
      textStyle.copyWith(color: color, shadows: glowShadows(color));

  /// Text shadows that make text in [color] look like glowing phosphor.
  List<Shadow> glowShadows(Color color) {
    if (glowRadius <= 0 || glowOpacity <= 0) return const <Shadow>[];
    return <Shadow>[
      Shadow(
        color: color.withValues(alpha: glowOpacity * color.a),
        blurRadius: glowRadius,
      ),
    ];
  }

  /// Creates a copy with the given fields replaced.
  TerminalThemeData copyWith({
    Color? foreground,
    Color? dim,
    Color? background,
    Color? accent,
    Color? error,
    TextStyle? textStyle,
    double? glowRadius,
    double? glowOpacity,
    double? scanlineOpacity,
    double? scanlineSpacing,
    double? vignetteStrength,
    bool? flicker,
    TerminalBorderStyle? borderStyle,
    double? borderWidth,
    double? spacing,
    Duration? cursorBlinkInterval,
  }) {
    return TerminalThemeData(
      foreground: foreground ?? this.foreground,
      dim: dim ?? this.dim,
      background: background ?? this.background,
      accent: accent ?? this.accent,
      error: error ?? this.error,
      textStyle: textStyle ?? this.textStyle,
      glowRadius: glowRadius ?? this.glowRadius,
      glowOpacity: glowOpacity ?? this.glowOpacity,
      scanlineOpacity: scanlineOpacity ?? this.scanlineOpacity,
      scanlineSpacing: scanlineSpacing ?? this.scanlineSpacing,
      vignetteStrength: vignetteStrength ?? this.vignetteStrength,
      flicker: flicker ?? this.flicker,
      borderStyle: borderStyle ?? this.borderStyle,
      borderWidth: borderWidth ?? this.borderWidth,
      spacing: spacing ?? this.spacing,
      cursorBlinkInterval: cursorBlinkInterval ?? this.cursorBlinkInterval,
    );
  }

  /// Linearly interpolates between two themes, for animated theme changes.
  static TerminalThemeData lerp(
    TerminalThemeData a,
    TerminalThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return TerminalThemeData(
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      dim: Color.lerp(a.dim, b.dim, t)!,
      background: Color.lerp(a.background, b.background, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      error: Color.lerp(a.error, b.error, t)!,
      textStyle: TextStyle.lerp(a.textStyle, b.textStyle, t)!,
      glowRadius: lerpDouble(a.glowRadius, b.glowRadius, t)!,
      glowOpacity: lerpDouble(a.glowOpacity, b.glowOpacity, t)!,
      scanlineOpacity: lerpDouble(a.scanlineOpacity, b.scanlineOpacity, t)!,
      scanlineSpacing: lerpDouble(a.scanlineSpacing, b.scanlineSpacing, t)!,
      vignetteStrength: lerpDouble(a.vignetteStrength, b.vignetteStrength, t)!,
      flicker: t < 0.5 ? a.flicker : b.flicker,
      borderStyle: t < 0.5 ? a.borderStyle : b.borderStyle,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      spacing: lerpDouble(a.spacing, b.spacing, t)!,
      cursorBlinkInterval: t < 0.5
          ? a.cursorBlinkInterval
          : b.cursorBlinkInterval,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TerminalThemeData &&
        other.foreground == foreground &&
        other.dim == dim &&
        other.background == background &&
        other.accent == accent &&
        other.error == error &&
        other.textStyle == textStyle &&
        other.glowRadius == glowRadius &&
        other.glowOpacity == glowOpacity &&
        other.scanlineOpacity == scanlineOpacity &&
        other.scanlineSpacing == scanlineSpacing &&
        other.vignetteStrength == vignetteStrength &&
        other.flicker == flicker &&
        other.borderStyle == borderStyle &&
        other.borderWidth == borderWidth &&
        other.spacing == spacing &&
        other.cursorBlinkInterval == cursorBlinkInterval;
  }

  @override
  int get hashCode => Object.hash(
    foreground,
    dim,
    background,
    accent,
    error,
    textStyle,
    glowRadius,
    glowOpacity,
    scanlineOpacity,
    scanlineSpacing,
    vignetteStrength,
    flicker,
    borderStyle,
    borderWidth,
    spacing,
    cursorBlinkInterval,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('dim', dim))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('error', error))
      ..add(DiagnosticsProperty<TextStyle>('textStyle', textStyle))
      ..add(DoubleProperty('glowRadius', glowRadius))
      ..add(DoubleProperty('scanlineOpacity', scanlineOpacity))
      ..add(EnumProperty<TerminalBorderStyle>('borderStyle', borderStyle))
      ..add(FlagProperty('flicker', value: flicker, ifTrue: 'flicker'));
  }
}

/// Makes a [TerminalThemeData] available to descendant widgets.
///
/// Works under any app shell (`WidgetsApp`, `MaterialApp`, `CupertinoApp`)
/// because it only depends on the widgets layer. It also sets a
/// [DefaultTextStyle] so plain [Text] picks up the phosphor style.
class TerminalTheme extends InheritedTheme {
  /// Creates a terminal theme scope.
  TerminalTheme({super.key, required this.data, required Widget child})
    : super(
        child: DefaultTextStyle.merge(style: data.baseTextStyle, child: child),
      );

  const TerminalTheme._raw({required this.data, required super.child});

  /// The theme for this subtree.
  final TerminalThemeData data;

  /// The closest theme, or [TerminalThemeData.fallback] if there is none.
  static TerminalThemeData of(BuildContext context) {
    final TerminalTheme? theme = context
        .dependOnInheritedWidgetOfExactType<TerminalTheme>();
    return theme?.data ?? _fallback;
  }

  /// The closest theme, or null.
  static TerminalThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TerminalTheme>()?.data;

  static final TerminalThemeData _fallback = TerminalThemeData.fallback();

  @override
  Widget wrap(BuildContext context, Widget child) =>
      TerminalTheme._raw(data: data, child: child);

  @override
  bool updateShouldNotify(TerminalTheme oldWidget) => data != oldWidget.data;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<TerminalThemeData>('data', data));
  }
}

/// Animates changes to [TerminalTheme] (for example switching phosphor).
class AnimatedTerminalTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated theme scope.
  const AnimatedTerminalTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = const Duration(milliseconds: 250),
    super.curve,
    super.onEnd,
  });

  /// The target theme.
  final TerminalThemeData data;

  /// The subtree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedTerminalTheme> createState() =>
      _AnimatedTerminalThemeState();
}

class _TerminalThemeDataTween extends Tween<TerminalThemeData> {
  _TerminalThemeDataTween({super.begin});

  @override
  TerminalThemeData lerp(double t) => TerminalThemeData.lerp(begin!, end!, t);
}

class _AnimatedTerminalThemeState
    extends AnimatedWidgetBaseState<AnimatedTerminalTheme> {
  _TerminalThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) =>
          _TerminalThemeDataTween(begin: value as TerminalThemeData),
    ) as _TerminalThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      TerminalTheme(data: _data!.evaluate(animation), child: widget.child);
}
