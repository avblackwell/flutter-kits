import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';

class IndicatorsPage extends StatefulWidget {
  const IndicatorsPage({super.key});

  @override
  State<IndicatorsPage> createState() => _IndicatorsPageState();
}

class _IndicatorsPageState extends State<IndicatorsPage> {
  int _counter = 1234;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Specimen(
          title: 'Indicator lamps',
          note: 'Every lamp announces its label and state (on, off or flashing). Flashing stops when the OS asks for reduced motion.',
          child: Wrap(
            spacing: 28,
            runSpacing: 16,
            children: <Widget>[
              IndicatorLamp(on: true, color: t.running, label: 'Running'),
              IndicatorLamp(on: true, color: t.warning, label: 'Warning'),
              IndicatorLamp(
                on: true,
                color: t.alarm,
                label: 'Fault',
                flashing: true,
              ),
              IndicatorLamp(on: true, color: t.advisory, label: 'Remote'),
              const IndicatorLamp(
                on: true,
                color: Color(0xFFF4F1E8),
                label: 'Power',
              ),
              const IndicatorLamp(on: false, label: 'Standby'),
              IndicatorLamp(
                on: true,
                color: t.running,
                size: 36,
                label: 'Large',
                showLabel: false,
              ),
            ],
          ),
        ),
        Specimen(
          title: 'Stack lights',
          child: Wrap(
            spacing: 40,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: <Widget>[
              StackLight(
                label: 'Line 1',
                tiers: <StackLightTier>[
                  StackLightTier(color: t.alarm, label: 'Fault'),
                  StackLightTier(color: t.warning, label: 'Attention'),
                  StackLightTier(color: t.running, label: 'Running', on: true),
                ],
              ),
              StackLight(
                label: 'Line 2',
                tiers: <StackLightTier>[
                  StackLightTier(
                    color: t.alarm,
                    label: 'Fault',
                    on: true,
                    flashing: true,
                  ),
                  StackLightTier(
                    color: t.warning,
                    label: 'Attention',
                    on: true,
                  ),
                  StackLightTier(color: t.running, label: 'Running'),
                  StackLightTier(
                    color: t.advisory,
                    label: 'Material call',
                    on: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        Specimen(
          title: 'Seven-segment displays',
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _Tappable(
                onTap: () => setState(() => _counter++),
                child: SevenSegmentDisplay(
                  text: '$_counter',
                  digits: 6,
                  semanticLabel: 'Counter $_counter',
                ),
              ),
              const SevenSegmentDisplay(text: '12:45', height: 32),
              SevenSegmentDisplay(text: '-3.14', height: 32, color: t.warning),
              SevenSegmentDisplay(text: 'Err 4', height: 32, color: t.alarm),
              const SevenSegmentDisplay(text: 'HOLd', height: 24),
            ],
          ),
        ),
        Specimen(
          title: 'Nameplates and hazard markings',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Wrap(
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  Nameplate('Main isolator'),
                  Nameplate('Feed pump P-101'),
                  Nameplate('Do not operate', color: Color(0xFFB3261E)),
                ],
              ),
              const SizedBox(height: 16),
              const HazardStripe(height: 16),
              const SizedBox(height: 16),
              SizedBox(
                height: 90,
                child: Row(
                  children: <Widget>[
                    const Expanded(
                      child: IndustrialPanel(
                        child: Center(child: Text('Raised plate')),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: IndustrialPanel(
                        raised: false,
                        screws: false,
                        child: Center(
                          child: Text('Recessed well', style: t.bodyStyle),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tiny tap wrapper for the demo counter (kept local to the example).
class _Tappable extends StatelessWidget {
  const _Tappable({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(onTap: onTap, child: child),
  );
}
