import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';

import 'pages.dart';

/// The gallery app: a small desktop with draggable windows that show off
/// every widget in the kit.
class GalleryApp extends StatefulWidget {
  /// Creates the gallery.
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _highContrast = false;

  @override
  Widget build(BuildContext context) {
    return Retro95App(
      title: 'Retro95 UI Gallery',
      debugShowCheckedModeBanner: false,
      theme: _highContrast
          ? Retro95ThemeData.highContrast()
          : Retro95ThemeData.classic(),
      home: GalleryDesktop(
        highContrast: _highContrast,
        onHighContrastChanged: (bool v) => setState(() => _highContrast = v),
      ),
    );
  }
}

/// Identifies a gallery window.
enum GalleryWindow {
  /// Buttons, check boxes, radios, text fields.
  controls('Controls', Retro95IconKind.computer),

  /// Tabs, progress bars, list box, theme switch.
  properties('Properties', Retro95IconKind.folder),

  /// Menu bar, multi-line text, scrollbar, status bar.
  notepad('Notes', Retro95IconKind.document);

  const GalleryWindow(this.title, this.icon);

  /// Title bar text.
  final String title;

  /// Icon used on the desktop, title bar and taskbar.
  final Retro95IconKind icon;
}

class _WindowState {
  _WindowState(this.offset, this.size);

  Offset offset;
  Size size;
  bool open = true;
  bool minimized = false;
  bool maximized = false;
}

/// The desktop surface that hosts the gallery windows and the taskbar.
class GalleryDesktop extends StatefulWidget {
  /// Creates the desktop.
  const GalleryDesktop({
    super.key,
    required this.highContrast,
    required this.onHighContrastChanged,
  });

  /// Whether the high-contrast theme is active.
  final bool highContrast;

  /// Switches theme.
  final ValueChanged<bool> onHighContrastChanged;

  @override
  State<GalleryDesktop> createState() => _GalleryDesktopState();
}

class _GalleryDesktopState extends State<GalleryDesktop> {
  final Map<GalleryWindow, _WindowState> _windows =
      <GalleryWindow, _WindowState>{
        GalleryWindow.controls: _WindowState(
          const Offset(96, 16),
          const Size(380, 360),
        ),
        GalleryWindow.properties: _WindowState(
          const Offset(500, 24),
          const Size(380, 300),
        ),
        GalleryWindow.notepad: _WindowState(
          const Offset(300, 392),
          const Size(460, 300),
        ),
      };

  /// Back-to-front stacking order.
  final List<GalleryWindow> _z = <GalleryWindow>[
    GalleryWindow.notepad,
    GalleryWindow.properties,
    GalleryWindow.controls,
  ];

  final TextEditingController _notes = TextEditingController(
    text: kSampleNotes,
  );
  bool _largeText = false;

  late final Timer _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 10),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    _notes.dispose();
    super.dispose();
  }

  GalleryWindow? get _active {
    for (final GalleryWindow w in _z.reversed) {
      final _WindowState s = _windows[w]!;
      if (s.open && !s.minimized) {
        return w;
      }
    }
    return null;
  }

  void _activate(GalleryWindow w) {
    if (_z.last == w && !_windows[w]!.minimized) {
      return;
    }
    setState(() {
      _windows[w]!
        ..open = true
        ..minimized = false;
      _z
        ..remove(w)
        ..add(w);
    });
  }

  String get _clockLabel {
    final int h = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    final String m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m ${_now.hour < 12 ? 'AM' : 'PM'}';
  }

  Widget _content(GalleryWindow w) => switch (w) {
    GalleryWindow.controls => const ControlsPage(),
    GalleryWindow.properties => PropertiesPage(
      highContrast: widget.highContrast,
      onHighContrastChanged: widget.onHighContrastChanged,
    ),
    GalleryWindow.notepad => NotesPage(
      controller: _notes,
      largeText: _largeText,
    ),
  };

  Widget _buildWindow(GalleryWindow w, BoxConstraints desk) {
    final _WindowState s = _windows[w]!;
    final bool max = s.maximized;
    final Widget window = Retro95Window(
      title: w.title,
      icon: Retro95Icon(w.icon, size: 16),
      active: _active == w,
      maximized: max,
      onActivate: () => _activate(w),
      onMinimize: () => setState(() => s.minimized = true),
      onMaximize: () => setState(() => s.maximized = !s.maximized),
      onTitleBarDoubleTap: () => setState(() => s.maximized = !s.maximized),
      onClose: () => setState(() => s.open = false),
      onTitleBarDragUpdate: max
          ? null
          : (DragUpdateDetails d) => setState(() => s.offset += d.delta),
      menuBar: w == GalleryWindow.notepad
          ? NotesMenuBar(
              controller: _notes,
              largeText: _largeText,
              onLargeTextChanged: (bool v) => setState(() => _largeText = v),
              onExit: () => setState(() => s.open = false),
            )
          : null,
      statusBar: w == GalleryWindow.notepad
          ? const Retro95StatusBar(
              fields: <Retro95StatusField>[
                Retro95StatusField(flex: 1, child: Text('For help, open Help')),
                Retro95StatusField(width: 90, child: Text('Ln 1, Col 1')),
              ],
            )
          : null,
      child: _content(w),
    );
    // Keys keep each window's state attached to it when the stacking order
    // changes.
    if (max) {
      return Positioned.fill(key: ValueKey<GalleryWindow>(w), child: window);
    }
    return Positioned(
      key: ValueKey<GalleryWindow>(w),
      left: s.offset.dx,
      top: s.offset.dy,
      width: s.size.width,
      height: s.size.height,
      child: window,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return ColoredBox(
      color: theme.desktop,
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) => Stack(
                children: <Widget>[
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Column(
                      children: <Widget>[
                        for (final GalleryWindow w in GalleryWindow.values)
                          _DesktopIcon(
                            label: w.title,
                            kind: w.icon,
                            onOpen: () => _activate(w),
                          ),
                      ],
                    ),
                  ),
                  for (final GalleryWindow w in _z)
                    if (_windows[w]!.open && !_windows[w]!.minimized)
                      _buildWindow(w, c),
                ],
              ),
            ),
          ),
          Retro95Taskbar(
            leading: Retro95Button(
              onPressed: () => showRetro95MessageBox(
                context: context,
                title: 'Retro95 UI',
                message:
                    'This launcher is a regular Retro95Button.\n'
                    'Double-click the desktop icons to reopen windows.',
              ),
              minSize: const Size(54, 22),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Retro95Icon(Retro95IconKind.computer, size: 16),
                  SizedBox(width: 3),
                  Text('Launch', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            tasks: <Widget>[
              for (final GalleryWindow w in GalleryWindow.values)
                if (_windows[w]!.open)
                  Retro95TaskButton(
                    label: w.title,
                    icon: Retro95Icon(w.icon, size: 16),
                    active: _active == w,
                    onPressed: () {
                      if (_active == w) {
                        setState(() => _windows[w]!.minimized = true);
                      } else {
                        _activate(w);
                      }
                    },
                  ),
            ],
            tray: Text(_clockLabel),
          ),
        ],
      ),
    );
  }
}

class _DesktopIcon extends StatelessWidget {
  const _DesktopIcon({
    required this.label,
    required this.kind,
    required this.onOpen,
  });

  final String label;
  final Retro95IconKind kind;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return Semantics(
      button: true,
      label: 'Open $label',
      onTap: onOpen,
      child: GestureDetector(
        excludeFromSemantics: true,
        onDoubleTap: onOpen,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Column(
            children: <Widget>[
              Retro95Icon(kind),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textStyle.copyWith(color: theme.selectionText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
