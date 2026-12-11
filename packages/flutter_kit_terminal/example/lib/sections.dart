import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';

/// One page of the gallery.
@immutable
class GallerySection {
  const GallerySection(this.title, this.builder);

  final String title;
  final WidgetBuilder builder;
}

final List<GallerySection> gallerySections = <GallerySection>[
  GallerySection('Boot', (_) => const BootDemo()),
  GallerySection('Buttons', (_) => const ButtonsDemo()),
  GallerySection('Text input', (_) => const InputDemo()),
  GallerySection('Toggles', (_) => const TogglesDemo()),
  GallerySection('Sliders & progress', (_) => const MetersDemo()),
  GallerySection('Tabs', (_) => const TabsDemo()),
  GallerySection('Menus', (_) => const MenusDemo()),
  GallerySection('Dialogs & windows', (_) => const DialogsDemo()),
  GallerySection('Lists & tables', (_) => const ListsDemo()),
  GallerySection('Boxes & rules', (_) => const BoxesDemo()),
];

/// Vertical spacing helper.
class Gap extends StatelessWidget {
  const Gap([this.lines = 1, Key? key]) : super(key: key);

  final double lines;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: TerminalTheme.of(context).lineHeight * lines);
}

Widget _demoColumn(List<Widget> children) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);

class BootDemo extends StatelessWidget {
  const BootDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      const TerminalTypewriter(
        text:
            'PHOSPHOR/OS v0.1  (c) nobody in particular\n'
            'MEMORY CHECK ......... 640K OK\n'
            'LOADING WIDGET KIT ... OK\n'
            '\n'
            'Welcome. Everything here is keyboard-first:\n'
            'press TAB to move, ENTER to activate, F1 for help.\n'
            '\n'
            'READY.',
      ),
      const Gap(),
      const TerminalDivider(label: 'status'),
      const TerminalSpinner(label: 'Waiting for input'),
      const Gap(0.5),
      Text(
        'Theme: ${theme.borderStyle.name} borders, '
        'scanlines ${theme.scanlineOpacity > 0 ? 'on' : 'off'}.',
        style: theme.styleFor(theme.dim),
      ),
    ]);
  }
}

class ButtonsDemo extends StatefulWidget {
  const ButtonsDemo({super.key});

  @override
  State<ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<ButtonsDemo> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      Wrap(
        spacing: theme.cellWidth * 2,
        runSpacing: theme.spacing,
        children: <Widget>[
          TerminalButton(
            label: 'Run',
            onPressed: () => setState(() => _count++),
          ),
          TerminalButton(
            label: 'Commit',
            variant: TerminalButtonVariant.primary,
            onPressed: () => setState(() => _count++),
          ),
          TerminalButton(
            label: 'Format disk',
            variant: TerminalButtonVariant.danger,
            onPressed: () => setState(() => _count = 0),
          ),
          const TerminalButton(label: 'Disabled', onPressed: null),
          TerminalButton(
            label: 'X',
            dense: true,
            semanticLabel: 'Dense button',
            onPressed: () => setState(() => _count++),
          ),
        ],
      ),
      const Gap(),
      Semantics(
        liveRegion: true,
        child: Text('Pressed $_count time${_count == 1 ? '' : 's'}.'),
      ),
    ]);
  }
}

class InputDemo extends StatefulWidget {
  const InputDemo({super.key});

  @override
  State<InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<InputDemo> {
  final TextEditingController _command = TextEditingController();
  final TextEditingController _port = TextEditingController(text: '80a');
  final List<String> _history = <String>[];

  @override
  void dispose() {
    _command.dispose();
    _port.dispose();
    super.dispose();
  }

  String? get _portError =>
      int.tryParse(_port.text) == null ? 'Port must be a number' : null;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      TerminalTextField(
        label: 'Command',
        controller: _command,
        hintText: 'type something and press ENTER',
        onSubmitted: (String v) {
          if (v.trim().isEmpty) return;
          setState(() => _history.insert(0, v.trim()));
          _command.clear();
        },
      ),
      for (final String h in _history.take(4))
        Text('  \$ $h', style: theme.styleFor(theme.dim)),
      const Gap(),
      const TerminalTextField(
        label: 'Password',
        prompt: '# ',
        obscureText: true,
        hintText: 'secret',
      ),
      const Gap(),
      TerminalTextField(
        label: 'Port',
        controller: _port,
        errorText: _portError,
        onChanged: (_) => setState(() {}),
      ),
      const Gap(),
      const TerminalTextField(
        label: 'Read only',
        enabled: false,
        hintText: 'disabled field',
      ),
    ]);
  }
}

class TogglesDemo extends StatefulWidget {
  const TogglesDemo({super.key});

  @override
  State<TogglesDemo> createState() => _TogglesDemoState();
}

enum Baud { b300, b1200, b2400, b9600 }

class _TogglesDemoState extends State<TogglesDemo> {
  bool _echo = true;
  bool _wrap = false;
  bool? _mixed;
  Baud _baud = Baud.b2400;
  bool _modem = true;
  bool _bell = false;

  @override
  Widget build(BuildContext context) {
    return _demoColumn(<Widget>[
      const TerminalDivider(label: 'checkboxes'),
      TerminalCheckbox(
        label: 'Local echo',
        value: _echo,
        onChanged: (bool? v) => setState(() => _echo = v!),
      ),
      TerminalCheckbox(
        label: 'Line wrap',
        value: _wrap,
        onChanged: (bool? v) => setState(() => _wrap = v!),
      ),
      TerminalCheckbox(
        label: 'Tristate (cycles)',
        tristate: true,
        value: _mixed,
        onChanged: (bool? v) => setState(() => _mixed = v),
      ),
      const TerminalCheckbox(label: 'Disabled', value: true, onChanged: null),
      const Gap(),
      const TerminalDivider(label: 'radio group (arrow keys)'),
      RadioGroup<Baud>(
        groupValue: _baud,
        onChanged: (Baud? v) => setState(() => _baud = v!),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final Baud b in Baud.values)
              TerminalRadio<Baud>(
                value: b,
                label: '${b.name.substring(1)} baud',
              ),
          ],
        ),
      ),
      const Gap(),
      const TerminalDivider(label: 'switches (left / right)'),
      TerminalSwitch(
        label: 'Modem   ',
        value: _modem,
        onChanged: (bool v) => setState(() => _modem = v),
      ),
      TerminalSwitch(
        label: 'Bell    ',
        value: _bell,
        onChanged: (bool v) => setState(() => _bell = v),
      ),
      const TerminalSwitch(label: 'Locked  ', value: true, onChanged: null),
    ]);
  }
}

class MetersDemo extends StatefulWidget {
  const MetersDemo({super.key});

  @override
  State<MetersDemo> createState() => _MetersDemoState();
}

class _MetersDemoState extends State<MetersDemo> {
  double _volume = 0.6;
  double _speed = 4;
  double _progress = 0.35;

  @override
  Widget build(BuildContext context) {
    return _demoColumn(<Widget>[
      const TerminalDivider(label: 'sliders'),
      TerminalSlider(
        label: 'Volume  ',
        value: _volume,
        onChanged: (double v) => setState(() => _volume = v),
      ),
      TerminalSlider(
        label: 'Speed   ',
        value: _speed,
        min: 1,
        max: 8,
        divisions: 7,
        cells: 14,
        formatter: (double v) => '${v.round()}x',
        onChanged: (double v) => setState(() => _speed = v),
      ),
      const TerminalSlider(label: 'Locked  ', value: 0.3, onChanged: null),
      const Gap(),
      const TerminalDivider(label: 'progress'),
      TerminalSlider(
        label: 'Set     ',
        value: _progress,
        onChanged: (double v) => setState(() => _progress = v),
      ),
      TerminalProgressBar(label: 'Copying ', value: _progress),
      const TerminalProgressBar(label: 'Scanning', value: null),
      const Gap(),
      const TerminalSpinner(label: 'Compiling...'),
    ]);
  }
}

class TabsDemo extends StatelessWidget {
  const TabsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return const TerminalTabs(
      tabs: <TerminalTab>[
        TerminalTab(
          label: 'Files',
          child: Text(
            'README.TXT    1,024\nKIT.DART     48,213\nCRT.SYS       2,048',
          ),
        ),
        TerminalTab(
          label: 'Edit',
          child: Text('Nothing to edit. Use the arrow keys to switch tabs.'),
        ),
        TerminalTab(
          label: 'Info',
          child: Text(
            'Tabs are focusable. Press 1, 2 or 3 while the tab bar has focus.',
          ),
        ),
      ],
    );
  }
}

class MenusDemo extends StatefulWidget {
  const MenusDemo({super.key});

  @override
  State<MenusDemo> createState() => _MenusDemoState();
}

class _MenusDemoState extends State<MenusDemo> {
  String _last = 'nothing yet';
  String _shell = 'sh';

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      const Text('The menu bar at the top of the screen is a TerminalMenuBar.'),
      const Gap(),
      TerminalMenuAnchor(
        items: <TerminalMenuItem>[
          TerminalMenuItem(
            label: 'Copy',
            shortcutLabel: '^C',
            onSelected: () => setState(() => _last = 'Copy'),
          ),
          TerminalMenuItem(
            label: 'Paste',
            shortcutLabel: '^V',
            onSelected: () => setState(() => _last = 'Paste'),
          ),
          const TerminalMenuItem.divider(),
          const TerminalMenuItem(label: 'Disabled item', onSelected: null),
          TerminalMenuItem(
            label: 'Clear',
            onSelected: () => setState(() => _last = 'Clear'),
          ),
        ],
        builder:
            (
              BuildContext context,
              bool open,
              VoidCallback toggle,
              FocusNode node,
            ) => TerminalButton(
              label: open ? 'Actions ^' : 'Actions v',
              focusNode: node,
              onPressed: toggle,
            ),
      ),
      const Gap(0.5),
      Text('Last action: $_last', style: theme.styleFor(theme.dim)),
      const Gap(),
      TerminalDropdown<String>(
        label: 'Shell',
        value: _shell,
        onChanged: (String v) => setState(() => _shell = v),
        items: const <TerminalDropdownItem<String>>[
          TerminalDropdownItem<String>(value: 'sh', label: 'Bourne'),
          TerminalDropdownItem<String>(value: 'csh', label: 'C shell'),
          TerminalDropdownItem<String>(value: 'ksh', label: 'Korn'),
          TerminalDropdownItem<String>(value: 'zsh', label: 'Z shell'),
        ],
      ),
    ]);
  }
}

class DialogsDemo extends StatefulWidget {
  const DialogsDemo({super.key});

  @override
  State<DialogsDemo> createState() => _DialogsDemoState();
}

class _DialogsDemoState extends State<DialogsDemo> {
  String _result = '-';
  bool _windowOpen = true;

  Future<void> _confirm() async {
    final bool? ok = await showTerminalDialog<bool>(
      context: context,
      builder: (BuildContext context) => TerminalDialog(
        title: 'Confirm',
        content: const Text('Overwrite SYSTEM.CFG?\nThis cannot be undone.'),
        actions: <Widget>[
          TerminalButton(
            label: 'Cancel',
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TerminalButton(
            label: 'Overwrite',
            variant: TerminalButtonVariant.danger,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() {
      _result = switch (ok) {
        null => 'dismissed',
        true => 'overwritten',
        false => 'cancelled',
      };
    });
  }

  Future<void> _prompt() async {
    final TextEditingController name = TextEditingController();
    final String? value = await showTerminalDialog<String>(
      context: context,
      builder: (BuildContext context) => TerminalDialog(
        title: 'Login',
        content: TerminalTextField(
          label: 'User',
          controller: name,
          autofocus: true,
          onSubmitted: (String v) => Navigator.of(context).pop(v),
        ),
        actions: <Widget>[
          TerminalButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
          ),
          TerminalButton(
            label: 'OK',
            variant: TerminalButtonVariant.primary,
            onPressed: () => Navigator.of(context).pop(name.text),
          ),
        ],
      ),
    );
    name.dispose();
    if (!mounted) return;
    setState(() {
      _result = value == null
          ? 'dismissed'
          : 'hello, ${value.isEmpty ? 'guest' : value}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      Wrap(
        spacing: theme.cellWidth * 2,
        children: <Widget>[
          TerminalButton(label: 'Confirm dialog', onPressed: _confirm),
          TerminalButton(label: 'Prompt dialog', onPressed: _prompt),
        ],
      ),
      const Gap(0.5),
      Text('Result: $_result', style: theme.styleFor(theme.dim)),
      const Gap(),
      if (_windowOpen)
        TerminalWindow(
          title: 'sysmon',
          onClose: () => setState(() => _windowOpen = false),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TerminalProgressBar(label: 'CPU ', value: 0.42, cells: 16),
              TerminalProgressBar(label: 'MEM ', value: 0.77, cells: 16),
              TerminalProgressBar(label: 'DISK', value: 0.18, cells: 16),
            ],
          ),
        )
      else
        TerminalButton(
          label: 'Reopen window',
          onPressed: () => setState(() => _windowOpen = true),
        ),
    ]);
  }
}

class ListsDemo extends StatefulWidget {
  const ListsDemo({super.key});

  @override
  State<ListsDemo> createState() => _ListsDemoState();
}

class _ListsDemoState extends State<ListsDemo> {
  final ScrollController _scroll = ScrollController();
  int _selected = 2;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      TerminalBox(
        title: 'Processes',
        padding: EdgeInsets.symmetric(
          vertical: theme.spacing / 2,
          horizontal: theme.spacing / 2,
        ),
        child: SizedBox(
          height: theme.lineHeight * 8,
          child: TerminalScrollbar(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.only(right: theme.cellWidth * 1.5),
              itemCount: 40,
              itemBuilder: (BuildContext context, int i) => TerminalListTile(
                leading: (100 + i * 7).toString().padLeft(4),
                title: <String>[
                  'init',
                  'getty',
                  'cron',
                  'sshd',
                  'daemon',
                ][i % 5],
                trailing: '${(i * 13) % 97}%'.padLeft(4),
                selected: i == _selected,
                onTap: () => setState(() => _selected = i),
              ),
            ),
          ),
        ),
      ),
      const Gap(),
      const TerminalListTile(
        title: 'Non-interactive row',
        subtitle: 'with a subtitle in the dim colour',
        trailing: 'RO',
      ),
      const Gap(),
      const TerminalTable(
        columns: <String>['Name', 'Size', 'Modified'],
        rows: <List<String>>[
          <String>['AUTOEXEC.BAT', '512', '1989-03-04'],
          <String>['KIT.DART', '48213', '2026-12-11'],
          <String>['PHOSPHOR.SYS', '2048', '1987-11-30'],
          <String>['README.TXT', '1024', '2026-12-11'],
        ],
      ),
    ]);
  }
}

class BoxesDemo extends StatelessWidget {
  const BoxesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return _demoColumn(<Widget>[
      Wrap(
        spacing: theme.spacing * 2,
        runSpacing: theme.spacing * 2,
        children: <Widget>[
          for (final TerminalBorderStyle s in TerminalBorderStyle.values)
            SizedBox(
              width: 200,
              child: TerminalBox(
                title: s.name,
                borderStyle: s,
                child: Text('${s.name} border'),
              ),
            ),
          SizedBox(
            width: 200,
            child: TerminalBox(
              title: 'error',
              color: theme.error,
              child: Text('custom colour', style: theme.styleFor(theme.error)),
            ),
          ),
          const SizedBox(
            width: 200,
            child: TerminalBox(child: Text('no title')),
          ),
        ],
      ),
      const Gap(),
      for (final TerminalBorderStyle s in TerminalBorderStyle.values)
        TerminalDivider(label: s.name, borderStyle: s),
      const Gap(),
      Row(
        children: <Widget>[
          const Text('Cursor: '),
          const TerminalCursor(),
          SizedBox(width: theme.cellWidth * 2),
          Text('accent', style: theme.styleFor(theme.accent)),
          SizedBox(width: theme.cellWidth * 2),
          Text('dim', style: theme.styleFor(theme.dim)),
          SizedBox(width: theme.cellWidth * 2),
          Text('error', style: theme.styleFor(theme.error)),
        ],
      ),
    ]);
  }
}
