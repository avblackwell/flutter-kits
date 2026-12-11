import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';
import '../simulation.dart';

class GaugesPage extends StatelessWidget {
  const GaugesPage({super.key, required this.plant});

  final PlantSimulation plant;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: plant,
      builder: (BuildContext context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Specimen(
            title: 'Radial gauges',
            note: 'Limit bands, setpoint marker, and a readout that adds a text tag (HI, HH, LO, LL) when out of limits. A null value means bad quality.',
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              children: <Widget>[
                RadialGauge(
                  value: plant.pressure,
                  max: 16,
                  limits: PlantSimulation.pressureLimits,
                  setpoint: plant.pressureSetpoint,
                  label: 'Live',
                  unit: 'bar',
                  majorTicks: 8,
                  minorTicks: 1,
                  size: 180,
                ),
                const RadialGauge(
                  value: 118,
                  max: 150,
                  limits: PlantSimulation.temperatureLimits,
                  label: 'Over HH',
                  unit: '°C',
                  fractionDigits: 0,
                  majorTicks: 6,
                  size: 180,
                ),
                const RadialGauge(
                  value: 1450,
                  max: 3000,
                  label: 'Speed',
                  unit: 'rpm',
                  fractionDigits: 0,
                  majorTicks: 6,
                  sweepDegrees: 240,
                  size: 180,
                ),
                const RadialGauge(
                  value: null,
                  label: 'No data',
                  unit: 'kPa',
                  size: 140,
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Linear gauges',
            child: Wrap(
              spacing: 32,
              runSpacing: 24,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: <Widget>[
                LinearGauge(
                  value: plant.level,
                  limits: PlantSimulation.levelLimits,
                  label: 'Tank T-3',
                  unit: '%',
                  setpoint: 50,
                ),
                const LinearGauge(
                  value: 12,
                  label: 'Tank T-4',
                  unit: '%',
                  limits: PlantSimulation.levelLimits,
                ),
                LinearGauge(
                  value: plant.flow,
                  max: 250,
                  axis: Axis.horizontal,
                  length: 280,
                  label: 'Flow FT-115',
                  unit: 'm³/h',
                  fractionDigits: 0,
                  limits: const ProcessLimits(high: 210),
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Trends',
            child: TrendChart(
              label: 'Reactor',
              min: 0,
              max: 150,
              limits: PlantSimulation.temperatureLimits,
              timeLabel: 'Last 60 s',
              series: <TrendSeries>[
                TrendSeries(
                  label: 'TT-204 temperature (°C)',
                  values: plant.temperatureHistory.toList(),
                ),
                TrendSeries(
                  label: 'LT-310 level (%)',
                  values: plant.levelHistory.toList(),
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Process variable list with sparklines',
            child: Column(
              children: <Widget>[
                ProcessVariableTile(
                  tag: 'PT-101',
                  description: 'Discharge pressure',
                  value: plant.pressure,
                  unit: 'bar',
                  fractionDigits: 2,
                  limits: PlantSimulation.pressureLimits,
                  trend: TrendChart(
                    compact: true,
                    min: 0,
                    max: 16,
                    height: 28,
                    limits: PlantSimulation.pressureLimits,
                    series: <TrendSeries>[
                      TrendSeries(
                        label: 'PT-101',
                        values: plant.pressureHistory.toList(),
                      ),
                    ],
                  ),
                ),
                ProcessVariableTile(
                  tag: 'TT-204',
                  description: 'Bearing temperature',
                  value: plant.temperature,
                  unit: '°C',
                  limits: PlantSimulation.temperatureLimits,
                  trend: TrendChart(
                    compact: true,
                    min: 0,
                    max: 150,
                    height: 28,
                    limits: PlantSimulation.temperatureLimits,
                    series: <TrendSeries>[
                      TrendSeries(
                        label: 'TT-204',
                        values: plant.temperatureHistory.toList(),
                      ),
                    ],
                  ),
                ),
                ProcessVariableTile(
                  tag: 'LT-310',
                  description: 'Feed tank level',
                  value: plant.level,
                  unit: '%',
                  limits: PlantSimulation.levelLimits,
                  trend: TrendChart(
                    compact: true,
                    min: 0,
                    max: 100,
                    height: 28,
                    limits: PlantSimulation.levelLimits,
                    series: <TrendSeries>[
                      TrendSeries(
                        label: 'LT-310',
                        values: plant.levelHistory.toList(),
                      ),
                    ],
                  ),
                ),
                const ProcessVariableTile(
                  tag: 'AT-402',
                  description: 'pH, comms lost',
                  value: null,
                  unit: 'pH',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
