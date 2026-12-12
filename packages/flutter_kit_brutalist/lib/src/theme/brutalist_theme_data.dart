/// @docImport 'brutalist_theme.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The semantic color roles a brutalist widget can be painted in.
///
/// Widgets take a [BrutalTone] rather than a raw [Color] so that a whole app
/// can be re-skinned by swapping one [BrutalistThemeData].
enum BrutalTone {
  /// The loudest brand color. Default for primary actions.
  primary,

  /// A second, contrasting brand color.
  secondary,

  /// A third accent, for highlights and selection.
  accent,

  /// Positive outcomes.
  success,

  /// Cautionary states.
  warning,

  /// Destructive actions and errors.
  danger,

  /// Plain surface color with no emphasis.
  neutral,
}

/// The color palette of a [BrutalistThemeData].
@immutable
class BrutalistColors with Diagnosticable {
  /// Creates a palette. Every role must be given.
  const BrutalistColors({
    required this.ink,
    required this.paper,
    required this.surface,
    required this.muted,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onTone,
    required this.focus,
  });

  /// The default light palette: black ink on warm off-white paper.
  const BrutalistColors.light()
    : ink = const Color(0xFF111111),
      paper = const Color(0xFFFFF6E5),
      surface = const Color(0xFFFFFFFF),
      muted = const Color(0xFFE9E1D0),
      primary = const Color(0xFFFFD23F),
      secondary = const Color(0xFFFF7AA2),
      accent = const Color(0xFF5DA9FF),
      success = const Color(0xFF3DDC97),
      warning = const Color(0xFFFF9F1C),
      danger = const Color(0xFFFF4D4D),
      onTone = const Color(0xFF111111),
      focus = const Color(0xFF5DA9FF);

  /// The default dark palette: near-white ink on charcoal paper. Tones stay
  /// loud and keep black text on them for contrast.
  const BrutalistColors.dark()
    : ink = const Color(0xFFF4F1EA),
      paper = const Color(0xFF17161A),
      surface = const Color(0xFF242229),
      muted = const Color(0xFF3A3741),
      primary = const Color(0xFFFFD23F),
      secondary = const Color(0xFFFF7AA2),
      accent = const Color(0xFF5DA9FF),
      success = const Color(0xFF3DDC97),
      warning = const Color(0xFFFF9F1C),
      danger = const Color(0xFFFF5E5E),
      onTone = const Color(0xFF111111),
      focus = const Color(0xFFFFD23F);

  /// Outlines, shadows and body text.
  final Color ink;

  /// The page background.
  final Color paper;

  /// Raised surfaces such as cards, fields and dialogs.
  final Color surface;

  /// Disabled fills, tracks and quiet backgrounds.
  final Color muted;

  /// See [BrutalTone.primary].
  final Color primary;

  /// See [BrutalTone.secondary].
  final Color secondary;

  /// See [BrutalTone.accent].
  final Color accent;

  /// See [BrutalTone.success].
  final Color success;

  /// See [BrutalTone.warning].
  final Color warning;

  /// See [BrutalTone.danger].
  final Color danger;

  /// Text and icon color drawn on top of any tone color.
  final Color onTone;

  /// The keyboard focus ring.
  final Color focus;

  /// The fill color for [tone].
  Color tone(BrutalTone tone) => switch (tone) {
    BrutalTone.primary => primary,
    BrutalTone.secondary => secondary,
    BrutalTone.accent => accent,
    BrutalTone.success => success,
    BrutalTone.warning => warning,
    BrutalTone.danger => danger,
    BrutalTone.neutral => surface,
  };

  /// The foreground color to draw on [tone].
  Color onToneOf(BrutalTone tone) => tone == BrutalTone.neutral ? ink : onTone;

  /// Returns a copy with the given roles replaced.
  BrutalistColors copyWith({
    Color? ink,
    Color? paper,
    Color? surface,
    Color? muted,
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onTone,
    Color? focus,
  }) {
    return BrutalistColors(
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onTone: onTone ?? this.onTone,
      focus: focus ?? this.focus,
    );
  }

  /// Linearly interpolates between two palettes.
  static BrutalistColors lerp(BrutalistColors a, BrutalistColors b, double t) {
    if (identical(a, b)) {
      return a;
    }
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return BrutalistColors(
      ink: c(a.ink, b.ink),
      paper: c(a.paper, b.paper),
      surface: c(a.surface, b.surface),
      muted: c(a.muted, b.muted),
      primary: c(a.primary, b.primary),
      secondary: c(a.secondary, b.secondary),
      accent: c(a.accent, b.accent),
      success: c(a.success, b.success),
      warning: c(a.warning, b.warning),
      danger: c(a.danger, b.danger),
      onTone: c(a.onTone, b.onTone),
      focus: c(a.focus, b.focus),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalistColors &&
      other.ink == ink &&
      other.paper == paper &&
      other.surface == surface &&
      other.muted == muted &&
      other.primary == primary &&
      other.secondary == secondary &&
      other.accent == accent &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.onTone == onTone &&
      other.focus == focus;

  @override
  int get hashCode => Object.hash(
    ink,
    paper,
    surface,
    muted,
    primary,
    secondary,
    accent,
    success,
    warning,
    danger,
    onTone,
    focus,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('paper', paper))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('primary', primary));
  }
}

/// The text styles of a [BrutalistThemeData].
@immutable
class BrutalistTextStyles with Diagnosticable {
  /// Creates a set of text styles.
  const BrutalistTextStyles({
    required this.display,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// The default type scale. Colors are left unset so that the theme's ink
  /// color applies through [DefaultTextStyle].
  const BrutalistTextStyles.fallback()
    : display = const TextStyle(
        fontSize: 40,
        height: 1.05,
        fontWeight: FontWeight.w900,
        letterSpacing: -1,
      ),
      title = const TextStyle(
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w900,
      ),
      body = const TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
      label = const TextStyle(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
      ),
      caption = const TextStyle(
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
      );

  /// Hero headings.
  final TextStyle display;

  /// Section, dialog and card titles.
  final TextStyle title;

  /// Running text and field input.
  final TextStyle body;

  /// Buttons, tabs, chips and form labels.
  final TextStyle label;

  /// Helper, error and secondary text.
  final TextStyle caption;

  /// Returns a copy with [fontFamily] applied to every style.
  ///
  /// Each style also gets a `wght` font variation matching its weight, so a
  /// variable font such as the bundled Space Grotesk renders at that weight.
  BrutalistTextStyles apply({String? fontFamily}) {
    TextStyle f(TextStyle s) => s.copyWith(
      fontFamily: fontFamily,
      fontVariations: <FontVariation>[
        FontVariation.weight(
          (s.fontWeight ?? FontWeight.w400).value.toDouble(),
        ),
      ],
    );
    return BrutalistTextStyles(
      display: f(display),
      title: f(title),
      body: f(body),
      label: f(label),
      caption: f(caption),
    );
  }

  /// Returns a copy with the given styles replaced.
  BrutalistTextStyles copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return BrutalistTextStyles(
      display: display ?? this.display,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
    );
  }

  /// Linearly interpolates between two sets of styles.
  static BrutalistTextStyles lerp(
    BrutalistTextStyles a,
    BrutalistTextStyles b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return BrutalistTextStyles(
      display: s(a.display, b.display),
      title: s(a.title, b.title),
      body: s(a.body, b.body),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalistTextStyles &&
      other.display == display &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.caption == caption;

  @override
  int get hashCode => Object.hash(display, title, body, label, caption);
}

/// Every visual token used by the brutalist widgets.
///
/// Provide one with [BrutalistTheme] and read it with `BrutalistTheme.of`.
/// No widget in this package hard-codes a color, size or duration that is
/// covered here.
@immutable
class BrutalistThemeData with Diagnosticable {
  /// Creates a theme from explicit tokens.
  const BrutalistThemeData({
    required this.colors,
    required this.textStyles,
    this.borderWidth = 3,
    this.radius = 0,
    this.shadowOffset = const Offset(5, 5),
    this.hoverLift = 2,
    this.spacing = 8,
    this.controlHeight = 48,
    this.motionDuration = const Duration(milliseconds: 90),
  });

  /// The bundled grotesk family (Space Grotesk, SIL Open Font License),
  /// used for all text by default. Pass another family, or null for the
  /// platform default.
  static const String bundledFontFamily =
      'packages/flutter_kit_brutalist/SpaceGrotesk';

  /// The default light theme.
  factory BrutalistThemeData.light({
    String? fontFamily = bundledFontFamily,
    double radius = 0,
  }) {
    return BrutalistThemeData(
      colors: const BrutalistColors.light(),
      textStyles: const BrutalistTextStyles.fallback().apply(
        fontFamily: fontFamily,
      ),
      radius: radius,
    );
  }

  /// The default dark theme.
  factory BrutalistThemeData.dark({
    String? fontFamily = bundledFontFamily,
    double radius = 0,
  }) {
    return BrutalistThemeData(
      colors: const BrutalistColors.dark(),
      textStyles: const BrutalistTextStyles.fallback().apply(
        fontFamily: fontFamily,
      ),
      radius: radius,
    );
  }

  /// The palette.
  final BrutalistColors colors;

  /// The type scale.
  final BrutalistTextStyles textStyles;

  /// Width of every outline, in logical pixels.
  final double borderWidth;

  /// Corner radius. Brutalism defaults to square corners; a small value
  /// such as 8 gives the softer "neo" variant.
  final double radius;

  /// Offset of the solid, unblurred drop shadow at rest.
  final Offset shadowOffset;

  /// How far a control lifts toward the viewer on hover.
  final double hoverLift;

  /// The base spacing unit. Paddings are multiples of this.
  final double spacing;

  /// The minimum height of buttons, fields and other tappable controls.
  /// Keep it at 48 or more to meet touch target guidelines.
  final double controlHeight;

  /// Duration of press, hover and toggle animations. Widgets drop it to
  /// zero when the platform asks for reduced motion.
  final Duration motionDuration;

  /// The outline [BorderSide].
  BorderSide get border => BorderSide(color: colors.ink, width: borderWidth);

  /// The corner radius as a [BorderRadius].
  BorderRadius get borderRadius => BorderRadius.circular(radius);

  /// A hard shadow pushed out by [offset].
  List<BoxShadow> shadow(Offset offset) => offset == Offset.zero
      ? const <BoxShadow>[]
      : <BoxShadow>[BoxShadow(color: colors.ink, offset: offset)];

  /// Returns a copy with the given tokens replaced.
  BrutalistThemeData copyWith({
    BrutalistColors? colors,
    BrutalistTextStyles? textStyles,
    double? borderWidth,
    double? radius,
    Offset? shadowOffset,
    double? hoverLift,
    double? spacing,
    double? controlHeight,
    Duration? motionDuration,
  }) {
    return BrutalistThemeData(
      colors: colors ?? this.colors,
      textStyles: textStyles ?? this.textStyles,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      hoverLift: hoverLift ?? this.hoverLift,
      spacing: spacing ?? this.spacing,
      controlHeight: controlHeight ?? this.controlHeight,
      motionDuration: motionDuration ?? this.motionDuration,
    );
  }

  /// Linearly interpolates between two themes, for animated theme changes.
  static BrutalistThemeData lerp(
    BrutalistThemeData a,
    BrutalistThemeData b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }
    return BrutalistThemeData(
      colors: BrutalistColors.lerp(a.colors, b.colors, t),
      textStyles: BrutalistTextStyles.lerp(a.textStyles, b.textStyles, t),
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      radius: lerpDouble(a.radius, b.radius, t)!,
      shadowOffset: Offset.lerp(a.shadowOffset, b.shadowOffset, t)!,
      hoverLift: lerpDouble(a.hoverLift, b.hoverLift, t)!,
      spacing: lerpDouble(a.spacing, b.spacing, t)!,
      controlHeight: lerpDouble(a.controlHeight, b.controlHeight, t)!,
      motionDuration: t < 0.5 ? a.motionDuration : b.motionDuration,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalistThemeData &&
      other.colors == colors &&
      other.textStyles == textStyles &&
      other.borderWidth == borderWidth &&
      other.radius == radius &&
      other.shadowOffset == shadowOffset &&
      other.hoverLift == hoverLift &&
      other.spacing == spacing &&
      other.controlHeight == controlHeight &&
      other.motionDuration == motionDuration;

  @override
  int get hashCode => Object.hash(
    colors,
    textStyles,
    borderWidth,
    radius,
    shadowOffset,
    hoverLift,
    spacing,
    controlHeight,
    motionDuration,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BrutalistColors>('colors', colors))
      ..add(DoubleProperty('borderWidth', borderWidth))
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<Offset>('shadowOffset', shadowOffset))
      ..add(DoubleProperty('spacing', spacing));
  }
}
