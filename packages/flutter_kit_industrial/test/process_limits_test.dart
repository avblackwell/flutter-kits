import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ProcessLimits limits = ProcessLimits(
    lowLow: 5,
    low: 10,
    high: 90,
    highHigh: 95,
  );

  test('evaluates each band, trip limits winning', () {
    expect(limits.evaluate(50), LimitState.normal);
    expect(limits.evaluate(10), LimitState.low);
    expect(limits.evaluate(4), LimitState.lowLow);
    expect(limits.evaluate(90), LimitState.high);
    expect(limits.evaluate(99), LimitState.highHigh);
    expect(limits.evaluate(double.nan), LimitState.normal);
  });

  test('partial limits only flag what is configured', () {
    const ProcessLimits highOnly = ProcessLimits(high: 3);
    expect(highOnly.evaluate(-1000), LimitState.normal);
    expect(highOnly.evaluate(3.1), LimitState.high);
    expect(ProcessLimits.none.evaluate(1e9), LimitState.normal);
  });

  test('state helpers and short labels', () {
    expect(LimitState.high.isWarning, isTrue);
    expect(LimitState.highHigh.isAlarm, isTrue);
    expect(LimitState.normal.isAbnormal, isFalse);
    expect(LimitState.lowLow.shortLabel, 'LL');
  });

  test('maps limit states to alarm severities', () {
    expect(AlarmSeverity.fromLimitState(LimitState.normal), isNull);
    expect(AlarmSeverity.fromLimitState(LimitState.low), AlarmSeverity.warning);
    expect(
      AlarmSeverity.fromLimitState(LimitState.highHigh),
      AlarmSeverity.alarm,
    );
  });

  test('rejects misordered limits', () {
    expect(() => ProcessLimits(low: 10, high: 5), throwsAssertionError);
  });

  test('value equality', () {
    expect(const ProcessLimits(high: 1), const ProcessLimits(high: 1));
    expect(
      const ProcessLimits(high: 1).hashCode,
      const ProcessLimits(high: 1).hashCode,
    );
  });

  test('annunciator state helpers', () {
    expect(AnnunciatorState.normal.isLit, isFalse);
    expect(AnnunciatorState.activeAcknowledged.flashes, isFalse);
    expect(AnnunciatorState.clearedUnacknowledged.flashes, isTrue);
  });
}
