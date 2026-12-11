import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';

/// Starter text for the Notes window.
const String kSampleNotes =
    'Retro95 UI kit\n'
    '==============\n\n'
    'Every pixel here is drawn in code: bevels, glyphs and icons.\n\n'
    'Try the menus above, drag this window by its title bar, and resize '
    'nothing, because 1995 did not believe in that either.\n\n'
    '- Tab moves focus; Space or Enter activates.\n'
    '- Arrow keys move between tabs and list items.\n'
    '- Escape closes menus and message boxes.\n\n'
    'Line 14\nLine 15\nLine 16\nLine 17\nLine 18\nLine 19\nLine 20\n';

/// Buttons, check boxes, radio buttons and text fields.
class ControlsPage extends StatefulWidget {
  /// Creates the page.
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

enum _Speed { slow, medium, fast }

class _ControlsPageState extends State<ControlsPage> {
  bool _sound = true;
  bool _autosave = false;
  bool? _mixed;
  _Speed _speed = _Speed.medium;
  int _clicks = 0;

  @override
  Widget build(BuildContext context) {
    // Scrolls instead of overflowing if fonts render larger than expected.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Retro95GroupBox(
            label: 'Buttons',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Retro95Button(
                  isDefault: true,
                  onPressed: () => setState(() => _clicks++),
                  child: const Text('OK'),
                ),
                Retro95Button(
                  onPressed: () => showRetro95MessageBox(
                    context: context,
                    title: 'Confirm',
                    message: 'Save changes before closing?',
                    icon: Retro95IconKind.question,
                    buttons: const <Retro95MessageBoxButton>[
                      Retro95MessageBoxButton.yes,
                      Retro95MessageBoxButton.no,
                      Retro95MessageBoxButton.cancel,
                    ],
                  ),
                  child: const Text('Ask...'),
                ),
                const Retro95Button(onPressed: null, child: Text('Disabled')),
                Retro95Label(child: Text('Clicked $_clicks×')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Retro95GroupBox(
                  label: 'Options',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Retro95Checkbox(
                        value: _sound,
                        onChanged: (bool? v) => setState(() => _sound = v!),
                        label: const Text('Play sounds'),
                      ),
                      Retro95Checkbox(
                        value: _autosave,
                        onChanged: (bool? v) => setState(() => _autosave = v!),
                        label: const Text('Autosave'),
                      ),
                      Retro95Checkbox(
                        value: _mixed,
                        tristate: true,
                        onChanged: (bool? v) => setState(() => _mixed = v),
                        label: const Text('Tri-state'),
                      ),
                      const Retro95Checkbox(
                        value: true,
                        onChanged: null,
                        label: Text('Disabled'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Retro95GroupBox(
                  label: 'Speed',
                  child: RadioGroup<_Speed>(
                    groupValue: _speed,
                    onChanged: (_Speed? v) => setState(() => _speed = v!),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Retro95Radio<_Speed>(
                          value: _Speed.slow,
                          label: Text('Slow'),
                        ),
                        Retro95Radio<_Speed>(
                          value: _Speed.medium,
                          label: Text('Medium'),
                        ),
                        Retro95Radio<_Speed>(
                          value: _Speed.fast,
                          label: Text('Fast'),
                        ),
                        Retro95Radio<_Speed>(
                          value: _Speed.fast,
                          enabled: false,
                          label: Text('Disabled'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Retro95GroupBox(
            label: 'Text',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Field(
                  label: 'Name:',
                  child: Retro95TextField(
                    placeholder: 'Type here',
                    semanticLabel: 'Name',
                  ),
                ),
                SizedBox(height: 6),
                _Field(
                  label: 'Password:',
                  child: Retro95TextField(
                    obscureText: true,
                    semanticLabel: 'Password',
                  ),
                ),
                SizedBox(height: 6),
                _Field(
                  label: 'Disabled:',
                  child: Retro95TextField(
                    enabled: false,
                    placeholder: 'Read only',
                    semanticLabel: 'Disabled field',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 70,
          child: ExcludeSemantics(child: Retro95Label(child: Text(label))),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Tabs containing progress bars, a list box and the theme switch.
class PropertiesPage extends StatefulWidget {
  /// Creates the page.
  const PropertiesPage({
    super.key,
    required this.highContrast,
    required this.onHighContrastChanged,
  });

  /// Whether the high-contrast theme is active.
  final bool highContrast;

  /// Switches theme.
  final ValueChanged<bool> onHighContrastChanged;

  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  int _tab = 0;
  double _progress = 0.35;
  int? _selected = 2;
  Timer? _timer;

  static const List<String> _files = <String>[
    'AUTOEXEC.BAT',
    'CONFIG.SYS',
    'README.TXT',
    'GAMES',
    'MUSIC',
    'NOTES.TXT',
    'PHOTOS',
    'PROJECTS',
    'RECIPES.DOC',
    'SETUP.EXE',
    'TAXES.XLS',
    'TODO.TXT',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _run() {
    _timer?.cancel();
    setState(() => _progress = 0);
    _timer = Timer.periodic(const Duration(milliseconds: 60), (Timer t) {
      setState(() => _progress = (_progress + 0.02).clamp(0, 1));
      if (_progress >= 1) {
        t.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Retro95TabView(
        selectedIndex: _tab,
        onChanged: (int i) => setState(() => _tab = i),
        tabs: <Retro95Tab>[
          Retro95Tab(
            label: 'Progress',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Retro95Label(child: Text('Copying files...')),
                const SizedBox(height: 6),
                Retro95ProgressBar(
                  value: _progress,
                  semanticLabel: 'Copying files',
                ),
                const SizedBox(height: 10),
                const Retro95Label(child: Text('Continuous with percentage:')),
                const SizedBox(height: 6),
                Retro95ProgressBar(
                  value: _progress,
                  showPercentage: true,
                  semanticLabel: 'Overall progress',
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: Retro95Button(
                    onPressed: _run,
                    child: const Text('Run'),
                  ),
                ),
              ],
            ),
          ),
          Retro95Tab(
            label: 'Files',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Retro95ListBox(
                  items: _files,
                  selectedIndex: _selected,
                  semanticLabel: 'Files',
                  height: 150,
                  onChanged: (int i) => setState(() => _selected = i),
                ),
                const SizedBox(height: 6),
                Retro95Label(
                  child: Text(
                    _selected == null
                        ? 'Nothing selected'
                        : 'Selected: ${_files[_selected!]}',
                  ),
                ),
              ],
            ),
          ),
          Retro95Tab(
            label: 'Appearance',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Retro95Label(child: Text('Scheme:')),
                const SizedBox(height: 4),
                RadioGroup<bool>(
                  groupValue: widget.highContrast,
                  onChanged: (bool? v) => widget.onHighContrastChanged(v!),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Retro95Radio<bool>(value: false, label: Text('Classic')),
                      Retro95Radio<bool>(
                        value: true,
                        label: Text('High contrast'),
                      ),
                    ],
                  ),
                ),
                const Retro95Divider(),
                const Row(
                  children: <Widget>[
                    Retro95Icon(Retro95IconKind.info, semanticLabel: 'Info'),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.warning),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.error),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.question),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.folder),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.document),
                    SizedBox(width: 6),
                    Retro95Icon(Retro95IconKind.computer),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The Notes window's menu bar.
class NotesMenuBar extends StatelessWidget {
  /// Creates the menu bar.
  const NotesMenuBar({
    super.key,
    required this.controller,
    required this.largeText,
    required this.onLargeTextChanged,
    required this.onExit,
  });

  /// The notes text.
  final TextEditingController controller;

  /// Whether large text is on.
  final bool largeText;

  /// Toggles large text.
  final ValueChanged<bool> onLargeTextChanged;

  /// Closes the window.
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Retro95MenuBar(
      children: <Widget>[
        Retro95Menu(
          label: 'File',
          children: <Widget>[
            Retro95MenuItem(
              label: 'New',
              shortcutLabel: 'Ctrl+N',
              onPressed: controller.clear,
            ),
            const Retro95MenuItem(label: 'Open...', onPressed: null),
            const Retro95MenuItem(label: 'Save', onPressed: null),
            const Retro95MenuDivider(),
            Retro95MenuItem(label: 'Exit', onPressed: onExit),
          ],
        ),
        Retro95Menu(
          label: 'Edit',
          children: <Widget>[
            Retro95MenuItem(
              label: 'Select All',
              shortcutLabel: 'Ctrl+A',
              onPressed: () => controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              ),
            ),
            Retro95MenuItem(
              label: 'Insert Sample Text',
              onPressed: () => controller.text = kSampleNotes,
            ),
          ],
        ),
        Retro95Menu(
          label: 'View',
          children: <Widget>[
            Retro95MenuItem(
              label: 'Large Text',
              checked: largeText,
              onPressed: () => onLargeTextChanged(!largeText),
            ),
          ],
        ),
        Retro95Menu(
          label: 'Help',
          children: <Widget>[
            Retro95MenuItem(
              label: 'About Notes',
              onPressed: () => showRetro95MessageBox(
                context: context,
                title: 'About Notes',
                message:
                    'Notes, a Retro95 UI demo.\n'
                    'Built with Flutter, drawn entirely in code.',
              ),
            ),
            Retro95MenuItem(
              label: 'Report a Problem',
              onPressed: () => showRetro95MessageBox(
                context: context,
                title: 'Notes',
                message: 'A fatal exception was simulated. Nothing broke.',
                icon: Retro95IconKind.error,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A multi-line text area with a classic scrollbar.
class NotesPage extends StatelessWidget {
  /// Creates the page.
  const NotesPage({
    super.key,
    required this.controller,
    required this.largeText,
  });

  /// The notes text.
  final TextEditingController controller;

  /// Whether to use a larger font.
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    return Retro95TextField(
      controller: controller,
      maxLines: null,
      expands: true,
      showScrollbar: true,
      semanticLabel: 'Notes',
      style: TextStyle(fontSize: largeText ? 16 : 12),
    );
  }
}
