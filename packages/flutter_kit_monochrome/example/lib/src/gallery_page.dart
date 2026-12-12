import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';

import 'sections.dart';

/// The gallery: a menu bar over a desktop full of demo windows.
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.theme,
    required this.onThemeChanged,
  });

  final MonoThemeData theme;
  final ValueChanged<MonoThemeData> onThemeChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  static const List<String> _all = <String>[
    'controls',
    'values',
    'tabs',
    'files',
    'patterns',
    'notes',
  ];
  final Set<String> _open = <String>{..._all};
  String? _selectedIcon;
  late final Timer _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _close(String id) => setState(() => _open.remove(id));

  void _about() {
    unawaited(
      showMonoAlert<void>(
        context: context,
        kind: MonoAlertKind.note,
        title: 'Monochrome Kit',
        message: 'A one-bit desktop UI kit for Flutter. Every pixel here is drawn in code.',
        actions: const <MonoAlertAction<void>>[
          MonoAlertAction<void>(label: 'OK', value: null, isDefault: true),
        ],
      ),
    );
  }

  Future<void> _confirmEmpty() async {
    final bool? ok = await showMonoAlert<bool>(
      context: context,
      title: 'Empty the bin?',
      message:
          'Items in the bin will be removed for good. This cannot be undone.',
      actions: const <MonoAlertAction<bool>>[
        MonoAlertAction<bool>(label: 'Cancel', value: false),
        MonoAlertAction<bool>(label: 'Empty', value: true, isDefault: true),
      ],
    );
    if (ok == true && mounted) {
      await showMonoAlert<void>(
        context: context,
        kind: MonoAlertKind.note,
        message: 'The bin is now empty.',
        actions: const <MonoAlertAction<void>>[
          MonoAlertAction<void>(label: 'OK', value: null, isDefault: true),
        ],
      );
    }
  }

  MonoMenuItem _windowItem(String id, String label) => MonoMenuItem(
    label: label,
    checked: _open.contains(id),
    onSelected: () =>
        setState(() => _open.contains(id) ? _open.remove(id) : _open.add(id)),
  );

  @override
  Widget build(BuildContext context) {
    final MonoThemeData t = widget.theme;
    final bool inverted = t.ink == const Color(0xFFFFFFFF);
    final String time =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

    final List<MonoDesktopWindow> windows = <MonoDesktopWindow>[
      if (_open.contains('controls'))
        MonoDesktopWindow(
          id: 'controls',
          title: 'Controls',
          initialPosition: const Offset(16, 16),
          size: const Size(380, 420),
          padding: EdgeInsets.zero,
          onClose: () => _close('controls'),
          child: const ControlsSection(),
        ),
      if (_open.contains('values'))
        MonoDesktopWindow(
          id: 'values',
          title: 'Sliders & Progress',
          initialPosition: const Offset(412, 16),
          size: const Size(340, 300),
          onClose: () => _close('values'),
          child: const ValuesSection(),
        ),
      if (_open.contains('tabs'))
        MonoDesktopWindow(
          id: 'tabs',
          title: 'Tabs',
          initialPosition: const Offset(412, 332),
          size: const Size(340, 230),
          onClose: () => _close('tabs'),
          child: const TabsSection(),
        ),
      if (_open.contains('files'))
        MonoDesktopWindow(
          id: 'files',
          title: 'Files',
          initialPosition: const Offset(768, 16),
          size: const Size(300, 300),
          onClose: () => _close('files'),
          child: FilesSection(onOpen: _about),
        ),
      if (_open.contains('patterns'))
        MonoDesktopWindow(
          id: 'patterns',
          title: 'Patterns & Icons',
          initialPosition: const Offset(768, 332),
          size: const Size(300, 270),
          onClose: () => _close('patterns'),
          child: const PatternsSection(),
        ),
      if (_open.contains('notes'))
        MonoDesktopWindow(
          id: 'notes',
          title: 'Read Me',
          initialPosition: const Offset(16, 452),
          size: const Size(380, 200),
          padding: EdgeInsets.zero,
          onClose: () => _close('notes'),
          child: const NotesSection(),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MonoMenuBar(
          trailing: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(time),
          ),
          menus: <MonoMenu>[
            MonoMenu(
              label: 'About',
              title: const MonoIcon(MonoIcons.info, semanticLabel: 'About'),
              entries: <MonoMenuEntry>[
                MonoMenuItem(label: 'About this kit…', onSelected: _about),
              ],
            ),
            MonoMenu(
              label: 'File',
              entries: <MonoMenuEntry>[
                MonoMenuItem(
                  label: 'New Folder',
                  shortcutLabel: 'Ctrl+N',
                  icon: MonoIcons.folder,
                  onSelected: () {},
                ),
                MonoMenuItem(
                  label: 'Open',
                  shortcutLabel: 'Ctrl+O',
                  onSelected: () {},
                ),
                const MonoMenuItem(label: 'Print…', onSelected: null),
                const MonoMenuDivider(),
                MonoMenuItem(
                  label: 'Close All Windows',
                  onSelected: () => setState(_open.clear),
                ),
              ],
            ),
            const MonoMenu(
              label: 'Edit',
              entries: <MonoMenuEntry>[
                MonoMenuItem(
                  label: 'Undo',
                  shortcutLabel: 'Ctrl+Z',
                  onSelected: null,
                ),
                MonoMenuDivider(),
                MonoMenuItem(
                  label: 'Cut',
                  shortcutLabel: 'Ctrl+X',
                  onSelected: null,
                ),
                MonoMenuItem(
                  label: 'Copy',
                  shortcutLabel: 'Ctrl+C',
                  onSelected: null,
                ),
                MonoMenuItem(
                  label: 'Paste',
                  shortcutLabel: 'Ctrl+V',
                  onSelected: null,
                ),
              ],
            ),
            MonoMenu(
              label: 'View',
              entries: <MonoMenuEntry>[
                MonoMenuItem(
                  label: 'Inverted (white on black)',
                  checked: inverted,
                  onSelected: () => widget.onThemeChanged(
                    t.copyWith(
                      ink: t.paper,
                      paper: t.ink,
                      selectionColor: t.paper.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                MonoMenuItem(
                  label: 'Large pixels (2x)',
                  checked: t.pixel == 2,
                  onSelected: () => widget.onThemeChanged(
                    t.copyWith(pixel: t.pixel == 2 ? 1 : 2),
                  ),
                ),
                const MonoMenuDivider(),
                for (final MonoPattern p in <MonoPattern>[
                  MonoPattern.gray50,
                  MonoPattern.gray25,
                  MonoPattern.brick,
                ])
                  MonoMenuItem(
                    label: 'Desktop: ${p.name}',
                    checked: t.desktopPattern == p,
                    onSelected: () =>
                        widget.onThemeChanged(t.copyWith(desktopPattern: p)),
                  ),
              ],
            ),
            MonoMenu(
              label: 'Windows',
              entries: <MonoMenuEntry>[
                _windowItem('controls', 'Controls'),
                _windowItem('values', 'Sliders & Progress'),
                _windowItem('tabs', 'Tabs'),
                _windowItem('files', 'Files'),
                _windowItem('patterns', 'Patterns & Icons'),
                _windowItem('notes', 'Read Me'),
                const MonoMenuDivider(),
                MonoMenuItem(
                  label: 'Open All',
                  onSelected: () => setState(() => _open.addAll(_all)),
                ),
              ],
            ),
          ],
        ),
        Expanded(
          child: MonoDesktop(
            windows: windows,
            icons: <Widget>[
              MonoDesktopIcon(
                icon: MonoIcons.disk,
                label: 'Kit Disk',
                selected: _selectedIcon == 'disk',
                onSelect: () => setState(() => _selectedIcon = 'disk'),
                onOpen: () => setState(() => _open.addAll(_all)),
              ),
              MonoDesktopIcon(
                icon: MonoIcons.trash,
                label: 'Bin',
                selected: _selectedIcon == 'bin',
                onSelect: () => setState(() => _selectedIcon = 'bin'),
                onOpen: _confirmEmpty,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
