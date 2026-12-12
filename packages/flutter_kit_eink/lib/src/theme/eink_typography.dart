/// @docImport 'eink_theme_data.dart';
library;

import 'dart:ui' show FontVariation, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The font family bundled with this package (Literata, SIL Open Font License).
const String kEinkFontFamily = 'Literata';

/// The package that ships [kEinkFontFamily].
const String kEinkFontPackage = 'flutter_kit_eink';

/// Fallbacks used when the bundled serif cannot render a glyph.
const List<String> kEinkFontFallback = <String>[
  'Georgia',
  'Noto Serif',
  'Times New Roman',
  'serif',
];

/// The type scale of the e-ink kit.
///
/// All styles are colourless: widgets apply [EinkThemeData.ink] or
/// [EinkThemeData.faintInk] themselves, so the same typography works in day
/// and night palettes.
@immutable
class EinkTypography with Diagnosticable {
  /// Creates a type scale. Prefer [EinkTypography.serif] for defaults.
  const EinkTypography({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// The default serif scale using the bundled Literata face.
  ///
  /// Pass [fontFamily] and [package] to use a different face; pass a null
  /// [package] for fonts declared by the app itself.
  factory EinkTypography.serif({
    String fontFamily = kEinkFontFamily,
    String? package = kEinkFontPackage,
    List<String> fallback = kEinkFontFallback,
  }) {
    TextStyle style(
      double size,
      double height,
      FontWeight weight, {
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        package: package,
        fontFamilyFallback: fallback,
        fontSize: size,
        height: height,
        fontWeight: weight,
        fontVariations: <FontVariation>[
          FontVariation.weight(weight.value.toDouble()),
        ],
        letterSpacing: letterSpacing,
      );
    }

    return EinkTypography(
      display: style(34, 1.15, FontWeight.w400),
      headline: style(24, 1.2, FontWeight.w600),
      title: style(18, 1.3, FontWeight.w600),
      body: style(16, 1.5, FontWeight.w400),
      label: style(14, 1.3, FontWeight.w600, letterSpacing: 0.6),
      caption: style(12, 1.4, FontWeight.w400, letterSpacing: 0.2),
    );
  }

  /// Large, quiet headings such as a book or page title.
  final TextStyle display;

  /// Section headings.
  final TextStyle headline;

  /// Titles of dialogs, panels and list items.
  final TextStyle title;

  /// Running text and field input.
  final TextStyle body;

  /// Button and control labels.
  final TextStyle label;

  /// Small print: helper text, footnotes, folios.
  final TextStyle caption;

  /// Returns a copy with the given styles replaced.
  EinkTypography copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return EinkTypography(
      display: display ?? this.display,
      headline: headline ?? this.headline,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
    );
  }

  /// Applies [factor] to every font size, for example to honour a reader's
  /// preferred size on an e-reader settings screen.
  EinkTypography scale(double factor) {
    TextStyle s(TextStyle t) =>
        t.copyWith(fontSize: (t.fontSize ?? 14) * factor);
    return EinkTypography(
      display: s(display),
      headline: s(headline),
      title: s(title),
      body: s(body),
      label: s(label),
      caption: s(caption),
    );
  }

  /// Linearly interpolates between two type scales.
  static EinkTypography lerp(EinkTypography a, EinkTypography b, double t) {
    if (identical(a, b)) {
      return a;
    }
    return EinkTypography(
      display: TextStyle.lerp(a.display, b.display, t)!,
      headline: TextStyle.lerp(a.headline, b.headline, t)!,
      title: TextStyle.lerp(a.title, b.title, t)!,
      body: TextStyle.lerp(a.body, b.body, t)!,
      label: TextStyle.lerp(a.label, b.label, t)!,
      caption: TextStyle.lerp(a.caption, b.caption, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EinkTypography &&
        other.display == display &&
        other.headline == headline &&
        other.title == title &&
        other.body == body &&
        other.label == label &&
        other.caption == caption;
  }

  @override
  int get hashCode =>
      Object.hash(display, headline, title, body, label, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('headline', headline))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption));
  }
}

/// Interpolates a nullable double; kept here so theme code reads cleanly.
double einkLerpDouble(double a, double b, double t) => lerpDouble(a, b, t)!;
