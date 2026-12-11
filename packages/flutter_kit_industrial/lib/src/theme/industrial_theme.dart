import 'package:flutter/widgets.dart';

import 'industrial_theme_data.dart';

/// Provides [IndustrialThemeData] to descendant widgets.
///
/// Also sets a [DefaultTextStyle] and [IconTheme] so plain [Text] and [Icon]
/// widgets match the kit without extra styling.
class IndustrialTheme extends InheritedTheme {
  /// Creates a theme scope.
  const IndustrialTheme({super.key, required this.data, required super.child});

  /// The theme for this subtree.
  final IndustrialThemeData data;

  static final IndustrialThemeData _fallback = IndustrialThemeData.dark();

  /// The nearest theme, or the dark theme when none is in scope.
  static IndustrialThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IndustrialTheme>()?.data ??
      _fallback;

  /// The nearest theme, or null when none is in scope.
  static IndustrialThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IndustrialTheme>()?.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      IndustrialTheme(data: data, child: child);

  @override
  bool updateShouldNotify(IndustrialTheme oldWidget) => data != oldWidget.data;
}

/// Applies an [IndustrialThemeData], plus matching default text and icon
/// styles, to a subtree. Animates between themes when [data] changes.
class IndustrialThemeScope extends StatelessWidget {
  /// Creates a themed scope.
  const IndustrialThemeScope({
    super.key,
    required this.data,
    required this.child,
    this.duration = const Duration(milliseconds: 200),
  });

  /// The theme to apply.
  final IndustrialThemeData data;

  /// How long theme changes take to animate. Use [Duration.zero] to disable.
  final Duration duration;

  /// The subtree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<IndustrialThemeData>(
      tween: _ThemeTween(end: data),
      duration: reduceMotion ? Duration.zero : duration,
      builder:
          (BuildContext context, IndustrialThemeData value, Widget? child) =>
              IndustrialTheme(
                data: value,
                child: DefaultTextStyle(
                  style: value.bodyStyle,
                  child: IconTheme(
                    data: IconThemeData(color: value.ink, size: 18),
                    child: child!,
                  ),
                ),
              ),
      child: child,
    );
  }
}

class _ThemeTween extends Tween<IndustrialThemeData> {
  _ThemeTween({super.end});

  @override
  IndustrialThemeData lerp(double t) =>
      IndustrialThemeData.lerp(begin ?? end!, end!, t);
}
