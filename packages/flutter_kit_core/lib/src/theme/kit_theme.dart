/// @docImport '../foundation/metrics.dart';
/// @docImport '../widgets/app.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../plain/plain_skin.dart';
import 'kit_skin.dart';
import 'kit_tokens.dart';

/// Everything that makes one kit look different from another.
///
/// This is the only thing an app changes to switch kits: the widgets, their
/// sizes and their behavior stay the same. Swap the [KitThemeData] given to
/// [KitApp] (or [KitTheme]) and every shared widget repaints in the new kit,
/// at runtime if you like.
///
/// Note what is *not* here: sizes, paddings and gaps. Those live in
/// [KitMetrics], which no kit can override.
@immutable
class KitThemeData with Diagnosticable {
  /// Creates a theme.
  const KitThemeData({
    required this.name,
    required this.brightness,
    required this.colors,
    required this.skin,
    this.typography = const KitTypography(),
    this.motion = const KitMotion(),
  });

  /// The neutral default theme, used when no [KitTheme] is in scope.
  factory KitThemeData.fallback() => PlainKit.light();

  /// A human-readable name, such as "Retro95" or "Glass dark".
  final String name;

  /// Whether this theme is light or dark overall.
  final Brightness brightness;

  /// The semantic palette.
  final KitColors colors;

  /// Font families and weights.
  final KitTypography typography;

  /// Durations and easing.
  final KitMotion motion;

  /// The painter for every part.
  final KitSkin skin;

  /// Returns a copy with the given fields replaced.
  KitThemeData copyWith({
    String? name,
    Brightness? brightness,
    KitColors? colors,
    KitTypography? typography,
    KitMotion? motion,
    KitSkin? skin,
  }) {
    return KitThemeData(
      name: name ?? this.name,
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
      skin: skin ?? this.skin,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KitThemeData &&
      other.name == name &&
      other.brightness == brightness &&
      other.colors == colors &&
      other.typography == typography &&
      other.motion == motion &&
      other.skin == skin;

  @override
  int get hashCode =>
      Object.hash(name, brightness, colors, typography, motion, skin);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(DiagnosticsProperty<KitColors>('colors', colors))
      ..add(DiagnosticsProperty<KitTypography>('typography', typography))
      ..add(DiagnosticsProperty<KitMotion>('motion', motion))
      ..add(DiagnosticsProperty<KitSkin>('skin', skin));
  }
}

/// Provides a [KitThemeData] to the shared widgets below it.
class KitTheme extends InheritedTheme {
  /// Applies [data] to [child].
  const KitTheme({super.key, required this.data, required super.child});

  /// The theme for this subtree.
  final KitThemeData data;

  static final KitThemeData _fallback = KitThemeData.fallback();

  /// The closest theme, or the neutral fallback if there is none.
  static KitThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KitTheme>()?.data ?? _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      KitTheme(data: data, child: child);

  @override
  bool updateShouldNotify(KitTheme oldWidget) => data != oldWidget.data;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<KitThemeData>('data', data));
  }
}
