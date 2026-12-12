import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How the inside of a sketched shape is filled.
enum SketchFill {
  /// No fill: just the pencil outline.
  none,

  /// Parallel diagonal pencil strokes.
  hatch,

  /// Two crossing sets of diagonal strokes.
  crossHatch,

  /// A dense zig-zag scribble, like colouring in with a marker.
  scribble,

  /// A flat wash of colour.
  solid,
}

/// The visual parameters shared by every sketch widget.
///
/// Put one in the tree with [SketchTheme], and read it with
/// [SketchTheme.of]. All values are immutable; derive variations with
/// [copyWith].
@immutable
class SketchThemeData with Diagnosticable {
  /// Creates a sketch theme. Prefer [SketchThemeData.paper] or
  /// [SketchThemeData.chalkboard] as a starting point.
  const SketchThemeData({
    required this.paperColor,
    required this.surfaceColor,
    required this.inkColor,
    required this.mutedInkColor,
    required this.accentColor,
    required this.highlightColor,
    this.onHighlightColor = const Color(0xFF2B2B2E),
    required this.dangerColor,
    required this.focusColor,
    required this.scrimColor,
    this.strokeWidth = 1.6,
    this.roughness = 1.0,
    this.doubleStroke = true,
    this.hatchGap = 6.0,
    this.hatchAngle = -0.7853981633974483,
    this.cornerRadius = 6.0,
    this.fontFamily = bundledFontFamily,
    this.fontFamilyFallback,
    this.fontSize = 16.0,
    this.headingFontSize = 22.0,
    this.animationDuration = const Duration(milliseconds: 160),
  });

  /// The bundled handwriting family (Architects Daughter, SIL Open Font License),
  /// used for all text by default. Pass another family, or null for the
  /// platform default, to the constructors.
  static const String bundledFontFamily =
      'packages/flutter_kit_sketch/ArchitectsDaughter';

  /// Graphite on off-white paper. The default theme.
  const SketchThemeData.paper({
    String? fontFamily = bundledFontFamily,
    List<String>? fontFamilyFallback,
  }) : this(
         paperColor: const Color(0xFFFBF8EF),
         surfaceColor: const Color(0xFFFFFDF7),
         inkColor: const Color(0xFF2B2B2E),
         mutedInkColor: const Color(0xFF8A8780),
         accentColor: const Color(0xFF3466C2),
         highlightColor: const Color(0xFFFFE066),
         dangerColor: const Color(0xFFC8423B),
         focusColor: const Color(0xFF3466C2),
         scrimColor: const Color(0x66222222),
         fontFamily: fontFamily,
         fontFamilyFallback: fontFamilyFallback,
       );

  /// Chalk on a dark slate board.
  const SketchThemeData.chalkboard({
    String? fontFamily = bundledFontFamily,
    List<String>? fontFamilyFallback,
  }) : this(
         paperColor: const Color(0xFF26302B),
         surfaceColor: const Color(0xFF2E3A34),
         inkColor: const Color(0xFFF1EFE6),
         mutedInkColor: const Color(0xFF9AA39D),
         accentColor: const Color(0xFF8FD3FF),
         highlightColor: const Color(0xFFE9C46A),
         onHighlightColor: const Color(0xFF1E2622),
         dangerColor: const Color(0xFFFF8A80),
         focusColor: const Color(0xFF8FD3FF),
         scrimColor: const Color(0x99000000),
         strokeWidth: 1.9,
         roughness: 1.3,
         fontFamily: fontFamily,
         fontFamilyFallback: fontFamilyFallback,
       );

  /// Background colour of pages.
  final Color paperColor;

  /// Background colour of raised surfaces such as cards, dialogs and menus.
  final Color surfaceColor;

  /// Main pencil colour for outlines and text.
  final Color inkColor;

  /// Pencil colour for disabled and secondary content.
  final Color mutedInkColor;

  /// Colour for primary actions and selected states.
  final Color accentColor;

  /// Highlighter colour used behind selected or hovered content.
  final Color highlightColor;

  /// Text and icon colour used on top of [highlightColor] fills, such as
  /// primary buttons and selected chips.
  final Color onHighlightColor;

  /// Colour for destructive actions and errors.
  final Color dangerColor;

  /// Colour of the keyboard focus scribble.
  final Color focusColor;

  /// Colour drawn behind modal dialogs.
  final Color scrimColor;

  /// Base pencil stroke width in logical pixels.
  final double strokeWidth;

  /// How far strokes wander from their ideal path. 0 draws clean geometry.
  final double roughness;

  /// Whether outlines get a second, slightly offset pass like real pencil.
  final bool doubleStroke;

  /// Distance between hatch lines.
  final double hatchGap;

  /// Angle of hatch lines in radians.
  final double hatchAngle;

  /// Corner radius for rounded sketch boxes.
  final double cornerRadius;

  /// Font family for all kit text. Leave null for the platform default, or
  /// pass a handwriting font that you bundle in your app.
  final String? fontFamily;

  /// Fallback fonts for [fontFamily].
  final List<String>? fontFamilyFallback;

  /// Body text size.
  final double fontSize;

  /// Title text size, used by dialogs and headings.
  final double headingFontSize;

  /// Duration of state-change animations.
  final Duration animationDuration;

  /// Body text style in [inkColor].
  TextStyle get textStyle => TextStyle(
    color: inkColor,
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: fontSize,
    height: 1.3,
  );

  /// Heading text style.
  TextStyle get headingStyle => textStyle.copyWith(
    fontSize: headingFontSize,
    fontWeight: FontWeight.w700,
  );

  /// Small caption text style in [mutedInkColor].
  TextStyle get captionStyle =>
      textStyle.copyWith(fontSize: fontSize * 0.8, color: mutedInkColor);

  /// Returns a copy with the given fields replaced.
  SketchThemeData copyWith({
    Color? paperColor,
    Color? surfaceColor,
    Color? inkColor,
    Color? mutedInkColor,
    Color? accentColor,
    Color? highlightColor,
    Color? onHighlightColor,
    Color? dangerColor,
    Color? focusColor,
    Color? scrimColor,
    double? strokeWidth,
    double? roughness,
    bool? doubleStroke,
    double? hatchGap,
    double? hatchAngle,
    double? cornerRadius,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    double? fontSize,
    double? headingFontSize,
    Duration? animationDuration,
  }) {
    return SketchThemeData(
      paperColor: paperColor ?? this.paperColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      inkColor: inkColor ?? this.inkColor,
      mutedInkColor: mutedInkColor ?? this.mutedInkColor,
      accentColor: accentColor ?? this.accentColor,
      highlightColor: highlightColor ?? this.highlightColor,
      onHighlightColor: onHighlightColor ?? this.onHighlightColor,
      dangerColor: dangerColor ?? this.dangerColor,
      focusColor: focusColor ?? this.focusColor,
      scrimColor: scrimColor ?? this.scrimColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      roughness: roughness ?? this.roughness,
      doubleStroke: doubleStroke ?? this.doubleStroke,
      hatchGap: hatchGap ?? this.hatchGap,
      hatchAngle: hatchAngle ?? this.hatchAngle,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      fontFamily: fontFamily ?? this.fontFamily,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      fontSize: fontSize ?? this.fontSize,
      headingFontSize: headingFontSize ?? this.headingFontSize,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  /// Linearly interpolates between two themes, for animated theme changes.
  static SketchThemeData lerp(SketchThemeData a, SketchThemeData b, double t) {
    if (identical(a, b)) {
      return a;
    }
    final bool first = t < 0.5;
    return SketchThemeData(
      paperColor: Color.lerp(a.paperColor, b.paperColor, t)!,
      surfaceColor: Color.lerp(a.surfaceColor, b.surfaceColor, t)!,
      inkColor: Color.lerp(a.inkColor, b.inkColor, t)!,
      mutedInkColor: Color.lerp(a.mutedInkColor, b.mutedInkColor, t)!,
      accentColor: Color.lerp(a.accentColor, b.accentColor, t)!,
      highlightColor: Color.lerp(a.highlightColor, b.highlightColor, t)!,
      onHighlightColor: Color.lerp(a.onHighlightColor, b.onHighlightColor, t)!,
      dangerColor: Color.lerp(a.dangerColor, b.dangerColor, t)!,
      focusColor: Color.lerp(a.focusColor, b.focusColor, t)!,
      scrimColor: Color.lerp(a.scrimColor, b.scrimColor, t)!,
      strokeWidth: lerpDouble(a.strokeWidth, b.strokeWidth, t)!,
      roughness: lerpDouble(a.roughness, b.roughness, t)!,
      doubleStroke: first ? a.doubleStroke : b.doubleStroke,
      hatchGap: lerpDouble(a.hatchGap, b.hatchGap, t)!,
      hatchAngle: lerpDouble(a.hatchAngle, b.hatchAngle, t)!,
      cornerRadius: lerpDouble(a.cornerRadius, b.cornerRadius, t)!,
      fontFamily: first ? a.fontFamily : b.fontFamily,
      fontFamilyFallback: first ? a.fontFamilyFallback : b.fontFamilyFallback,
      fontSize: lerpDouble(a.fontSize, b.fontSize, t)!,
      headingFontSize: lerpDouble(a.headingFontSize, b.headingFontSize, t)!,
      animationDuration: first ? a.animationDuration : b.animationDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SketchThemeData &&
        other.paperColor == paperColor &&
        other.surfaceColor == surfaceColor &&
        other.inkColor == inkColor &&
        other.mutedInkColor == mutedInkColor &&
        other.accentColor == accentColor &&
        other.highlightColor == highlightColor &&
        other.onHighlightColor == onHighlightColor &&
        other.dangerColor == dangerColor &&
        other.focusColor == focusColor &&
        other.scrimColor == scrimColor &&
        other.strokeWidth == strokeWidth &&
        other.roughness == roughness &&
        other.doubleStroke == doubleStroke &&
        other.hatchGap == hatchGap &&
        other.hatchAngle == hatchAngle &&
        other.cornerRadius == cornerRadius &&
        other.fontFamily == fontFamily &&
        listEquals(other.fontFamilyFallback, fontFamilyFallback) &&
        other.fontSize == fontSize &&
        other.headingFontSize == headingFontSize &&
        other.animationDuration == animationDuration;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    paperColor,
    surfaceColor,
    inkColor,
    mutedInkColor,
    accentColor,
    highlightColor,
    onHighlightColor,
    dangerColor,
    focusColor,
    scrimColor,
    strokeWidth,
    roughness,
    doubleStroke,
    hatchGap,
    hatchAngle,
    cornerRadius,
    fontFamily,
    fontFamilyFallback == null ? null : Object.hashAll(fontFamilyFallback!),
    fontSize,
    headingFontSize,
    animationDuration,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('paperColor', paperColor))
      ..add(ColorProperty('inkColor', inkColor))
      ..add(ColorProperty('accentColor', accentColor))
      ..add(DoubleProperty('strokeWidth', strokeWidth))
      ..add(DoubleProperty('roughness', roughness))
      ..add(StringProperty('fontFamily', fontFamily));
  }
}

/// Provides a [SketchThemeData] to every sketch widget below it.
///
/// Also sets the [DefaultTextStyle] and [IconTheme] so that plain [Text] and
/// [Icon] widgets pick up the pencil colour.
class SketchTheme extends InheritedTheme {
  /// Creates a sketch theme scope.
  const SketchTheme({super.key, required this.data, required super.child});

  /// The theme for descendants.
  final SketchThemeData data;

  static const SketchThemeData _fallback = SketchThemeData.paper();

  /// The closest theme, or the default paper theme if there is none.
  static SketchThemeData of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SketchTheme>()?.data ??
        _fallback;
  }

  /// The closest theme, or null if there is none.
  static SketchThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SketchTheme>()?.data;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return SketchTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(SketchTheme oldWidget) => data != oldWidget.data;
}

/// Applies a [SketchTheme] together with matching default text and icon
/// styles. Use this at the root of a sketch app or screen.
class SketchScope extends StatelessWidget {
  /// Creates a themed scope.
  const SketchScope({super.key, required this.data, required this.child});

  /// The theme to apply.
  final SketchThemeData data;

  /// The subtree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SketchTheme(
      data: data,
      child: DefaultTextStyle(
        style: data.textStyle,
        child: IconTheme(
          data: IconThemeData(color: data.inkColor, size: 20),
          child: DefaultSelectionStyle(
            cursorColor: data.inkColor,
            selectionColor: data.highlightColor.withValues(alpha: 0.6),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animates between sketch themes when [data] changes.
class AnimatedSketchTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated sketch theme scope.
  const AnimatedSketchTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 300),
    super.onEnd,
  });

  /// The target theme.
  final SketchThemeData data;

  /// The subtree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedSketchTheme> createState() =>
      _AnimatedSketchThemeState();
}

class _SketchThemeDataTween extends Tween<SketchThemeData> {
  _SketchThemeDataTween({super.begin});

  @override
  SketchThemeData lerp(double t) => SketchThemeData.lerp(begin!, end!, t);
}

class _AnimatedSketchThemeState
    extends AnimatedWidgetBaseState<AnimatedSketchTheme> {
  _SketchThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => _SketchThemeDataTween(begin: value as SketchThemeData),
    ) as _SketchThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    return SketchScope(data: _data!.evaluate(animation), child: widget.child);
  }
}
