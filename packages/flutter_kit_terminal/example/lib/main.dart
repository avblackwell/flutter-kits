import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';

import 'sections.dart';

void main() => runApp(const GalleryApp());

/// Root of the gallery. Holds the user-adjustable theme settings.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  TerminalPhosphor _phosphor = TerminalPhosphor.green;
  TerminalBorderStyle _border = TerminalBorderStyle.single;
  bool _scanlines = true;
  bool _flicker = true;

  TerminalThemeData get _theme =>
      TerminalThemeData.phosphor(_phosphor).copyWith(
        // Bundled so the web build is monospace; native builds also find a
        // system monospace font through the default fallbacks.
        textStyle: TerminalThemeData.defaultTextStyle.copyWith(
          fontFamily: 'DejaVu Sans Mono',
        ),
        borderStyle: _border,
        flicker: _flicker,
        scanlineOpacity: _scanlines ? null : 0,
      );

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = _theme;
    final GallerySettings settings = GallerySettings(
      phosphor: _phosphor,
      border: _border,
      scanlines: _scanlines,
      flicker: _flicker,
      onPhosphor: (TerminalPhosphor p) => setState(() => _phosphor = p),
      onBorder: (TerminalBorderStyle b) => setState(() => _border = b),
      onScanlines: (bool v) => setState(() => _scanlines = v),
      onFlicker: (bool v) => setState(() => _flicker = v),
    );
    return WidgetsApp(
      title: 'flutter_kit_terminal gallery',
      color: theme.foreground,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
          PageRouteBuilder<T>(
            settings: s,
            pageBuilder: (
              BuildContext c,
              Animation<double> a,
              Animation<double> b2,
            ) => b(c),
          ),
      // The CRT surface wraps the navigator so dialogs get scanlines too.
      builder: (BuildContext context, Widget? child) => AnimatedTerminalTheme(
        data: theme,
        child: CrtScreen(child: child!),
      ),
      home: Gallery(settings: settings),
    );
  }
}

/// Current settings plus callbacks to change them.
@immutable
class GallerySettings {
  const GallerySettings({
    required this.phosphor,
    required this.border,
    required this.scanlines,
    required this.flicker,
    required this.onPhosphor,
    required this.onBorder,
    required this.onScanlines,
    required this.onFlicker,
  });

  final TerminalPhosphor phosphor;
  final TerminalBorderStyle border;
  final bool scanlines;
  final bool flicker;
  final ValueChanged<TerminalPhosphor> onPhosphor;
  final ValueChanged<TerminalBorderStyle> onBorder;
  final ValueChanged<bool> onScanlines;
  final ValueChanged<bool> onFlicker;
}

class Gallery extends StatefulWidget {
  const Gallery({super.key, required this.settings});

  final GallerySettings settings;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  // On the web, `?section=N` opens a given section (handy for screenshots).
  int _section = (int.tryParse(Uri.base.queryParameters['section'] ?? '') ?? 0)
      .clamp(0, gallerySections.length - 1);
  final ScrollController _navScroll = ScrollController();
  final ScrollController _bodyScroll = ScrollController();

  @override
  void dispose() {
    _navScroll.dispose();
    _bodyScroll.dispose();
    super.dispose();
  }

  void _cyclePhosphor() {
    const List<TerminalPhosphor> all = TerminalPhosphor.values;
    widget.settings.onPhosphor(
      all[(widget.settings.phosphor.index + 1) % all.length],
    );
  }

  Future<void> _showHelp() => showTerminalDialog<void>(
    context: context,
    builder: (BuildContext context) => TerminalDialog(
      title: 'Help',
      content: const Text(
        'TAB / SHIFT+TAB  move focus\n'
        'ENTER / SPACE    activate\n'
        'ARROWS           sliders, tabs, menus, radios\n'
        '1-9              pick a tab (tab bar focused)\n'
        'ESC              close menus and dialogs\n'
        'F1  help    F2  cycle phosphor',
      ),
      actions: <Widget>[
        TerminalButton(
          label: 'OK',
          variant: TerminalButtonVariant.primary,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  List<TerminalMenu> get _menus {
    final GallerySettings s = widget.settings;
    return <TerminalMenu>[
      TerminalMenu(
        label: 'File',
        items: <TerminalMenuItem>[
          TerminalMenuItem(
            label: 'Help',
            shortcutLabel: 'F1',
            onSelected: _showHelp,
          ),
          const TerminalMenuItem.divider(),
          const TerminalMenuItem(
            label: 'Quit',
            shortcutLabel: '^Q',
            onSelected: null,
          ),
        ],
      ),
      TerminalMenu(
        label: 'View',
        items: <TerminalMenuItem>[
          for (final TerminalPhosphor p in TerminalPhosphor.values)
            TerminalMenuItem(
              label:
                  '${p.name[0].toUpperCase()}${p.name.substring(1)} phosphor',
              checked: s.phosphor == p,
              onSelected: () => s.onPhosphor(p),
            ),
          const TerminalMenuItem.divider(),
          TerminalMenuItem(
            label: 'Scanlines',
            checked: s.scanlines,
            onSelected: () => s.onScanlines(!s.scanlines),
          ),
          TerminalMenuItem(
            label: 'Flicker',
            checked: s.flicker,
            onSelected: () => s.onFlicker(!s.flicker),
          ),
        ],
      ),
      TerminalMenu(
        label: 'Borders',
        items: <TerminalMenuItem>[
          for (final TerminalBorderStyle b in TerminalBorderStyle.values)
            TerminalMenuItem(
              label: b.name,
              checked: s.border == b,
              onSelected: () => s.onBorder(b),
            ),
        ],
      ),
    ];
  }

  void _select(int i) {
    setState(() => _section = i);
    if (_bodyScroll.hasClients) _bodyScroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final GallerySection section = gallerySections[_section];
    final bool wide = MediaQuery.sizeOf(context).width >= 760;

    final Widget body = TerminalWindow(
      title: section.title,
      child: SizedBox.expand(
        child: TerminalScrollbar(
          controller: _bodyScroll,
          child: SingleChildScrollView(
            controller: _bodyScroll,
            padding: EdgeInsets.only(right: theme.cellWidth * 2),
            child: KeyedSubtree(
              key: ValueKey<int>(_section),
              child: section.builder(context),
            ),
          ),
        ),
      ),
    );

    final Widget nav = TerminalBox(
      title: 'Widgets',
      padding: EdgeInsets.symmetric(vertical: theme.spacing),
      child: FocusTraversalGroup(
        child: TerminalScrollbar(
          controller: _navScroll,
          child: ListView(
            controller: _navScroll,
            padding: EdgeInsets.only(right: theme.cellWidth * 1.5),
            children: <Widget>[
              for (int i = 0; i < gallerySections.length; i++)
                TerminalListTile(
                  leading: i.toString().padLeft(2, '0'),
                  title: gallerySections[i].title,
                  selected: i == _section,
                  autofocus: i == _section,
                  onTap: () => _select(i),
                ),
            ],
          ),
        ),
      ),
    );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.f1): _showHelp,
        const SingleActivator(LogicalKeyboardKey.f2): _cyclePhosphor,
      },
      child: FocusScope(
        autofocus: true,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TerminalMenuBar(menus: _menus),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(theme.spacing),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(width: 280, child: nav),
                            SizedBox(width: theme.spacing),
                            Expanded(child: body),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            TerminalDropdown<int>(
                              label: 'Section',
                              width: 18,
                              value: _section,
                              onChanged: _select,
                              items: <TerminalDropdownItem<int>>[
                                for (int i = 0; i < gallerySections.length; i++)
                                  TerminalDropdownItem<int>(
                                    value: i,
                                    label: gallerySections[i].title,
                                  ),
                              ],
                            ),
                            SizedBox(height: theme.spacing),
                            Expanded(child: body),
                          ],
                        ),
                ),
              ),
              TerminalStatusBar(
                message: 'READY',
                hints: <TerminalKeyHint>[
                  TerminalKeyHint(
                    keyLabel: 'F1',
                    label: 'Help',
                    onPressed: _showHelp,
                  ),
                  TerminalKeyHint(
                    keyLabel: 'F2',
                    label: 'Phosphor',
                    onPressed: _cyclePhosphor,
                  ),
                  const TerminalKeyHint(keyLabel: 'TAB', label: 'Focus'),
                  const TerminalKeyHint(keyLabel: 'ESC', label: 'Close'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
