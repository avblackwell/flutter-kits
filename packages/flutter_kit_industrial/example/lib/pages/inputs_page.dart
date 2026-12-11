import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';

class InputsPage extends StatefulWidget {
  const InputsPage({super.key});

  @override
  State<InputsPage> createState() => _InputsPageState();
}

class _InputsPageState extends State<InputsPage> {
  final TextEditingController _setpoint = TextEditingController(text: '72.5');
  final TextEditingController _batch = TextEditingController();
  String? _error;
  double _damper = 35;
  double _trim = 0;

  @override
  void dispose() {
    _setpoint.dispose();
    _batch.dispose();
    super.dispose();
  }

  void _validate(String text) {
    final double? v = double.tryParse(text);
    setState(() {
      _error = v == null
          ? 'Enter a number'
          : (v < 0 || v > 120 ? 'Out of range: 0 to 120 °C' : null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Specimen(
          title: 'Text fields',
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: IndustrialTextField(
                  label: 'Temperature setpoint',
                  controller: _setpoint,
                  unit: '°C',
                  textAlign: TextAlign.end,
                  errorText: _error,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                  ],
                  onChanged: _validate,
                ),
              ),
              SizedBox(
                width: 260,
                child: IndustrialTextField(
                  label: 'Batch ID',
                  hint: 'e.g. B-2026-0412',
                  controller: _batch,
                ),
              ),
              const SizedBox(
                width: 260,
                child: IndustrialTextField(
                  label: 'Operator PIN',
                  obscureText: true,
                  hint: '••••',
                ),
              ),
              const SizedBox(
                width: 260,
                child: IndustrialTextField(
                  label: 'Disabled',
                  hint: 'Read only',
                  enabled: false,
                ),
              ),
            ],
          ),
        ),
        Specimen(
          title: 'Sliders',
          child: Column(
            spacing: 20,
            children: <Widget>[
              IndustrialSlider(
                label: 'Damper position',
                value: _damper,
                unit: '%',
                onChanged: (double v) => setState(() => _damper = v),
              ),
              IndustrialSlider(
                label: 'Speed trim',
                value: _trim,
                min: -10,
                max: 10,
                divisions: 20,
                majorTicks: 4,
                unit: '%',
                onChanged: (double v) => setState(() => _trim = v),
              ),
              const IndustrialSlider(
                label: 'Disabled',
                value: 60,
                onChanged: null,
              ),
            ],
          ),
        ),
        Specimen(
          title: 'Progress indicators',
          child: Column(
            spacing: 20,
            children: <Widget>[
              SegmentedProgressBar(
                label: 'Batch progress',
                value: _damper / 100,
              ),
              const SegmentedProgressBar(
                label: 'Drive load (meter with warning and alarm zones)',
                value: 0.86,
                segments: 30,
                warningFrom: 0.7,
                alarmFrom: 0.9,
              ),
              const SegmentedProgressBar(
                label: 'Connecting to PLC (indeterminate)',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
