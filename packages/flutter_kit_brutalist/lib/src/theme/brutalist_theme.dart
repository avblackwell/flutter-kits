import 'package:flutter/widgets.dart';

import 'brutalist_theme_data.dart';

/// Makes a [BrutalistThemeData] available to every brutalist widget below
/// it, and sets the default text and icon styles to match.
///
/// ```dart
/// BrutalistTheme(
///   data: BrutalistThemeData.light(),
///   child: const MyApp(),
/// )
/// ```
///
/// Use [AnimatedBrutalistTheme] instead to animate theme changes.
class BrutalistTheme extends StatelessWidget {
  /// Applies [data] to [child].
  const BrutalistTheme({super.key, required this.data, required this.child});

  /// The theme for this subtree.
  final BrutalistThemeData data;

  /// The subtree.
  final Widget child;

  static final BrutalistThemeData _fallback = BrutalistThemeData.light();

  /// The closest theme above [context], or the default light theme when
  /// there is none.
  static BrutalistThemeData of(BuildContext context) {
    return maybeOf(context) ?? _fallback;
  }

  /// The closest theme above [context], or null.
  static BrutalistThemeData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_InheritedBrutalistTheme>()
        ?.theme
        .data;
  }

  /// The motion duration to use below [context]: the theme's
  /// [BrutalistThemeData.motionDuration], or zero when the platform asks
  /// for reduced motion.
  static Duration motionOf(BuildContext context) {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduce ? Duration.zero : of(context).motionDuration;
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedBrutalistTheme(
      theme: this,
      child: DefaultTextStyle.merge(
        style: data.textStyles.body.copyWith(color: data.colors.ink),
        child: IconTheme.merge(
          data: IconThemeData(color: data.colors.ink, size: 22),
          child: child,
        ),
      ),
    );
  }
}

class _InheritedBrutalistTheme extends InheritedTheme {
  const _InheritedBrutalistTheme({required this.theme, required super.child});

  final BrutalistTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return BrutalistTheme(data: theme.data, child: child);
  }

  @override
  bool updateShouldNotify(_InheritedBrutalistTheme oldWidget) =>
      theme.data != oldWidget.theme.data;
}

/// A [Tween] for [BrutalistThemeData].
class BrutalistThemeDataTween extends Tween<BrutalistThemeData> {
  /// Creates a tween between two themes.
  BrutalistThemeDataTween({super.begin, super.end});

  @override
  BrutalistThemeData lerp(double t) => BrutalistThemeData.lerp(begin!, end!, t);
}

/// A [BrutalistTheme] that animates to new theme data, for example when
/// switching between light and dark.
class AnimatedBrutalistTheme extends ImplicitlyAnimatedWidget {
  /// Animates to [data] over [duration].
  const AnimatedBrutalistTheme({
    super.key,
    required this.data,
    super.curve,
    super.duration = const Duration(milliseconds: 250),
    super.onEnd,
    required this.child,
  });

  /// The target theme.
  final BrutalistThemeData data;

  /// The subtree.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedBrutalistTheme> createState() =>
      _AnimatedBrutalistThemeState();
}

class _AnimatedBrutalistThemeState
    extends AnimatedWidgetBaseState<AnimatedBrutalistTheme> {
  BrutalistThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) =>
          BrutalistThemeDataTween(begin: value as BrutalistThemeData),
    ) as BrutalistThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    return BrutalistTheme(
      data: _data!.evaluate(animation),
      child: widget.child,
    );
  }
}
