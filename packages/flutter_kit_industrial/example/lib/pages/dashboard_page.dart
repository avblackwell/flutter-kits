import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';
import '../simulation.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.plant});

  final PlantSimulation plant;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return ListenableBuilder(
      listenable: plant,
      builder: (BuildContext context, _) {
        final ActiveAlarm? top = plant.alarms.isEmpty
            ? null
            : plant.alarms.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (top != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AlarmBanner(
                  severity: top.severity,
                  tag: top.tag,
                  message: top.message,
                  timestamp: top.raisedAt,
                  acknowledged: top.acknowledged,
                  onAcknowledge: () => plant.acknowledge(top.tag),
                ),
              ),
            Specimen(
              title: 'Pump station P-101',
              note: 'Live simulated values. Greys mean normal; amber and red appear only when a value crosses a limit.',
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  RadialGauge(
                    value: plant.pressure,
                    max: 16,
                    limits: PlantSimulation.pressureLimits,
                    setpoint: plant.pressureSetpoint,
                    label: 'PT-101',
                    unit: 'bar',
                    majorTicks: 8,
                    minorTicks: 1,
                  ),
                  RadialGauge(
                    value: plant.temperature,
                    max: 150,
                    limits: PlantSimulation.temperatureLimits,
                    label: 'TT-204',
                    unit: '°C',
                    fractionDigits: 0,
                    majorTicks: 6,
                  ),
                  LinearGauge(
                    value: plant.level,
                    limits: PlantSimulation.levelLimits,
                    setpoint: 50,
                    label: 'LT-310',
                    unit: '%',
                    length: 180,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      StackLight(
                        label: 'P-101 status',
                        tiers: <StackLightTier>[
                          StackLightTier(
                            color: t.alarm,
                            label: 'Fault',
                            on: plant.alarms.any(
                              (ActiveAlarm a) =>
                                  a.severity.index >= AlarmSeverity.alarm.index,
                            ),
                            flashing: plant.alarms.any(
                              (ActiveAlarm a) => !a.acknowledged,
                            ),
                          ),
                          StackLightTier(
                            color: t.warning,
                            label: 'Warning',
                            on: plant.alarms.isNotEmpty,
                          ),
                          StackLightTier(
                            color: t.running,
                            label: 'Running',
                            on: plant.running,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Specimen(
              title: 'Process values',
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                children: <Widget>[
                  ProcessValueReadout(
                    tag: 'PT-101',
                    description: 'Discharge',
                    value: plant.pressure,
                    unit: 'bar',
                    limits: PlantSimulation.pressureLimits,
                    fractionDigits: 2,
                  ),
                  ProcessValueReadout(
                    tag: 'TT-204',
                    description: 'Bearing',
                    value: plant.temperature,
                    unit: '°C',
                    limits: PlantSimulation.temperatureLimits,
                  ),
                  ProcessValueReadout(
                    tag: 'FT-115',
                    description: 'Flow',
                    value: plant.flow,
                    unit: 'm³/h',
                    fractionDigits: 0,
                  ),
                  const ProcessValueReadout(
                    tag: 'AT-402',
                    description: 'pH (comms lost)',
                    value: null,
                  ),
                ],
              ),
            ),
            Specimen(
              title: 'Discharge pressure trend',
              child: TrendChart(
                label: 'PT-101',
                unit: 'bar',
                min: 0,
                max: 16,
                limits: PlantSimulation.pressureLimits,
                timeLabel: 'Last 60 s',
                series: <TrendSeries>[
                  TrendSeries(
                    label: 'Pressure',
                    values: plant.pressureHistory.toList(),
                  ),
                  TrendSeries(
                    label: 'Setpoint',
                    values: plant.setpointHistory.toList(),
                    dashed: true,
                  ),
                ],
              ),
            ),
            Specimen(
              title: 'Motor load',
              child: SegmentedProgressBar(
                label: 'M-101 load',
                value: plant.load,
                segments: 30,
                warningFrom: 0.75,
                alarmFrom: 0.9,
              ),
            ),
          ],
        );
      },
    );
  }
}
