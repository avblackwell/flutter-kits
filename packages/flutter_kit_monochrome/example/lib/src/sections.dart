import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';

enum Speed { slow, medium, fast }

/// Buttons, text fields, check boxes, radios, switches and a pop-up.
class ControlsSection extends StatefulWidget {
  const ControlsSection({super.key});

  @override
  State<ControlsSection> createState() => _ControlsSectionState();
}

class _ControlsSectionState extends State<ControlsSection> {
  final ScrollController _scroll = ScrollController();
  int _clicks = 0;
  bool _sound = true;
  bool? _mixed;
  Speed _speed = Speed.medium;
  bool _wifi = false;
  String _font = 'Plain';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MonoScrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MonoGroupBox(
              label: 'Buttons',
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  MonoButton.text(
                    'OK',
                    isDefault: true,
                    onPressed: () => setState(() => _clicks++),
                  ),
                  MonoButton.text(
                    'Cancel',
                    onPressed: () => setState(() => _clicks = 0),
                  ),
                  MonoButton.text('Disabled', onPressed: null),
                  Text('Clicks: $_clicks'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const MonoGroupBox(
              label: 'Text',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  MonoTextField(placeholder: 'Your name'),
                  SizedBox(height: 8),
                  MonoTextField(placeholder: 'Password', obscureText: true),
                  SizedBox(height: 8),
                  MonoTextField(placeholder: 'Disabled field', enabled: false),
                ],
              ),
            ),
            const SizedBox(height: 12),
            MonoGroupBox(
              label: 'Choices',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        MonoCheckbox(
                          value: _sound,
                          label: const Text('Sound'),
                          onChanged: (bool? v) => setState(() => _sound = v!),
                        ),
                        const SizedBox(height: 6),
                        MonoCheckbox(
                          value: _mixed,
                          tristate: true,
                          label: const Text('Tristate'),
                          onChanged: (bool? v) => setState(() => _mixed = v),
                        ),
                        const SizedBox(height: 6),
                        const MonoCheckbox(
                          value: true,
                          label: Text('Disabled'),
                          onChanged: null,
                        ),
                        const SizedBox(height: 10),
                        MonoSwitch(
                          value: _wifi,
                          label: const Text('Network'),
                          onChanged: (bool v) => setState(() => _wifi = v),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RadioGroup<Speed>(
                      groupValue: _speed,
                      onChanged: (Speed? v) => setState(() => _speed = v!),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final Speed s in Speed.values) ...<Widget>[
                            MonoRadio<Speed>(
                              value: s,
                              label: Text(s.name),
                              enabled: s != Speed.fast || _wifi,
                            ),
                            const SizedBox(height: 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                const Text('Font style: '),
                MonoPopUpButton<String>(
                  semanticLabel: 'Font style',
                  value: _font,
                  onChanged: (String v) => setState(() => _font = v),
                  items: const <MonoPopUpItem<String>>[
                    MonoPopUpItem<String>(value: 'Plain', label: 'Plain'),
                    MonoPopUpItem<String>(value: 'Bold', label: 'Bold'),
                    MonoPopUpItem<String>(
                      value: 'Outline',
                      label: 'Outline',
                      enabled: false,
                    ),
                    MonoPopUpItem<String>(
                      value: 'Underline',
                      label: 'Underline',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Sliders and progress indicators.
class ValuesSection extends StatefulWidget {
  const ValuesSection({super.key});

  @override
  State<ValuesSection> createState() => _ValuesSectionState();
}

class _ValuesSectionState extends State<ValuesSection> {
  double _volume = 0.6;
  double _steps = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Volume: ${(_volume * 100).round()}%'),
        MonoSlider(
          semanticLabel: 'Volume',
          value: _volume,
          onChanged: (double v) => setState(() => _volume = v),
        ),
        const SizedBox(height: 8),
        Text('Speed: ${_steps.round()} of 7'),
        MonoSlider(
          semanticLabel: 'Speed',
          value: _steps,
          min: 0,
          max: 7,
          divisions: 7,
          semanticFormatter: (double v) => '${v.round()} of 7',
          onChanged: (double v) => setState(() => _steps = v),
        ),
        const SizedBox(height: 8),
        const MonoSlider(
          value: 0.3,
          onChanged: null,
          semanticLabel: 'Disabled slider',
        ),
        const SizedBox(height: 14),
        const Text('Copying…'),
        const SizedBox(height: 4),
        MonoProgressBar(value: _volume, semanticLabel: 'Copy progress'),
        const SizedBox(height: 10),
        const Text('Working (unknown duration)'),
        const SizedBox(height: 4),
        const MonoProgressBar(semanticLabel: 'Working'),
        const SizedBox(height: 10),
        const Row(
          children: <Widget>[
            MonoBusyIndicator(),
            SizedBox(width: 8),
            Text('Busy'),
          ],
        ),
      ],
    );
  }
}

/// Folder-style tabs.
class TabsSection extends StatelessWidget {
  const TabsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return MonoTabView(
      tabs: const <String>['General', 'Sharing', 'Memory'],
      children: <Widget>[
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Kind: application'),
            SizedBox(height: 4),
            Text('Size: 412 KB on disk'),
            SizedBox(height: 8),
            MonoCheckbox(value: false, label: Text('Locked'), onChanged: null),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Share this folder over the network.'),
            const SizedBox(height: 8),
            MonoButton.text('Start Sharing', onPressed: () {}),
          ],
        ),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Suggested size: 384 K'),
            SizedBox(height: 6),
            MonoProgressBar(value: 0.35, fillPattern: MonoPattern.gray50),
          ],
        ),
      ],
    );
  }
}

/// A list box of files.
class FilesSection extends StatefulWidget {
  const FilesSection({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<FilesSection> createState() => _FilesSectionState();
}

class _FilesSectionState extends State<FilesSection> {
  static final List<String> _files = <String>[
    'Applications',
    'Letters',
    'Projects',
    for (int i = 1; i <= 18; i++) 'Note $i',
  ];
  String? _selected = 'Letters';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('${_files.length} items'),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) =>
                MonoListBox<String>(
                  semanticLabel: 'Files',
                  height: c.maxHeight,
                  items: _files,
                  labelOf: (String f) => f,
                  iconOf: (String f) => f.startsWith('Note')
                      ? MonoIcons.document
                      : MonoIcons.folder,
                  selected: _selected,
                  onSelected: (String f) => setState(() => _selected = f),
                  onActivate: (_) => widget.onOpen(),
                ),
          ),
        ),
      ],
    );
  }
}

/// Every dither pattern and every bitmap icon.
class PatternsSection extends StatelessWidget {
  const PatternsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final MonoPattern p in MonoPattern.values)
              Column(
                children: <Widget>[
                  SizedBox(
                    width: 40,
                    height: 28,
                    child: MonoFrame(child: MonoPatternBox(pattern: p)),
                  ),
                  Text(p.name, style: const TextStyle(fontSize: 10)),
                ],
              ),
          ],
        ),
        const MonoDivider(dotted: true, margin: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (final MapEntry<String, MonoBitmap> e in MonoIcons.all.entries)
              MonoIcon(e.value, semanticLabel: e.key),
          ],
        ),
      ],
    );
  }
}

/// Long text in a scrolling view with a classic scroll bar.
class NotesSection extends StatefulWidget {
  const NotesSection({super.key});

  @override
  State<NotesSection> createState() => _NotesSectionState();
}

class _NotesSectionState extends State<NotesSection> {
  final ScrollController _scroll = ScrollController();

  static const String _text = '''
Welcome to the monochrome kit.

Every control is drawn with two colors, ink and paper. Grays are dither patterns. Try the View menu to invert the screen or double the pixel size.

Drag windows by their striped title bars. Click a window to bring it to the front. The close box is on the left of each title bar.

Keyboard: Tab moves focus (shown by a dotted ring), Space or Enter presses, arrow keys move sliders, tabs, radios and lists. Escape closes menus and alerts.

Double-click the Bin to see an alert, or the Kit Disk to reopen every window.

This text is long enough to scroll, so you can try the arrows, the track and the thumb of the scroll bar.
''';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MonoScrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.all(10),
        child: const Text(_text),
      ),
    );
  }
}
