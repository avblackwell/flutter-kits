import 'package:flutter/widgets.dart';

import 'clay_theme_data.dart';

/// Makes a [ClayThemeData] available to every clay widget below it.
///
/// Wrap your app (or a subtree) in a [ClayTheme], or in an
/// [AnimatedClayTheme] to animate theme changes such as light to dark.
///
/// ```dart
/// ClayTheme(
///   data: ClayThemeData.light(),
///   child: const ClayBackground(child: MyHomePage()),
/// )
/// ```
class ClayTheme extends InheritedTheme {
  /// Provides [data] to [child] and its descendants.
  const ClayTheme({super.key, required this.data, required super.child});

  /// The theme for descendants.
  final ClayThemeData data;

  static final ClayThemeData _fallback = ClayThemeData.light();

  /// The closest [ClayThemeData] above [context], or the default light theme
  /// if there is none.
  static ClayThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The closest [ClayThemeData] above [context], or null.
  static ClayThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClayTheme>()?.data;

  /// The animation duration clay widgets should use here: the theme's
  /// duration, or zero when the platform asks for reduced motion.
  static Duration durationOf(BuildContext context) {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduce ? Duration.zero : of(context).duration;
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ClayTheme(data: data, child: child);

  @override
  bool updateShouldNotify(ClayTheme oldWidget) => data != oldWidget.data;
}

/// A [ClayTheme] that smoothly animates to a new [data] whenever it changes.
class AnimatedClayTheme extends ImplicitlyAnimatedWidget {
  /// Creates a theme that animates changes to [data].
  const AnimatedClayTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeInOut,
    super.duration = const Duration(milliseconds: 350),
    super.onEnd,
  });

  /// The target theme.
  final ClayThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedClayTheme> createState() =>
      _AnimatedClayThemeState();
}

class _AnimatedClayThemeState
    extends AnimatedWidgetBaseState<AnimatedClayTheme> {
  ClayThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => ClayThemeDataTween(begin: value as ClayThemeData),
    ) as ClayThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      ClayTheme(data: _data!.evaluate(animation), child: widget.child);
}

/// Paints the clay background color and sets the default text style and icon
/// color from the nearest [ClayTheme]. Use it as the root of each screen.
class ClayBackground extends StatelessWidget {
  /// Creates a clay canvas around [child].
  const ClayBackground({super.key, required this.child});

  /// The screen content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: DefaultTextStyle(
        style: theme.bodyStyle,
        child: IconTheme(
          data: IconThemeData(color: theme.onSurface, size: 22),
          child: child,
        ),
      ),
    );
  }
}
