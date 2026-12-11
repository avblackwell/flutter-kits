import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('IndicatorLamp announces label and state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: <Widget>[
            IndicatorLamp(on: true, label: 'Pump running'),
            IndicatorLamp(on: false, label: 'Heater'),
            IndicatorLamp(on: true, flashing: true, label: 'Fault'),
          ],
        ),
        disableAnimations: true,
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pump running')),
      isSemantics(value: 'on'),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Heater')),
      isSemantics(value: 'off'),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fault')),
      isSemantics(value: 'flashing'),
    );
    handle.dispose();
  });

  testWidgets('flashing settles when reduced motion is requested', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: <Widget>[
            IndicatorLamp(on: true, flashing: true, label: 'Fault'),
            AlarmBanner(severity: AlarmSeverity.alarm, message: 'High'),
            SizedBox(width: 300, child: SegmentedProgressBar()),
          ],
        ),
        disableAnimations: true,
      ),
    );
    // Would time out if any animation kept repeating.
    await tester.pumpAndSettle();
  });

  testWidgets('flashing runs normally and stops on dispose', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(const IndicatorLamp(on: true, flashing: true, label: 'Fault')),
    );
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpWidget(
      host(const IndicatorLamp(on: true, label: 'Fault')),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('RadialGauge reports value, unit and limit state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: <Widget>[
            RadialGauge(
              value: 14,
              max: 16,
              label: 'PT-101',
              unit: 'bar',
              limits: ProcessLimits(high: 11, highHigh: 13.5),
              size: 120,
            ),
            RadialGauge(value: null, label: 'Lost', unit: 'bar', size: 120),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('PT-101')),
      isSemantics(value: '14.0 bar, highHigh limit', isReadOnly: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Lost')),
      isSemantics(value: 'no data'),
    );
    handle.dispose();
  });

  testWidgets('LinearGauge shows limit tag text, horizontal and vertical', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Row(
          children: <Widget>[
            LinearGauge(
              value: 12,
              label: 'Tank',
              unit: '%',
              limits: ProcessLimits(lowLow: 10, low: 20),
            ),
            LinearGauge(
              value: 50,
              axis: Axis.horizontal,
              length: 200,
              label: 'Flow',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('12.0 % LO'), findsOneWidget);
    expect(find.text('50.0'), findsOneWidget);
  });

  testWidgets('ProcessValueReadout uses text tags, not only color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: <Widget>[
            ProcessValueReadout(
              tag: 'TT-1',
              value: 120,
              unit: '°C',
              limits: ProcessLimits(high: 95, highHigh: 115),
            ),
            ProcessValueReadout(tag: 'AT-2', value: null),
          ],
        ),
      ),
    );
    expect(find.text('HH'), findsOneWidget);
    expect(find.text('120.0'), findsOneWidget);
    expect(find.text('----'), findsOneWidget);
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('AT-2')),
      isSemantics(value: 'no data'),
    );
    handle.dispose();
  });

  testWidgets('SevenSegmentDisplay exposes its text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(const SevenSegmentDisplay(text: '12.34', digits: 6)),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('12.34'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TrendChart tolerates gaps and summarises the primary series', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 500,
          child: TrendChart(
            label: 'Pressure',
            unit: 'bar',
            min: 0,
            max: 10,
            limits: ProcessLimits(high: 8),
            series: <TrendSeries>[
              TrendSeries(
                label: 'PV',
                values: <double?>[1, 2, null, double.nan, 4, 9],
              ),
              TrendSeries(
                label: 'SP',
                values: <double?>[5, 5, 5, 5, 5, 5],
                dashed: true,
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pressure')),
      isSemantics(value: 'latest 9.0 bar, minimum 1.0 bar, maximum 9.0 bar'),
    );
    handle.dispose();
  });

  testWidgets('AlarmBanner acknowledges and clears', (
    WidgetTester tester,
  ) async {
    bool acked = false;
    bool cleared = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SizedBox(
            width: 700,
            child: AlarmBanner(
              severity: AlarmSeverity.critical,
              tag: 'GD-07',
              message: 'Gas detected',
              acknowledged: acked,
              onAcknowledge: () => setState(() => acked = true),
              onDismiss: () => cleared = true,
            ),
          ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('Critical, GD-07: Gas detected'),
      ),
      isSemantics(value: 'unacknowledged', isLiveRegion: true),
    );
    await tester.tap(find.text('ACK'));
    await tester.pump();
    expect(acked, isTrue);
    await tester.tap(find.text('CLEAR'));
    expect(cleared, isTrue);
    handle.dispose();
  });

  testWidgets('AnnunciatorPanel reports window presses and states', (
    WidgetTester tester,
  ) async {
    int? pressed;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 600,
          child: AnnunciatorPanel(
            columns: 2,
            onWindowPressed: (int i) => pressed = i,
            windows: const <AnnunciatorWindow>[
              AnnunciatorWindow(legend: 'Low oil'),
              AnnunciatorWindow(
                legend: 'High temp',
                state: AnnunciatorState.activeAcknowledged,
              ),
              AnnunciatorWindow(legend: 'Seal leak'),
            ],
          ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('High temp')),
      isSemantics(value: 'active, acknowledged'),
    );
    await tester.tap(find.text('SEAL LEAK'));
    expect(pressed, 2);
    handle.dispose();
  });

  testWidgets('StackLight exposes each tier', (WidgetTester tester) async {
    await tester.pumpWidget(
      host(
        const StackLight(
          label: 'Line 1',
          tiers: <StackLightTier>[
            StackLightTier(color: Color(0xFFFF0000), label: 'Fault'),
            StackLightTier(color: Color(0xFF00FF00), label: 'Run', on: true),
          ],
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Run')),
      isSemantics(value: 'on'),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fault')),
      isSemantics(value: 'off'),
    );
    handle.dispose();
  });

  testWidgets('SegmentedProgressBar reports percent', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 300,
          child: SegmentedProgressBar(value: 0.42, label: 'Batch'),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Batch')),
      isSemantics(value: '42%'),
    );
    handle.dispose();
  });

  testWidgets('ProcessVariableTile shows tag and value', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 600,
          child: ProcessVariableTile(
            tag: 'PT-1',
            value: 3.25,
            unit: 'bar',
            fractionDigits: 2,
            limits: ProcessLimits(low: 4),
          ),
        ),
      ),
    );
    expect(find.text('3.25'), findsOneWidget);
    expect(find.text('LO'), findsOneWidget);
  });
}
