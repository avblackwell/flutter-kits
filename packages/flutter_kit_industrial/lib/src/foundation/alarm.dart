import 'process_limits.dart';

/// How urgent an alarm or message is, from least to most severe.
enum AlarmSeverity {
  /// Informational; no operator action required.
  advisory('Advisory'),

  /// Abnormal condition that needs attention.
  warning('Warning'),

  /// Abnormal condition that needs prompt action.
  alarm('Alarm'),

  /// Safety-relevant condition that needs immediate action.
  critical('Critical');

  const AlarmSeverity(this.label);

  /// Human-readable name, used in semantics labels.
  final String label;

  /// The severity that corresponds to a [LimitState], or null when normal.
  static AlarmSeverity? fromLimitState(LimitState state) => switch (state) {
    LimitState.normal => null,
    LimitState.low || LimitState.high => AlarmSeverity.warning,
    LimitState.lowLow || LimitState.highHigh => AlarmSeverity.alarm,
  };
}

/// Lifecycle of an annunciated condition, following the usual
/// ring-back sequence used on alarm annunciators.
enum AnnunciatorState {
  /// Condition is clear and has been acknowledged.
  normal,

  /// Condition is active and has not been acknowledged (fast flash).
  activeUnacknowledged,

  /// Condition is active and acknowledged (steady on).
  activeAcknowledged,

  /// Condition has cleared but the clear was not acknowledged (slow flash).
  clearedUnacknowledged;

  /// Whether the window should be lit at all.
  bool get isLit => this != normal;

  /// Whether the window should flash.
  bool get flashes =>
      this == activeUnacknowledged || this == clearedUnacknowledged;
}
