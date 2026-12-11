import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';
import '../simulation.dart';

class AlarmsPage extends StatefulWidget {
  const AlarmsPage({super.key, required this.plant});

  final PlantSimulation plant;

  @override
  State<AlarmsPage> createState() => _AlarmsPageState();
}

class _AlarmsPageState extends State<AlarmsPage> {
  final DateTime _now = DateTime(2026, 12, 11, 14, 32, 7);
  final Set<AlarmSeverity> _acked = <AlarmSeverity>{AlarmSeverity.advisory};
  final Set<AlarmSeverity> _cleared = <AlarmSeverity>{};

  late final List<AnnunciatorWindow> _windows = <AnnunciatorWindow>[
    const AnnunciatorWindow(
      legend: 'Lube oil press low',
      state: AnnunciatorState.activeUnacknowledged,
    ),
    const AnnunciatorWindow(
      legend: 'Bearing temp high',
      severity: AlarmSeverity.warning,
      state: AnnunciatorState.activeAcknowledged,
    ),
    const AnnunciatorWindow(legend: 'Vibration high'),
    const AnnunciatorWindow(
      legend: 'Seal leak',
      severity: AlarmSeverity.critical,
      state: AnnunciatorState.clearedUnacknowledged,
    ),
    const AnnunciatorWindow(
      legend: 'Filter dP high',
      severity: AlarmSeverity.warning,
    ),
    const AnnunciatorWindow(legend: 'Motor overload'),
    const AnnunciatorWindow(
      legend: 'Remote control',
      severity: AlarmSeverity.advisory,
      state: AnnunciatorState.activeAcknowledged,
    ),
    const AnnunciatorWindow(
      legend: 'Comms fault',
      severity: AlarmSeverity.warning,
    ),
  ];

  /// Steps a window through the ring-back sequence:
  /// normal → new (fast flash) → acknowledged (steady) → cleared (slow flash) → normal.
  void _cycle(int i) {
    final AnnunciatorWindow w = _windows[i];
    final AnnunciatorState next = switch (w.state) {
      AnnunciatorState.normal => AnnunciatorState.activeUnacknowledged,
      AnnunciatorState.activeUnacknowledged =>
        AnnunciatorState.activeAcknowledged,
      AnnunciatorState.activeAcknowledged =>
        AnnunciatorState.clearedUnacknowledged,
      AnnunciatorState.clearedUnacknowledged => AnnunciatorState.normal,
    };
    setState(
      () => _windows[i] = AnnunciatorWindow(
        legend: w.legend,
        severity: w.severity,
        state: next,
      ),
    );
  }

  static const Map<AlarmSeverity, (String, String)> _samples =
      <AlarmSeverity, (String, String)>{
        AlarmSeverity.advisory: ('HV-12', 'Valve in local control'),
        AlarmSeverity.warning: ('TT-204', 'Bearing temperature high'),
        AlarmSeverity.alarm: ('PT-101', 'Discharge pressure high-high'),
        AlarmSeverity.critical: (
          'GD-07',
          'Gas detected, zone 2. Evacuate area',
        ),
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Specimen(
          title: 'Live alarms from the simulation',
          child: ListenableBuilder(
            listenable: widget.plant,
            builder: (BuildContext context, _) => widget.plant.alarms.isEmpty
                ? const Text('No active alarms.')
                : Column(
                    spacing: 8,
                    children: <Widget>[
                      for (final ActiveAlarm a in widget.plant.alarms)
                        AlarmBanner(
                          severity: a.severity,
                          tag: a.tag,
                          message: a.message,
                          timestamp: a.raisedAt,
                          acknowledged: a.acknowledged,
                          onAcknowledge: () => widget.plant.acknowledge(a.tag),
                        ),
                    ],
                  ),
          ),
        ),
        Specimen(
          title: 'Alarm banners by severity',
          note:
              'Unacknowledged banners flash. Acknowledge with ACK, then clear.',
          child: Column(
            spacing: 8,
            children: <Widget>[
              for (final AlarmSeverity s in AlarmSeverity.values)
                if (!_cleared.contains(s))
                  AlarmBanner(
                    severity: s,
                    tag: _samples[s]!.$1,
                    message: _samples[s]!.$2,
                    timestamp: _now,
                    acknowledged: _acked.contains(s),
                    onAcknowledge: () => setState(() => _acked.add(s)),
                    onDismiss: () => setState(() => _cleared.add(s)),
                  ),
              if (_cleared.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IndustrialButton(
                    onPressed: () => setState(() {
                      _cleared.clear();
                      _acked
                        ..clear()
                        ..add(AlarmSeverity.advisory);
                    }),
                    label: 'Restore samples',
                  ),
                ),
            ],
          ),
        ),
        Specimen(
          title: 'Annunciator',
          note: 'Tap a window to step it through the sequence: new (fast flash), acknowledged (steady), cleared (slow flash), normal.',
          child: AnnunciatorPanel(windows: _windows, onWindowPressed: _cycle),
        ),
      ],
    );
  }
}
