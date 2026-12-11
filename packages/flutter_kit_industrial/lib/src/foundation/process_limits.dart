import 'package:flutter/foundation.dart';

/// Where a process value sits relative to its configured [ProcessLimits].
enum LimitState {
  /// Inside all limits.
  normal(''),

  /// At or below the low limit but above low-low.
  low('LO'),

  /// At or above the high limit but below high-high.
  high('HI'),

  /// At or below the low-low (trip) limit.
  lowLow('LL'),

  /// At or above the high-high (trip) limit.
  highHigh('HH');

  const LimitState(this.shortLabel);

  /// A short text tag (for example `HI`) so the state is never conveyed by
  /// color alone.
  final String shortLabel;

  /// Whether the value is past a warning (low or high) limit.
  bool get isWarning => this == low || this == high;

  /// Whether the value is past a trip (low-low or high-high) limit.
  bool get isAlarm => this == lowLow || this == highHigh;

  /// Whether the value is outside any limit.
  bool get isAbnormal => this != normal;
}

/// Operating limits for a process variable.
///
/// Any limit may be null when it is not configured. When set, limits must be
/// ordered `lowLow <= low < high <= highHigh`.
@immutable
class ProcessLimits {
  /// Creates a set of process limits.
  const ProcessLimits({this.lowLow, this.low, this.high, this.highHigh})
    : assert(
        lowLow == null || low == null || lowLow <= low,
        'lowLow must not exceed low',
      ),
      assert(
        high == null || highHigh == null || high <= highHigh,
        'high must not exceed highHigh',
      ),
      assert(
        low == null || high == null || low < high,
        'low must be less than high',
      );

  /// No limits configured; every value is [LimitState.normal].
  static const ProcessLimits none = ProcessLimits();

  /// The low-low (trip) limit.
  final double? lowLow;

  /// The low (warning) limit.
  final double? low;

  /// The high (warning) limit.
  final double? high;

  /// The high-high (trip) limit.
  final double? highHigh;

  /// Classifies [value] against these limits. Trip limits win over warnings.
  LimitState evaluate(double value) {
    if (value.isNaN) return LimitState.normal;
    if (highHigh case final hh? when value >= hh) return LimitState.highHigh;
    if (lowLow case final ll? when value <= ll) return LimitState.lowLow;
    if (high case final h? when value >= h) return LimitState.high;
    if (low case final l? when value <= l) return LimitState.low;
    return LimitState.normal;
  }

  @override
  bool operator ==(Object other) =>
      other is ProcessLimits &&
      other.lowLow == lowLow &&
      other.low == low &&
      other.high == high &&
      other.highHigh == highHigh;

  @override
  int get hashCode => Object.hash(lowLow, low, high, highHigh);

  @override
  String toString() =>
      'ProcessLimits(lowLow: $lowLow, low: $low, high: $high, highHigh: $highHigh)';
}
