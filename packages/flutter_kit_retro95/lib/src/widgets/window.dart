/// @docImport 'layout.dart';
/// @docImport 'menu.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../foundation/glyphs.dart';
import '../theme/retro95_theme.dart';
import 'button.dart';

/// A window frame with a gradient title bar, caption buttons, and optional
/// menu bar and status bar.
///
/// [Retro95Window] only draws the frame. Where it sits is up to you: put it in
/// a [Stack] and update its position from [onTitleBarDragUpdate] to make it
/// draggable (see the gallery's desktop).
class Retro95Window extends StatelessWidget {
  /// Creates a window frame.
  const Retro95Window({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.active = true,
    this.maximized = false,
    this.onClose,
    this.onMinimize,
    this.onMaximize,
    this.onHelp,
    this.menuBar,
    this.statusBar,
    this.onTitleBarDragUpdate,
    this.onTitleBarDoubleTap,
    this.onActivate,
    this.expandBody = true,
  });

  /// Title bar text.
  final String title;

  /// Window content.
  final Widget child;

  /// Small icon shown at the left of the title bar (16x16 works best).
  final Widget? icon;

  /// Whether the window has focus. Inactive windows get a grey title bar.
  final bool active;

  /// Whether the maximize button shows the "restore" glyph instead.
  final bool maximized;

  /// Close button handler. The button is hidden when this and the other
  /// caption callbacks are all null.
  final VoidCallback? onClose;

  /// Minimize button handler. Hidden when null.
  final VoidCallback? onMinimize;

  /// Maximize / restore button handler. Hidden when null.
  final VoidCallback? onMaximize;

  /// Help ("?") button handler. Hidden when null.
  final VoidCallback? onHelp;

  /// Optional menu bar shown below the title, typically a [Retro95MenuBar].
  final Widget? menuBar;

  /// Optional status bar at the bottom, typically a [Retro95StatusBar].
  final Widget? statusBar;

  /// Called while the title bar is dragged.
  final GestureDragUpdateCallback? onTitleBarDragUpdate;

  /// Called when the title bar is double-tapped (usually toggles maximize).
  final VoidCallback? onTitleBarDoubleTap;

  /// Called on any pointer down inside the window, to bring it to the front.
  final VoidCallback? onActivate;

  /// Whether [child] fills the height the window is given. Leave true for
  /// windows with a fixed or maximum height. Set false to size the window to
  /// its content (dialogs, or a window inside a scroll view), which also
  /// makes it safe to use under [IntrinsicWidth].
  final bool expandBody;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final Widget? menuBar = this.menuBar;
    final Widget? statusBar = this.statusBar;

    final Widget body = Padding(
      padding: const EdgeInsets.only(top: 2),
      child: child,
    );

    final Widget frame = Retro95Bevel(
      style: Retro95BevelStyle.window,
      padding: const EdgeInsets.all(1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _TitleBar(window: this, theme: theme),
          ?menuBar,
          if (expandBody) Flexible(child: body) else body,
          if (statusBar != null)
            Padding(padding: const EdgeInsets.only(top: 2), child: statusBar),
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: onActivate == null ? null : (_) => onActivate!(),
        child: frame,
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.window, required this.theme});

  final Retro95Window window;
  final Retro95ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final bool active = window.active;
    final Widget? icon = window.icon;
    final Color fg = active ? theme.titleText : theme.inactiveTitleText;

    Widget caption(Retro95Glyph glyph, VoidCallback onPressed, String label) =>
        Retro95Button(
          onPressed: onPressed,
          minSize: Retro95Metrics.captionButtonSize,
          padding: EdgeInsets.zero,
          semanticLabel: label,
          focusable: false,
          child: Retro95GlyphIcon(glyph, color: theme.text),
        );

    final VoidCallback? onMinimize = window.onMinimize;
    final VoidCallback? onMaximize = window.onMaximize;
    final VoidCallback? onClose = window.onClose;
    final VoidCallback? onHelp = window.onHelp;

    return Container(
      height: Retro95Metrics.titleBarHeight,
      padding: const EdgeInsets.only(left: 2, right: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: active
              ? <Color>[theme.activeTitleStart, theme.activeTitleEnd]
              : <Color>[theme.inactiveTitleStart, theme.inactiveTitleEnd],
        ),
      ),
      child: Row(
        children: <Widget>[
          // Only the icon + title area is draggable, so caption buttons
          // don't wait on the double-tap recognizer before firing.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: window.onTitleBarDragUpdate,
              onDoubleTap: window.onTitleBarDoubleTap,
              child: Row(
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    SizedBox.square(dimension: 16, child: icon),
                    const SizedBox(width: 3),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        window.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          color: fg,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onHelp != null) ...<Widget>[
            caption(Retro95Glyph.help, onHelp, 'Help'),
            const SizedBox(width: 2),
          ],
          if (onMinimize != null)
            caption(Retro95Glyph.minimize, onMinimize, 'Minimize'),
          if (onMaximize != null)
            caption(
              window.maximized ? Retro95Glyph.restore : Retro95Glyph.maximize,
              onMaximize,
              window.maximized ? 'Restore' : 'Maximize',
            ),
          if (onClose != null) ...<Widget>[
            const SizedBox(width: 2),
            caption(Retro95Glyph.close, onClose, 'Close'),
          ],
        ],
      ),
    );
  }
}
