import 'package:flutter/widgets.dart';

import '../painting/mono_icons.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';
import 'mono_list.dart';
import 'mono_window.dart';

/// Describes one window on a [MonoDesktop].
@immutable
class MonoDesktopWindow {
  /// Creates a window description.
  const MonoDesktopWindow({
    required this.id,
    required this.title,
    required this.child,
    this.initialPosition = const Offset(40, 40),
    this.size = const Size(320, 220),
    this.onClose,
    this.padding = const EdgeInsets.all(8),
  });

  /// Stable identity, used to keep position and stacking order.
  final Object id;

  /// Title bar text.
  final String title;

  /// Window contents.
  final Widget child;

  /// Where the window first appears, relative to the desktop.
  final Offset initialPosition;

  /// Outer size of the window.
  final Size size;

  /// Called by the close box. Typically removes this entry from the list.
  final VoidCallback? onClose;

  /// Padding inside the window.
  final EdgeInsets padding;
}

/// A dithered desktop that hosts draggable, overlapping [MonoWindow]s and
/// optional desktop [icons].
///
/// Clicking a window brings it to the front and makes it active. Dragging
/// a title bar moves it; windows are kept partly on screen.
class MonoDesktop extends StatefulWidget {
  /// Creates a desktop.
  const MonoDesktop({
    super.key,
    required this.windows,
    this.icons = const <Widget>[],
  });

  /// Windows to show, in any order. Stacking order is managed internally.
  final List<MonoDesktopWindow> windows;

  /// Widgets (usually [MonoDesktopIcon]s) laid out down the right edge.
  final List<Widget> icons;

  @override
  State<MonoDesktop> createState() => _MonoDesktopState();
}

class _MonoDesktopState extends State<MonoDesktop> {
  final Map<Object, Offset> _positions = <Object, Offset>{};
  final List<Object> _order = <Object>[];

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(MonoDesktop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final Set<Object> ids = <Object>{
      for (final MonoDesktopWindow w in widget.windows) w.id,
    };
    _order.removeWhere((Object id) => !ids.contains(id));
    _positions.removeWhere((Object id, Offset _) => !ids.contains(id));
    for (final MonoDesktopWindow w in widget.windows) {
      if (!_positions.containsKey(w.id)) {
        _positions[w.id] = w.initialPosition;
        _order.add(w.id);
      }
    }
  }

  void _raise(Object id) {
    if (_order.last != id) {
      setState(() {
        _order
          ..remove(id)
          ..add(id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final Map<Object, MonoDesktopWindow> byId = <Object, MonoDesktopWindow>{
      for (final MonoDesktopWindow w in widget.windows) w.id: w,
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final Size area = c.biggest;
        return ClipRect(
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: MonoPatternBox(pattern: theme.desktopPattern),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Column(
                  children: <Widget>[
                    for (final Widget icon in widget.icons)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: icon,
                      ),
                  ],
                ),
              ),
              for (final Object id in _order)
                Positioned(
                  key: ValueKey<Object>(id),
                  left: _positions[id]!.dx,
                  top: _positions[id]!.dy,
                  child: Listener(
                    onPointerDown: (_) => _raise(id),
                    child: FocusTraversalGroup(
                      child: MonoWindow(
                        title: byId[id]!.title,
                        active: id == _order.last,
                        width: byId[id]!.size.width,
                        height: byId[id]!.size.height,
                        padding: byId[id]!.padding,
                        onClose: byId[id]!.onClose,
                        onTitleBarDrag: (DragUpdateDetails d) {
                          setState(() {
                            final Offset next = _positions[id]! + d.delta;
                            _positions[id] = Offset(
                              next.dx.clamp(
                                -byId[id]!.size.width + 48,
                                area.width - 48,
                              ),
                              next.dy.clamp(
                                0,
                                area.height - MonoWindow.titleBarHeight,
                              ),
                            );
                          });
                        },
                        child: byId[id]!.child,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A desktop icon: a bitmap above a label. Selected icons invert; double
/// tap (or Enter when focused) opens.
class MonoDesktopIcon extends StatefulWidget {
  /// Creates a desktop icon.
  const MonoDesktopIcon({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onSelect,
    this.onOpen,
  });

  /// The bitmap, drawn at 2x.
  final MonoBitmap icon;

  /// Caption under the icon.
  final String label;

  /// Whether the icon is highlighted.
  final bool selected;

  /// Called on single tap.
  final VoidCallback? onSelect;

  /// Called on double tap or Enter.
  final VoidCallback? onOpen;

  @override
  State<MonoDesktopIcon> createState() => _MonoDesktopIconState();
}

class _MonoDesktopIconState extends State<MonoDesktopIcon> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onOpen,
      child: FocusableActionDetector(
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onFocusChange: (bool v) {
          if (v) {
            widget.onSelect?.call();
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onOpen?.call(),
          ),
        },
        child: MonoClickDetector(
          onTap: widget.onSelect,
          onDoubleTap: widget.onOpen,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              MonoInverted(
                inverted: widget.selected,
                child: MonoIcon(widget.icon, scale: theme.pixel * 2),
              ),
              const SizedBox(height: 2),
              MonoInverted(
                inverted: widget.selected,
                child: ColoredBox(
                  color: widget.selected ? theme.ink : theme.paper,
                  child: MonoFocusRing(
                    focused: _focused,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 1,
                    ),
                    child: Text(widget.label, maxLines: 1, softWrap: false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
