import 'package:flutter/widgets.dart';

import 'skeuo_theme_data.dart';

/// Provides a [SkeuoThemeData] to the widgets below it.
///
/// The kit only depends on `package:flutter/widgets.dart`, so it works under a
/// `WidgetsApp`, a `material_ui` `MaterialApp`, a `CupertinoApp` or any other
/// app shell. Widgets without a [SkeuoTheme] ancestor fall back to
/// [SkeuoThemeData.saddle].
class SkeuoTheme extends InheritedTheme {
  /// Applies [data] to [child].
  const SkeuoTheme({super.key, required this.data, required super.child});

  /// The theme tokens for this subtree.
  final SkeuoThemeData data;

  static const SkeuoThemeData _fallback = SkeuoThemeData.saddle();

  /// The closest theme, or [SkeuoThemeData.saddle] if there is none.
  static SkeuoThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The closest theme, or null if there is none.
  static SkeuoThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkeuoTheme>()?.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SkeuoTheme(data: data, child: child);

  @override
  bool updateShouldNotify(SkeuoTheme oldWidget) => data != oldWidget.data;
}

/// Animates between themes whenever [data] changes, for example when the user
/// switches from the saddle preset to the ebony preset.
class AnimatedSkeuoTheme extends ImplicitlyAnimatedWidget {
  /// Creates an animated theme.
  const AnimatedSkeuoTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 300),
    super.onEnd,
  });

  /// The target theme.
  final SkeuoThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedSkeuoTheme> createState() =>
      _AnimatedSkeuoThemeState();
}

class _SkeuoThemeDataTween extends Tween<SkeuoThemeData> {
  _SkeuoThemeDataTween({super.begin});

  @override
  SkeuoThemeData lerp(double t) => SkeuoThemeData.lerp(begin!, end!, t);
}

class _AnimatedSkeuoThemeState
    extends AnimatedWidgetBaseState<AnimatedSkeuoTheme> {
  _SkeuoThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => _SkeuoThemeDataTween(begin: value as SkeuoThemeData),
    ) as _SkeuoThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      SkeuoTheme(data: _data!.evaluate(animation), child: widget.child);
}
