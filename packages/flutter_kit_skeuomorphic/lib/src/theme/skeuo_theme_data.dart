import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The visual tokens used by every widget in the skeuomorphic kit.
///
/// Widgets never hard-code colors or sizes; they read them from the nearest
/// [SkeuoThemeData] (see `SkeuoTheme.of`). Two presets ship with the kit:
/// [SkeuoThemeData.saddle] (tan leather, cream paper, brass) and
/// [SkeuoThemeData.ebony] (dark leather, grey paper, chrome). Use [copyWith]
/// to derive your own.
@immutable
class SkeuoThemeData with Diagnosticable {
  /// Creates a theme from explicit tokens. Prefer starting from a preset and
  /// calling [copyWith].
  const SkeuoThemeData({
    required this.brightness,
    required this.desk,
    required this.leather,
    required this.leatherShade,
    required this.stitch,
    required this.paper,
    required this.paperShade,
    required this.paperRule,
    required this.paperMargin,
    required this.ink,
    required this.inkMuted,
    required this.engraving,
    required this.metalLight,
    required this.metalDark,
    required this.brassLight,
    required this.brassDark,
    required this.lampOn,
    required this.lampOff,
    required this.liquid,
    required this.highlighter,
    required this.focus,
    required this.shadow,
    required this.sheen,
    this.radius = 10,
    this.stitchInset = 6,
    this.stitchLength = 6,
    this.stitchGap = 4,
    this.stitchWidth = 1.6,
    this.grainDensity = 1,
    this.textureSeed = 7,
    this.titleStyle = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    ),
    this.bodyStyle = const TextStyle(fontSize: 15, height: 1.35),
    this.labelStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    ),
    this.captionStyle = const TextStyle(fontSize: 12, letterSpacing: 0.3),
  });

  /// Tan saddle leather, cream paper and brass fittings.
  const SkeuoThemeData.saddle()
    : this(
        brightness: Brightness.light,
        desk: const Color(0xFF3B2A1E),
        leather: const Color(0xFF9A5B32),
        leatherShade: const Color(0xFF5E3219),
        stitch: const Color(0xFFF1DDB0),
        paper: const Color(0xFFF7F0DE),
        paperShade: const Color(0xFFE3D6B6),
        paperRule: const Color(0xFF9FB8CF),
        paperMargin: const Color(0xFFD9817A),
        ink: const Color(0xFF26324A),
        inkMuted: const Color(0xFF6F7280),
        engraving: const Color(0xFFF6E7C8),
        metalLight: const Color(0xFFF2F2EE),
        metalDark: const Color(0xFF8C8C88),
        brassLight: const Color(0xFFF4D98C),
        brassDark: const Color(0xFF9C7425),
        lampOn: const Color(0xFF7CFF6B),
        lampOff: const Color(0xFF2E4A2A),
        liquid: const Color(0xFFD0432B),
        highlighter: const Color(0x66FFE14D),
        focus: const Color(0xFF4FA3FF),
        shadow: const Color(0xFF140B05),
        sheen: const Color(0xFFFFFFFF),
      );

  /// Near-black ebony leather, cool grey paper and chrome fittings.
  const SkeuoThemeData.ebony()
    : this(
        brightness: Brightness.dark,
        desk: const Color(0xFF121418),
        leather: const Color(0xFF2C2A2E),
        leatherShade: const Color(0xFF141316),
        stitch: const Color(0xFFC9A45C),
        paper: const Color(0xFFE6E4DE),
        paperShade: const Color(0xFFC4C1B8),
        paperRule: const Color(0xFF8FA2B4),
        paperMargin: const Color(0xFFB86B6B),
        ink: const Color(0xFF1C2230),
        inkMuted: const Color(0xFF5D6170),
        engraving: const Color(0xFFD9D2C3),
        metalLight: const Color(0xFFE9EDF2),
        metalDark: const Color(0xFF6B7380),
        // Blued steel rather than a second chrome, so the default button
        // stands apart from the plain chrome ones.
        brassLight: const Color(0xFFD3E4F7),
        brassDark: const Color(0xFF5C82B0),
        lampOn: const Color(0xFFFFB13B),
        lampOff: const Color(0xFF4A3414),
        liquid: const Color(0xFF3BA6D9),
        highlighter: const Color(0x5578D6FF),
        focus: const Color(0xFFFFC857),
        shadow: const Color(0xFF000000),
        sheen: const Color(0xFFFFFFFF),
      );

  /// Whether the overall look is light or dark (affects text on the desk).
  final Brightness brightness;

  /// Background behind panels, like a wooden desk top.
  final Color desk;

  /// Base leather color.
  final Color leather;

  /// Darker leather used for edges, grain and pressed states.
  final Color leatherShade;

  /// Thread color for stitched seams.
  final Color stitch;

  /// Paper base color.
  final Color paper;

  /// Paper shade used for fibers and recesses.
  final Color paperShade;

  /// Ruled-line color on lined paper.
  final Color paperRule;

  /// Margin-line color on lined paper.
  final Color paperMargin;

  /// Primary ink color for text on paper.
  final Color ink;

  /// Secondary ink color for captions and disabled text.
  final Color inkMuted;

  /// Color of text embossed or debossed into leather.
  final Color engraving;

  /// Highlight of brushed metal.
  final Color metalLight;

  /// Shadow of brushed metal.
  final Color metalDark;

  /// Highlight of brass fittings (knobs, bezels, scrollbar thumbs).
  final Color brassLight;

  /// Shadow of brass fittings.
  final Color brassDark;

  /// Lit indicator lamp color.
  final Color lampOn;

  /// Unlit indicator lamp color.
  final Color lampOff;

  /// Liquid in the glass progress tube.
  final Color liquid;

  /// Translucent marker used for selected list rows.
  final Color highlighter;

  /// Keyboard focus ring color.
  final Color focus;

  /// Color of drop and inner shadows.
  final Color shadow;

  /// Color of specular highlights.
  final Color sheen;

  /// Corner radius of panels and controls.
  final double radius;

  /// Distance of the stitch line from a panel edge.
  final double stitchInset;

  /// Length of each stitch.
  final double stitchLength;

  /// Gap between stitches.
  final double stitchGap;

  /// Thread thickness.
  final double stitchWidth;

  /// Multiplier for the amount of leather and paper grain (0 disables it).
  final double grainDensity;

  /// Seed for procedural textures, so grain is stable between frames.
  final int textureSeed;

  /// Style for dialog titles and headings.
  final TextStyle titleStyle;

  /// Style for body text and input text.
  final TextStyle bodyStyle;

  /// Style for engraved labels on buttons and tabs.
  final TextStyle labelStyle;

  /// Style for captions and secondary text.
  final TextStyle captionStyle;

  /// Returns a copy with the given fields replaced.
  SkeuoThemeData copyWith({
    Brightness? brightness,
    Color? desk,
    Color? leather,
    Color? leatherShade,
    Color? stitch,
    Color? paper,
    Color? paperShade,
    Color? paperRule,
    Color? paperMargin,
    Color? ink,
    Color? inkMuted,
    Color? engraving,
    Color? metalLight,
    Color? metalDark,
    Color? brassLight,
    Color? brassDark,
    Color? lampOn,
    Color? lampOff,
    Color? liquid,
    Color? highlighter,
    Color? focus,
    Color? shadow,
    Color? sheen,
    double? radius,
    double? stitchInset,
    double? stitchLength,
    double? stitchGap,
    double? stitchWidth,
    double? grainDensity,
    int? textureSeed,
    TextStyle? titleStyle,
    TextStyle? bodyStyle,
    TextStyle? labelStyle,
    TextStyle? captionStyle,
  }) {
    return SkeuoThemeData(
      brightness: brightness ?? this.brightness,
      desk: desk ?? this.desk,
      leather: leather ?? this.leather,
      leatherShade: leatherShade ?? this.leatherShade,
      stitch: stitch ?? this.stitch,
      paper: paper ?? this.paper,
      paperShade: paperShade ?? this.paperShade,
      paperRule: paperRule ?? this.paperRule,
      paperMargin: paperMargin ?? this.paperMargin,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      engraving: engraving ?? this.engraving,
      metalLight: metalLight ?? this.metalLight,
      metalDark: metalDark ?? this.metalDark,
      brassLight: brassLight ?? this.brassLight,
      brassDark: brassDark ?? this.brassDark,
      lampOn: lampOn ?? this.lampOn,
      lampOff: lampOff ?? this.lampOff,
      liquid: liquid ?? this.liquid,
      highlighter: highlighter ?? this.highlighter,
      focus: focus ?? this.focus,
      shadow: shadow ?? this.shadow,
      sheen: sheen ?? this.sheen,
      radius: radius ?? this.radius,
      stitchInset: stitchInset ?? this.stitchInset,
      stitchLength: stitchLength ?? this.stitchLength,
      stitchGap: stitchGap ?? this.stitchGap,
      stitchWidth: stitchWidth ?? this.stitchWidth,
      grainDensity: grainDensity ?? this.grainDensity,
      textureSeed: textureSeed ?? this.textureSeed,
      titleStyle: titleStyle ?? this.titleStyle,
      bodyStyle: bodyStyle ?? this.bodyStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      captionStyle: captionStyle ?? this.captionStyle,
    );
  }

  /// Linearly interpolates between two themes, used by `AnimatedSkeuoTheme`.
  static SkeuoThemeData lerp(SkeuoThemeData a, SkeuoThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    double d(double x, double y) => lerpDouble(x, y, t)!;
    return SkeuoThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      desk: c(a.desk, b.desk),
      leather: c(a.leather, b.leather),
      leatherShade: c(a.leatherShade, b.leatherShade),
      stitch: c(a.stitch, b.stitch),
      paper: c(a.paper, b.paper),
      paperShade: c(a.paperShade, b.paperShade),
      paperRule: c(a.paperRule, b.paperRule),
      paperMargin: c(a.paperMargin, b.paperMargin),
      ink: c(a.ink, b.ink),
      inkMuted: c(a.inkMuted, b.inkMuted),
      engraving: c(a.engraving, b.engraving),
      metalLight: c(a.metalLight, b.metalLight),
      metalDark: c(a.metalDark, b.metalDark),
      brassLight: c(a.brassLight, b.brassLight),
      brassDark: c(a.brassDark, b.brassDark),
      lampOn: c(a.lampOn, b.lampOn),
      lampOff: c(a.lampOff, b.lampOff),
      liquid: c(a.liquid, b.liquid),
      highlighter: c(a.highlighter, b.highlighter),
      focus: c(a.focus, b.focus),
      shadow: c(a.shadow, b.shadow),
      sheen: c(a.sheen, b.sheen),
      radius: d(a.radius, b.radius),
      stitchInset: d(a.stitchInset, b.stitchInset),
      stitchLength: d(a.stitchLength, b.stitchLength),
      stitchGap: d(a.stitchGap, b.stitchGap),
      stitchWidth: d(a.stitchWidth, b.stitchWidth),
      grainDensity: d(a.grainDensity, b.grainDensity),
      textureSeed: t < 0.5 ? a.textureSeed : b.textureSeed,
      titleStyle: TextStyle.lerp(a.titleStyle, b.titleStyle, t)!,
      bodyStyle: TextStyle.lerp(a.bodyStyle, b.bodyStyle, t)!,
      labelStyle: TextStyle.lerp(a.labelStyle, b.labelStyle, t)!,
      captionStyle: TextStyle.lerp(a.captionStyle, b.captionStyle, t)!,
    );
  }

  List<Object?> get _props => <Object?>[
    brightness,
    desk,
    leather,
    leatherShade,
    stitch,
    paper,
    paperShade,
    paperRule,
    paperMargin,
    ink,
    inkMuted,
    engraving,
    metalLight,
    metalDark,
    brassLight,
    brassDark,
    lampOn,
    lampOff,
    liquid,
    highlighter,
    focus,
    shadow,
    sheen,
    radius,
    stitchInset,
    stitchLength,
    stitchGap,
    stitchWidth,
    grainDensity,
    textureSeed,
    titleStyle,
    bodyStyle,
    labelStyle,
    captionStyle,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SkeuoThemeData && listEquals(other._props, _props);
  }

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const SkeuoThemeData fallback = SkeuoThemeData.saddle();
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('leather', leather, defaultValue: fallback.leather))
      ..add(ColorProperty('paper', paper, defaultValue: fallback.paper))
      ..add(ColorProperty('ink', ink, defaultValue: fallback.ink))
      ..add(DoubleProperty('radius', radius, defaultValue: fallback.radius))
      ..add(IntProperty('textureSeed', textureSeed));
  }
}
