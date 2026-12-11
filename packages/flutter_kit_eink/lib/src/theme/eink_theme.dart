import 'package:flutter/widgets.dart';

import 'eink_theme_data.dart';

/// Makes an [EinkThemeData] available to the widgets below it.
///
/// Also sets a [DefaultTextStyle] (body style in ink) and an [IconTheme] so
/// plain [Text] and [Icon] widgets match the kit.
class EinkTheme extends InheritedTheme {
  /// Provides [data] to [child].
  EinkTheme({super.key, required this.data, required Widget child})
    : super(
        child: IconTheme(
          data: IconThemeData(color: data.ink, size: 20),
          child: DefaultTextStyle(
            style: data.typography.body.copyWith(color: data.ink),
            child: child,
          ),
        ),
      );

  /// The tokens for widgets in this subtree.
  final EinkThemeData data;

  static EinkThemeData? _fallback;

  /// The closest [EinkThemeData], or the day theme if none is in scope.
  static EinkThemeData of(BuildContext context) {
    return maybeOf(context) ?? (_fallback ??= EinkThemeData.day());
  }

  /// The closest [EinkThemeData], or null if none is in scope.
  static EinkThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<EinkTheme>()?.data;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return EinkTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(EinkTheme oldWidget) => data != oldWidget.data;
}
