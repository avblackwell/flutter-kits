import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

/// A tiny fake plant so the gallery shows live values crossing limits.
class PlantSimulation extends ChangeNotifier {
  PlantSimulation({this.tick = const Duration(milliseconds: 500)});

  final Duration tick;
  final math.Random _rng = math.Random(7);
  Timer? _timer;
  double _t = 0;

  static const ProcessLimits pressureLimits = ProcessLimits(
    low: 3,
    high: 11,
    highHigh: 13.5,
  );
  static const ProcessLimits temperatureLimits = ProcessLimits(
    high: 95,
    highHigh: 115,
  );
  static const ProcessLimits levelLimits = ProcessLimits(
    lowLow: 10,
    low: 20,
    high: 80,
    highHigh: 92,
  );
  static const int historyLength = 120;

  double pressure = 7;
  double temperature = 72;
  double level = 55;
  double flow = 140;
  double load = 0.55;
  double pressureSetpoint = 8;
  bool running = true;

  final ListQueue<double?> pressureHistory = ListQueue<double?>();
  final ListQueue<double?> temperatureHistory = ListQueue<double?>();
  final ListQueue<double?> levelHistory = ListQueue<double?>();
  final ListQueue<double?> setpointHistory = ListQueue<double?>();

  final List<ActiveAlarm> alarms = <ActiveAlarm>[];

  void start() {
    _timer ??= Timer.periodic(tick, (_) => step());
    for (int i = 0; i < historyLength; i++) {
      step(notify: false);
    }
    notifyListeners();
  }

  void step({bool notify = true}) {
    _t += 0.08;
    double noise(double a) => (_rng.nextDouble() - 0.5) * a;
    final double drive = running ? 1 : 0;
    pressure =
        (pressureSetpoint + 3.6 * math.sin(_t * 0.9) * drive + noise(0.4))
            .clamp(0, 16);
    if (!running) pressure = math.max(0, pressure * 0.2);
    temperature = (78 + 22 * math.sin(_t * 0.35 + 1) * drive + noise(1.2))
        .clamp(0, 150);
    level = (52 + 36 * math.sin(_t * 0.22) + noise(1)).clamp(0, 100);
    flow = running ? (150 + 40 * math.sin(_t * 0.6) + noise(6)) : 0;
    load = running
        ? (0.6 + 0.3 * math.sin(_t * 0.5) + noise(0.04)).clamp(0, 1)
        : 0;
    _push(pressureHistory, pressure);
    _push(temperatureHistory, temperature);
    _push(levelHistory, level);
    _push(setpointHistory, pressureSetpoint);
    _evaluate(
      'PT-101',
      'Discharge pressure',
      pressureLimits.evaluate(pressure),
    );
    _evaluate(
      'TT-204',
      'Bearing temperature',
      temperatureLimits.evaluate(temperature),
    );
    _evaluate('LT-310', 'Feed tank level', levelLimits.evaluate(level));
    if (notify) notifyListeners();
  }

  void _push(ListQueue<double?> q, double v) {
    q.addLast(v);
    while (q.length > historyLength) {
      q.removeFirst();
    }
  }

  void _evaluate(String tag, String what, LimitState state) {
    final AlarmSeverity? sev = AlarmSeverity.fromLimitState(state);
    final int i = alarms.indexWhere((ActiveAlarm a) => a.tag == tag);
    if (sev == null) {
      // Acknowledged alarms clear themselves when the value returns.
      if (i >= 0 && alarms[i].acknowledged) alarms.removeAt(i);
      return;
    }
    final String message =
        '$what ${switch (state) {
          LimitState.high => 'high',
          LimitState.highHigh => 'high-high',
          LimitState.low => 'low',
          LimitState.lowLow => 'low-low',
          LimitState.normal => '',
        }}';
    if (i < 0) {
      alarms.insert(
        0,
        ActiveAlarm(
          tag: tag,
          message: message,
          severity: sev,
          raisedAt: DateTime.now(),
        ),
      );
    } else if (alarms[i].severity.index < sev.index) {
      alarms[i] = ActiveAlarm(
        tag: tag,
        message: message,
        severity: sev,
        raisedAt: DateTime.now(),
      );
    }
  }

  void acknowledge(String tag) {
    final int i = alarms.indexWhere((ActiveAlarm a) => a.tag == tag);
    if (i >= 0) alarms[i] = alarms[i].copyAcknowledged();
    notifyListeners();
  }

  void setRunning(bool value) {
    running = value;
    notifyListeners();
  }

  void setSetpoint(double v) {
    pressureSetpoint = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

@immutable
class ActiveAlarm {
  const ActiveAlarm({
    required this.tag,
    required this.message,
    required this.severity,
    required this.raisedAt,
    this.acknowledged = false,
  });

  final String tag;
  final String message;
  final AlarmSeverity severity;
  final DateTime raisedAt;
  final bool acknowledged;

  ActiveAlarm copyAcknowledged() => ActiveAlarm(
    tag: tag,
    message: message,
    severity: severity,
    raisedAt: raisedAt,
    acknowledged: true,
  );
}
