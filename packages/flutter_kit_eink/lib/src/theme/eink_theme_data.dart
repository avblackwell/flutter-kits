/// @docImport 'package:flutter/widgets.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'eink_typography.dart';

/// Design tokens for the e-ink / paper kit.
///
/// The palette is deliberately tiny, the way an electrophoretic display is:
/// [ink] on [paper], with one [faintInk] grey for secondary text and disabled
/// controls and one [wash] grey for quiet fills. Feedback never animates;
/// pressed and selected controls invert instead.
@immutable
class EinkThemeData with Diagnosticable {
  /// Creates a theme. Every token has an e-ink default.
  const EinkThemeData({
    this.ink = const Color(0xFF111111),
    this.paper = const Color(0xFFF6F4EE),
    this.faintInk = const Color(0xFF5E5E5E),
    this.wash = const Color(0xFFE4E1D8),
    this.hairlineWidth = 1.0,
    this.ruleWidth = 2.0,
    this.focusWidth = 2.0,
    this.unit = 8.0,
    this.controlHeight = 48.0,
    this.minTapTarget = 48.0,
    required this.typography,
  });

  /// The day palette: near-black ink on warm off-white paper.
  factory EinkThemeData.day({EinkTypography? typography}) {
    return EinkThemeData(typography: typography ?? EinkTypography.serif());
  }

  /// The night palette: light ink on dark paper, for reading in the dark.
  factory EinkThemeData.night({EinkTypography? typography}) {
    return EinkThemeData(
      ink: const Color(0xFFECEAE3),
      paper: const Color(0xFF151515),
      faintInk: const Color(0xFFA3A19B),
      wash: const Color(0xFF2E2D2A),
      typography: typography ?? EinkTypography.serif(),
    );
  }

  /// Primary foreground: text, rules, borders and filled controls.
  final Color ink;

  /// Background of pages and surfaces, and foreground on inverted controls.
  final Color paper;

  /// Secondary text, helper text and disabled controls. Chosen to keep at
  /// least 4.5:1 contrast against [paper].
  final Color faintInk;

  /// A single quiet fill used for hover, tracks and hatching.
  final Color wash;

  /// Width of hairline rules and control outlines.
  final double hairlineWidth;

  /// Width of heavy rules, such as the masthead underline or the selected tab.
  final double ruleWidth;

  /// Width of the keyboard focus frame.
  final double focusWidth;

  /// The base spacing unit. Paddings are multiples of it.
  final double unit;

  /// Height of buttons, fields and other single-line controls.
  final double controlHeight;

  /// Minimum interactive size for touch targets.
  final double minTapTarget;

  /// The type scale.
  final EinkTypography typography;

  /// A hairline [BorderSide] in [ink].
  BorderSide get hairline => BorderSide(color: ink, width: hairlineWidth);

  /// A heavy [BorderSide] in [ink].
  BorderSide get rule => BorderSide(color: ink, width: ruleWidth);

  /// Returns a copy with the given tokens replaced.
  EinkThemeData copyWith({
    Color? ink,
    Color? paper,
    Color? faintInk,
    Color? wash,
    double? hairlineWidth,
    double? ruleWidth,
    double? focusWidth,
    double? unit,
    double? controlHeight,
    double? minTapTarget,
    EinkTypography? typography,
  }) {
    return EinkThemeData(
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      faintInk: faintInk ?? this.faintInk,
      wash: wash ?? this.wash,
      hairlineWidth: hairlineWidth ?? this.hairlineWidth,
      ruleWidth: ruleWidth ?? this.ruleWidth,
      focusWidth: focusWidth ?? this.focusWidth,
      unit: unit ?? this.unit,
      controlHeight: controlHeight ?? this.controlHeight,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      typography: typography ?? this.typography,
    );
  }

  /// Linearly interpolates between two themes.
  ///
  /// The kit itself never animates a theme change, but [lerp] keeps the class
  /// usable with [ImplicitlyAnimatedWidget]-style APIs if an app wants to.
  static EinkThemeData lerp(EinkThemeData a, EinkThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    return EinkThemeData(
      ink: Color.lerp(a.ink, b.ink, t)!,
      paper: Color.lerp(a.paper, b.paper, t)!,
      faintInk: Color.lerp(a.faintInk, b.faintInk, t)!,
      wash: Color.lerp(a.wash, b.wash, t)!,
      hairlineWidth: einkLerpDouble(a.hairlineWidth, b.hairlineWidth, t),
      ruleWidth: einkLerpDouble(a.ruleWidth, b.ruleWidth, t),
      focusWidth: einkLerpDouble(a.focusWidth, b.focusWidth, t),
      unit: einkLerpDouble(a.unit, b.unit, t),
      controlHeight: einkLerpDouble(a.controlHeight, b.controlHeight, t),
      minTapTarget: einkLerpDouble(a.minTapTarget, b.minTapTarget, t),
      typography: EinkTypography.lerp(a.typography, b.typography, t),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EinkThemeData &&
        other.ink == ink &&
        other.paper == paper &&
        other.faintInk == faintInk &&
        other.wash == wash &&
        other.hairlineWidth == hairlineWidth &&
        other.ruleWidth == ruleWidth &&
        other.focusWidth == focusWidth &&
        other.unit == unit &&
        other.controlHeight == controlHeight &&
        other.minTapTarget == minTapTarget &&
        other.typography == typography;
  }

  @override
  int get hashCode => Object.hash(
    ink,
    paper,
    faintInk,
    wash,
    hairlineWidth,
    ruleWidth,
    focusWidth,
    unit,
    controlHeight,
    minTapTarget,
    typography,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('paper', paper))
      ..add(ColorProperty('faintInk', faintInk))
      ..add(ColorProperty('wash', wash))
      ..add(DoubleProperty('hairlineWidth', hairlineWidth))
      ..add(DoubleProperty('ruleWidth', ruleWidth))
      ..add(DoubleProperty('focusWidth', focusWidth))
      ..add(DoubleProperty('unit', unit))
      ..add(DoubleProperty('controlHeight', controlHeight))
      ..add(DoubleProperty('minTapTarget', minTapTarget))
      ..add(DiagnosticsProperty<EinkTypography>('typography', typography));
  }
}
