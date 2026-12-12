import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/metrics.dart';

/// The semantic color roles every kit fills in.
///
/// Names follow the common "background / foreground" token pairs, so a color
/// and the text drawn on it always travel together. Skins may use extra,
/// kit-specific colors of their own (a bevel highlight, a glow) on top.
@immutable
class KitColors with Diagnosticable {
  /// Creates a palette.
  const KitColors({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.selection,
  });

  /// Page background.
  final Color background;

  /// Default text on [background].
  final Color foreground;

  /// Card and panel fill.
  final Color card;

  /// Text on [card].
  final Color cardForeground;

  /// Fill of floating panels (popovers, menus, dialogs).
  final Color popover;

  /// Text on [popover].
  final Color popoverForeground;

  /// The brand or call-to-action color.
  final Color primary;

  /// Text on [primary].
  final Color primaryForeground;

  /// Low-emphasis fill.
  final Color secondary;

  /// Text on [secondary].
  final Color secondaryForeground;

  /// Subtle fill for tracks, skeletons and disabled areas.
  final Color muted;

  /// Secondary text, descriptions and placeholders.
  final Color mutedForeground;

  /// Hover and highlight fill.
  final Color accent;

  /// Text on [accent].
  final Color accentForeground;

  /// Errors and dangerous actions.
  final Color destructive;

  /// Text on [destructive].
  final Color destructiveForeground;

  /// Borders and separators.
  final Color border;

  /// Borders of inputs.
  final Color input;

  /// Focus indication.
  final Color ring;

  /// Text selection highlight.
  final Color selection;

  /// Linearly interpolates between two palettes.
  static KitColors lerp(KitColors a, KitColors b, double t) {
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return KitColors(
      background: c(a.background, b.background),
      foreground: c(a.foreground, b.foreground),
      card: c(a.card, b.card),
      cardForeground: c(a.cardForeground, b.cardForeground),
      popover: c(a.popover, b.popover),
      popoverForeground: c(a.popoverForeground, b.popoverForeground),
      primary: c(a.primary, b.primary),
      primaryForeground: c(a.primaryForeground, b.primaryForeground),
      secondary: c(a.secondary, b.secondary),
      secondaryForeground: c(a.secondaryForeground, b.secondaryForeground),
      muted: c(a.muted, b.muted),
      mutedForeground: c(a.mutedForeground, b.mutedForeground),
      accent: c(a.accent, b.accent),
      accentForeground: c(a.accentForeground, b.accentForeground),
      destructive: c(a.destructive, b.destructive),
      destructiveForeground: c(
        a.destructiveForeground,
        b.destructiveForeground,
      ),
      border: c(a.border, b.border),
      input: c(a.input, b.input),
      ring: c(a.ring, b.ring),
      selection: c(a.selection, b.selection),
    );
  }

  List<Color> get _all => <Color>[
    background,
    foreground,
    card,
    cardForeground,
    popover,
    popoverForeground,
    primary,
    primaryForeground,
    secondary,
    secondaryForeground,
    muted,
    mutedForeground,
    accent,
    accentForeground,
    destructive,
    destructiveForeground,
    border,
    input,
    ring,
    selection,
  ];

  @override
  bool operator ==(Object other) =>
      other is KitColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('primary', primary))
      ..add(ColorProperty('destructive', destructive))
      ..add(ColorProperty('border', border));
  }
}

/// The weights the shared widgets ask for.
enum KitFontWeight {
  /// Body text.
  regular,

  /// Labels and buttons.
  medium,

  /// Titles.
  strong,
}

/// A kit's typefaces.
///
/// Sizes and line heights come from [KitMetrics] and are the same in every
/// kit; a kit only picks the font family and how heavy each weight is.
@immutable
class KitTypography with Diagnosticable {
  /// Creates a typography.
  const KitTypography({
    this.fontFamily,
    this.fontFamilyFallback,
    this.monoFontFamily,
    this.regular = FontWeight.w400,
    this.medium = FontWeight.w500,
    this.strong = FontWeight.w600,
  });

  /// The main font family. Null uses the platform default.
  final String? fontFamily;

  /// Fallback families for glyphs [fontFamily] lacks.
  final List<String>? fontFamilyFallback;

  /// The monospace font family for code and numbers.
  final String? monoFontFamily;

  /// The weight of [KitFontWeight.regular].
  final FontWeight regular;

  /// The weight of [KitFontWeight.medium].
  final FontWeight medium;

  /// The weight of [KitFontWeight.strong].
  final FontWeight strong;

  /// The text style for [size] and [weight] under [metrics].
  ///
  /// The line height is fixed by [metrics], so a line of text is exactly as
  /// tall in every kit regardless of the font's own ascent and descent.
  TextStyle style(
    KitMetrics metrics,
    KitTextSize size, {
    KitFontWeight weight = KitFontWeight.regular,
    Color? color,
  }) {
    final double fontSize = metrics.fontSize(size);
    final FontWeight fontWeight = switch (weight) {
      KitFontWeight.regular => regular,
      KitFontWeight.medium => medium,
      KitFontWeight.strong => strong,
    };
    return TextStyle(
      inherit: false,
      color: color,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: fontSize,
      height: metrics.lineHeight(size) / fontSize,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: fontWeight,
      // Variable fonts read their weight from the `wght` axis, not from
      // fontWeight. Static fonts ignore an axis they do not have.
      fontVariations: <FontVariation>[
        FontVariation.weight(fontWeight.value.toDouble()),
      ],
      decoration: TextDecoration.none,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KitTypography &&
      other.fontFamily == fontFamily &&
      listEquals(other.fontFamilyFallback, fontFamilyFallback) &&
      other.monoFontFamily == monoFontFamily &&
      other.regular == regular &&
      other.medium == medium &&
      other.strong == strong;

  @override
  int get hashCode => Object.hash(
    fontFamily,
    fontFamilyFallback == null ? null : Object.hashAll(fontFamilyFallback!),
    monoFontFamily,
    regular,
    medium,
    strong,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('fontFamily', fontFamily, defaultValue: null))
      ..add(DiagnosticsProperty<FontWeight>('regular', regular))
      ..add(DiagnosticsProperty<FontWeight>('strong', strong));
  }
}

/// A kit's motion: how long state changes take and how they ease.
///
/// Motion never changes layout; it only changes how fast painted state
/// (a switch thumb, a hover fill, a dialog fade) catches up.
@immutable
class KitMotion with Diagnosticable {
  /// Creates a motion spec.
  const KitMotion({
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 200),
    this.slow = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
    this.pulse = const Duration(milliseconds: 1400),
  });

  /// No animation at all: every change is instant.
  static const KitMotion none = KitMotion(
    fast: Duration.zero,
    normal: Duration.zero,
    slow: Duration.zero,
    curve: Curves.linear,
    pulse: Duration.zero,
  );

  /// Hover and press feedback.
  final Duration fast;

  /// Toggles, thumbs and tab changes.
  final Duration normal;

  /// Dialogs and popovers entering and leaving.
  final Duration slow;

  /// The easing curve for all of the above.
  final Curve curve;

  /// One cycle of an ambient loop, such as a skeleton's pulse. Zero turns
  /// ambient loops off.
  final Duration pulse;

  /// This motion, or [none] when the platform asks to reduce motion.
  KitMotion resolve(BuildContext context) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? none : this;

  /// Linearly interpolates durations between two motion specs.
  static KitMotion lerp(KitMotion a, KitMotion b, double t) {
    Duration d(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return KitMotion(
      fast: d(a.fast, b.fast),
      normal: d(a.normal, b.normal),
      slow: d(a.slow, b.slow),
      curve: t < 0.5 ? a.curve : b.curve,
      pulse: d(a.pulse, b.pulse),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KitMotion &&
      other.fast == fast &&
      other.normal == normal &&
      other.slow == slow &&
      other.curve == curve &&
      other.pulse == pulse;

  @override
  int get hashCode => Object.hash(fast, normal, slow, curve, pulse);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('fast', fast))
      ..add(DiagnosticsProperty<Duration>('normal', normal))
      ..add(DiagnosticsProperty<Duration>('slow', slow));
  }
}
