import 'package:flutter/widgets.dart';

import 'mono_theme_data.dart';

/// Applies a [MonoThemeData] to descendant monochrome widgets, and sets the
/// default text style and icon color to match.
///
/// Read the active theme with [MonoTheme.of]. Without an ancestor
/// [MonoTheme], widgets fall back to `const MonoThemeData()`.
class MonoTheme extends StatelessWidget {
  /// Creates a monochrome theme scope.
  const MonoTheme({super.key, required this.data, required this.child});

  /// The theme for this subtree.
  final MonoThemeData data;

  /// The subtree.
  final Widget child;

  /// The nearest theme, or the default theme if there is none.
  static MonoThemeData of(BuildContext context) =>
      maybeOf(context) ?? const MonoThemeData();

  /// The nearest theme, or null if there is none.
  static MonoThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedMonoTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    return _InheritedMonoTheme(
      theme: this,
      child: DefaultTextStyle.merge(
        style: data.bodyStyle,
        child: IconTheme.merge(
          data: IconThemeData(color: data.ink, size: 16),
          child: DefaultSelectionStyle(
            selectionColor: data.selectionColor,
            cursorColor: data.ink,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _InheritedMonoTheme extends InheritedTheme {
  const _InheritedMonoTheme({required this.theme, required super.child});

  final MonoTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      MonoTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedMonoTheme oldWidget) =>
      theme.data != oldWidget.theme.data;
}

/// Smoothly animates between [MonoThemeData]s when [data] changes.
class AnimatedMonoTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated theme.
  const AnimatedMonoTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// Target theme.
  final MonoThemeData data;

  /// The subtree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedMonoTheme> createState() =>
      _AnimatedMonoThemeState();
}

class _AnimatedMonoThemeState
    extends AnimatedWidgetBaseState<AnimatedMonoTheme> {
  MonoThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => MonoThemeDataTween(begin: value as MonoThemeData),
    ) as MonoThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    return MonoTheme(data: _data!.evaluate(animation), child: widget.child);
  }
}

/// A [Tween] between two [MonoThemeData]s using [MonoThemeData.lerp].
class MonoThemeDataTween extends Tween<MonoThemeData> {
  /// Creates a theme tween.
  MonoThemeDataTween({super.begin, super.end});

  @override
  MonoThemeData lerp(double t) => MonoThemeData.lerp(begin!, end!, t);
}
