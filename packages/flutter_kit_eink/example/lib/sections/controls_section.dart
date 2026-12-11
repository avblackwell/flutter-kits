import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

import '../gallery.dart';

enum Margin { narrow, normal, wide }

class ControlsSection extends StatefulWidget {
  const ControlsSection({super.key});

  @override
  State<ControlsSection> createState() => _ControlsSectionState();
}

class _ControlsSectionState extends State<ControlsSection> {
  int _presses = 0;
  bool _bookmarked = false;
  bool _sync = true;
  bool _hyphenate = false;
  bool? _all = false;
  Margin? _margin = Margin.normal;
  bool _wifi = true;
  bool _frontLight = false;
  double _fontSize = 16;
  double _brightness = 0.4;
  double _progress = 0.35;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Demo(
          title: 'Buttons',
          note: 'Pressing inverts for a moment; nothing fades or ripples.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              EinkButton.filled(
                label: 'Open book',
                onPressed: () => setState(() => _presses++),
              ),
              EinkButton(
                label: 'Add note',
                leading: EinkGlyphs.plus,
                onPressed: () => setState(() => _presses++),
              ),
              EinkButton.text(
                label: 'Skip',
                onPressed: () => setState(() => _presses++),
              ),
              const EinkButton(label: 'Disabled', onPressed: null),
              const EinkButton.filled(label: 'Disabled', onPressed: null),
              Text('Pressed $_presses times'),
            ],
          ),
        ),
        Demo(
          title: 'Icon buttons',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              EinkIconButton(
                glyph: EinkGlyphs.menu,
                semanticLabel: 'Menu',
                onPressed: () {},
              ),
              EinkIconButton(
                glyph: EinkGlyphs.search,
                semanticLabel: 'Search',
                outlined: true,
                onPressed: () {},
              ),
              EinkIconButton(
                glyph: EinkGlyphs.bookmark,
                semanticLabel: 'Bookmark',
                selected: _bookmarked,
                onPressed: () => setState(() => _bookmarked = !_bookmarked),
              ),
              const EinkIconButton(
                glyph: EinkGlyphs.close,
                semanticLabel: 'Close',
                onPressed: null,
              ),
            ],
          ),
        ),
        Demo(
          title: 'Checkboxes',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EinkCheckbox(
                value: _sync,
                label: 'Sync reading position',
                onChanged: (v) => setState(() => _sync = v!),
              ),
              EinkCheckbox(
                value: _hyphenate,
                label: 'Hyphenate justified text',
                onChanged: (v) => setState(() => _hyphenate = v!),
              ),
              EinkCheckbox(
                value: _all,
                tristate: true,
                label: 'Tristate (tap to cycle)',
                onChanged: (v) => setState(() => _all = v),
              ),
              const EinkCheckbox(
                value: true,
                label: 'Disabled',
                onChanged: null,
              ),
            ],
          ),
        ),
        Demo(
          title: 'Radio buttons',
          note: 'Arrow keys move within the group.',
          child: RadioGroup<Margin>(
            groupValue: _margin,
            onChanged: (m) => setState(() => _margin = m),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                EinkRadio<Margin>(
                  value: Margin.narrow,
                  label: 'Narrow margins',
                ),
                EinkRadio<Margin>(
                  value: Margin.normal,
                  label: 'Normal margins',
                ),
                EinkRadio<Margin>(value: Margin.wide, label: 'Wide margins'),
              ],
            ),
          ),
        ),
        Demo(
          title: 'Switches',
          note: 'A two-cell plate: the state flips in one frame, with no sliding thumb.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EinkSwitch(
                value: _wifi,
                label: 'Wireless',
                onChanged: (v) => setState(() => _wifi = v),
              ),
              EinkSwitch(
                value: _frontLight,
                label: 'Front light',
                onChanged: (v) => setState(() => _frontLight = v),
              ),
              const EinkSwitch(
                value: false,
                label: 'Disabled',
                onChanged: null,
              ),
            ],
          ),
        ),
        Demo(
          title: 'Sliders',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Font size: ${_fontSize.round()} pt'),
              EinkSlider(
                label: 'Font size',
                value: _fontSize,
                min: 10,
                max: 30,
                divisions: 10,
                semanticFormatterCallback: (v) => '${v.round()} point',
                onChanged: (v) => setState(() => _fontSize = v),
              ),
              const SizedBox(height: 8),
              Text('Front light: ${(_brightness * 100).round()}%'),
              EinkSlider(
                label: 'Front light',
                value: _brightness,
                onChanged: (v) => setState(() => _brightness = v),
              ),
              const SizedBox(height: 8),
              const Text('Disabled'),
              const EinkSlider(value: 0.6, onChanged: null),
            ],
          ),
        ),
        Demo(
          title: 'Progress',
          note: 'The indeterminate bar is a still hatch, not a moving stripe.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EinkProgressBar(
                value: _progress,
                label: 'Download',
                showPercent: true,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  EinkButton(
                    label: 'Less',
                    leading: EinkGlyphs.minus,
                    onPressed: () => setState(
                      () => _progress = (_progress - 0.1).clamp(0, 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  EinkButton(
                    label: 'More',
                    leading: EinkGlyphs.plus,
                    onPressed: () => setState(
                      () => _progress = (_progress + 0.1).clamp(0, 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const EinkProgressBar(label: 'Indexing library'),
              const SizedBox(height: 16),
              const Center(child: EinkPageIndicator(current: 3, count: 8)),
            ],
          ),
        ),
      ],
    );
  }
}
