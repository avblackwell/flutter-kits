import 'package:flutter/widgets.dart';

import 'glass_theme_data.dart';

/// Makes a [GlassThemeData] available to the glass widgets below it.
///
/// The glass kit is built on `package:flutter/widgets.dart` only, so it does
/// not depend on Material's `Theme`. Place a [GlassTheme] (or an
/// [AnimatedGlassTheme]) near the root of your app, typically inside a
/// [WidgetsApp] builder.
class GlassTheme extends InheritedTheme {
  /// Creates a glass theme for [child].
  const GlassTheme({super.key, required this.data, required super.child});

  /// The theme for descendant glass widgets.
  final GlassThemeData data;

  static final GlassThemeData _fallbackLight = GlassThemeData.light();

  /// The theme from the closest [GlassTheme] ancestor, or
  /// [GlassThemeData.light] if there is none.
  ///
  /// When the platform requests high contrast
  /// ([MediaQueryData.highContrast]), the returned theme is the more opaque
  /// [GlassThemeData.toHighContrast] variant, so text stays legible over busy
  /// backdrops.
  static GlassThemeData of(BuildContext context) {
    final GlassTheme? theme = context
        .dependOnInheritedWidgetOfExactType<GlassTheme>();
    final GlassThemeData data = theme?.data ?? _fallbackLight;
    if (MediaQuery.maybeHighContrastOf(context) ?? false) {
      return data.toHighContrast();
    }
    return data;
  }

  /// The animation duration to use for state changes, which is
  /// [Duration.zero] when the platform asks to reduce motion
  /// ([MediaQueryData.disableAnimations]).
  static Duration motionOf(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Duration.zero;
    }
    return of(context).motionDuration;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return GlassTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(GlassTheme oldWidget) => data != oldWidget.data;
}

/// A [GlassTheme] that animates between themes when [data] changes, for
/// example when switching between light and dark glass.
class AnimatedGlassTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated glass theme.
  const AnimatedGlassTheme({
    super.key,
    required this.data,
    super.curve = Curves.easeOutCubic,
    super.duration = const Duration(milliseconds: 300),
    super.onEnd,
    required this.child,
  });

  /// The target theme.
  final GlassThemeData data;

  /// The widget below this widget in the tree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedGlassTheme> createState() =>
      _AnimatedGlassThemeState();
}

class _GlassThemeDataTween extends Tween<GlassThemeData> {
  _GlassThemeDataTween({super.begin});

  @override
  GlassThemeData lerp(double t) => GlassThemeData.lerp(begin!, end!, t);
}

class _AnimatedGlassThemeState
    extends AnimatedWidgetBaseState<AnimatedGlassTheme> {
  _GlassThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => _GlassThemeDataTween(begin: value as GlassThemeData),
    ) as _GlassThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    return GlassTheme(data: _data!.evaluate(animation), child: widget.child);
  }
}
