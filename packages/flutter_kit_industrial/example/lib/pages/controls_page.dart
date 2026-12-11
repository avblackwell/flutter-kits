import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';
import '../simulation.dart';

enum Hoa { hand, off, auto }

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key, required this.plant});

  final PlantSimulation plant;

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  bool _mainPower = true;
  bool _heater = false;
  bool _eStop = false;
  Hoa _hoa = Hoa.auto;
  int _speed = 2;
  bool _alarmHorn = true;
  bool _logging = false;
  String _mode = 'auto';
  String _lastCommand = 'None';

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return ListenableBuilder(
      listenable: widget.plant,
      builder: (BuildContext context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Specimen(
            title: 'Push buttons',
            note: 'Last command: $_lastCommand',
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                IndustrialButton(
                  onPressed: () => setState(() => _lastCommand = 'Reset'),
                  label: 'Reset',
                ),
                IndustrialButton(
                  onPressed: () => setState(() => _lastCommand = 'Apply'),
                  label: 'Apply',
                  variant: IndustrialButtonVariant.primary,
                ),
                IndustrialButton(
                  onPressed: () => setState(() => _lastCommand = 'Start'),
                  label: 'Start',
                  variant: IndustrialButtonVariant.start,
                ),
                IndustrialButton(
                  onPressed: () => setState(() => _lastCommand = 'Stop'),
                  label: 'Stop',
                  variant: IndustrialButtonVariant.stop,
                ),
                const IndustrialButton(onPressed: null, label: 'Disabled'),
              ],
            ),
          ),
          Specimen(
            title: 'Motor starter',
            note: 'Illuminated pilot buttons drive the simulated pump on the dashboard.',
            child: Wrap(
              spacing: 28,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: <Widget>[
                PilotButton(
                  label: 'Start',
                  legend: 'I',
                  color: t.running,
                  lit: widget.plant.running,
                  onPressed: _eStop
                      ? null
                      : () => widget.plant.setRunning(true),
                ),
                PilotButton(
                  label: 'Stop',
                  legend: 'O',
                  color: t.alarm,
                  lit: !widget.plant.running,
                  onPressed: () => widget.plant.setRunning(false),
                ),
                EmergencyStopButton(
                  engaged: _eStop,
                  onChanged: (bool v) {
                    setState(() => _eStop = v);
                    if (v) widget.plant.setRunning(false);
                  },
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Rocker and selector switches',
            child: Wrap(
              spacing: 32,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: <Widget>[
                RockerSwitch(
                  value: _mainPower,
                  label: 'Main power',
                  onChanged: (bool v) => setState(() => _mainPower = v),
                ),
                RockerSwitch(
                  value: _heater,
                  label: 'Heater',
                  litColor: t.warning,
                  onChanged: _mainPower
                      ? (bool v) => setState(() => _heater = v)
                      : null,
                ),
                const RockerSwitch(
                  value: false,
                  label: 'Locked out',
                  onChanged: null,
                ),
                SelectorSwitch<Hoa>(
                  label: 'P-101 mode',
                  value: _hoa,
                  positions: const <SelectorPosition<Hoa>>[
                    SelectorPosition<Hoa>(value: Hoa.hand, label: 'Hand'),
                    SelectorPosition<Hoa>(value: Hoa.off, label: 'Off'),
                    SelectorPosition<Hoa>(value: Hoa.auto, label: 'Auto'),
                  ],
                  onChanged: (Hoa v) => setState(() => _hoa = v),
                ),
                SelectorSwitch<int>(
                  label: 'Fan speed',
                  value: _speed,
                  positions: const <SelectorPosition<int>>[
                    SelectorPosition<int>(value: 0, label: '0'),
                    SelectorPosition<int>(value: 1, label: '1'),
                    SelectorPosition<int>(value: 2, label: '2'),
                    SelectorPosition<int>(value: 3, label: '3'),
                  ],
                  onChanged: (int v) => setState(() => _speed = v),
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Checkboxes and radio buttons',
            child: Wrap(
              spacing: 48,
              runSpacing: 16,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    IndustrialCheckbox(
                      value: _alarmHorn,
                      label: 'Sound horn on alarm',
                      onChanged: (bool? v) => setState(() => _alarmHorn = v!),
                    ),
                    IndustrialCheckbox(
                      value: _logging,
                      label: 'Log to historian',
                      onChanged: (bool? v) => setState(() => _logging = v!),
                    ),
                    IndustrialCheckbox(
                      value: _alarmHorn && _logging
                          ? true
                          : (!_alarmHorn && !_logging ? false : null),
                      tristate: true,
                      label: 'All options (mixed state)',
                      onChanged: (bool? v) => setState(() {
                        _alarmHorn = v ?? false;
                        _logging = v ?? false;
                      }),
                    ),
                    const IndustrialCheckbox(
                      value: true,
                      label: 'Disabled',
                      onChanged: null,
                    ),
                  ],
                ),
                IndustrialRadioGroup<String>(
                  value: _mode,
                  onChanged: (String v) => setState(() => _mode = v),
                  options: const <IndustrialRadioOption<String>>[
                    IndustrialRadioOption<String>(
                      value: 'manual',
                      label: 'Manual',
                    ),
                    IndustrialRadioOption<String>(
                      value: 'auto',
                      label: 'Automatic',
                    ),
                    IndustrialRadioOption<String>(
                      value: 'cascade',
                      label: 'Cascade',
                    ),
                    IndustrialRadioOption<String>(
                      value: 'remote',
                      label: 'Remote (unavailable)',
                      enabled: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Specimen(
            title: 'Setpoint fader',
            note: 'Drag, click, or use arrow keys, Page Up/Down, Home and End. Changes the dashboard setpoint.',
            child: IndustrialSlider(
              label: 'PIC-101 setpoint',
              value: widget.plant.pressureSetpoint,
              max: 16,
              divisions: 32,
              fractionDigits: 1,
              unit: 'bar',
              majorTicks: 8,
              onChanged: widget.plant.setSetpoint,
            ),
          ),
        ],
      ),
    );
  }
}
