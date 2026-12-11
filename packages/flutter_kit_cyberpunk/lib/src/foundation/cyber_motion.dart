import 'package:flutter/widgets.dart';

/// Helpers for honoring the platform's reduce-motion setting.
///
/// Every animated widget in the kit checks [reduceMotion] and either stops
/// looping effects (glitch, scan sweep, indeterminate shimmer) or shortens
/// transitions to zero.
abstract final class CyberMotion {
  /// Whether the user asked the platform to reduce or disable animations.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Returns [duration], or [Duration.zero] when motion is reduced.
  static Duration duration(BuildContext context, Duration duration) =>
      reduceMotion(context) ? Duration.zero : duration;
}
