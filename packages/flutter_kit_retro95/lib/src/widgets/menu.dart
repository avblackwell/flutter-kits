import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../foundation/glyphs.dart';
import '../theme/retro95_theme.dart';

/// A horizontal menu bar. Children are usually [Retro95Menu]s.
///
/// Built on the framework's [RawMenuAnchorGroup] / [RawMenuAnchor], so it gets
/// standard menu focus traversal (arrow keys), Escape to dismiss and
/// tap-outside-to-close.
///
/// ```dart
/// Retro95MenuBar(children: [
///   Retro95Menu(label: 'File', children: [
///     Retro95MenuItem(label: 'Open...', onPressed: open),
///     const Retro95MenuDivider(),
///     Retro95MenuItem(label: 'Exit', onPressed: exit),
///   ]),
/// ])
/// ```
class Retro95MenuBar extends StatefulWidget {
  /// Creates a menu bar.
  const Retro95MenuBar({super.key, required this.children});

  /// The top-level menus.
  final List<Widget> children;

  @override
  State<Retro95MenuBar> createState() => _Retro95MenuBarState();
}

class _Retro95MenuBarState extends State<Retro95MenuBar> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.menuBar,
      explicitChildNodes: true,
      child: RawMenuAnchorGroup(
        controller: _controller,
        child: _MenuBarScope(
          controller: _controller,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(children: widget.children),
          ),
        ),
      ),
    );
  }
}

class _MenuBarScope extends InheritedWidget {
  const _MenuBarScope({required this.controller, required super.child});

  final MenuController controller;

  static MenuController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MenuBarScope>()?.controller;

  @override
  bool updateShouldNotify(_MenuBarScope oldWidget) =>
      controller != oldWidget.controller;
}

/// A top-level menu inside a [Retro95MenuBar]: a label that opens a drop-down
/// panel of [Retro95MenuItem]s and [Retro95MenuDivider]s.
class Retro95Menu extends StatefulWidget {
  /// Creates a drop-down menu.
  const Retro95Menu({super.key, required this.label, required this.children});

  /// The label shown in the bar.
  final String label;

  /// The menu entries.
  final List<Widget> children;

  @override
  State<Retro95Menu> createState() => _Retro95MenuState();
}

class _Retro95MenuState extends State<Retro95Menu> {
  final MenuController _controller = MenuController();
  final FocusNode _anchorFocus = FocusNode(debugLabel: 'Retro95Menu anchor');
  bool _hovered = false;

  @override
  void dispose() {
    _anchorFocus.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_controller.isOpen) {
      _controller.close();
    } else {
      _controller.open();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _anchorFocus,
      onOpen: () => setState(() {}),
      onClose: () => setState(() {}),
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return Positioned(
          top: info.anchorRect.bottom,
          left: info.anchorRect.left,
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (_) =>
                (_MenuBarScope.maybeOf(context) ?? _controller).close(),
            child: Retro95Theme(
              data: theme,
              child: Semantics(
                scopesRoute: true,
                explicitChildNodes: true,
                role: SemanticsRole.menu,
                label: widget.label,
                child: FocusScope(
                  child: IntrinsicWidth(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 140),
                      child: Retro95Bevel(
                        style: Retro95BevelStyle.window,
                        padding: const EdgeInsets.all(1),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: widget.children,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      builder: (BuildContext context, MenuController controller, Widget? _) {
        final MenuController? bar = _MenuBarScope.maybeOf(context);
        final bool open = controller.isOpen;
        return Semantics(
          role: SemanticsRole.menuItem,
          button: true,
          expanded: open,
          child: Focus(
            focusNode: _anchorFocus,
            child: MouseRegion(
              onEnter: (_) {
                setState(() => _hovered = true);
                // Sliding across the bar switches menus once one is open.
                if (bar != null && bar.isOpen && !open) {
                  controller.open();
                }
              },
              onExit: (_) => setState(() => _hovered = false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: Actions(
                  actions: <Type, Action<Intent>>{
                    ActivateIntent: CallbackAction<ActivateIntent>(
                      onInvoke: (_) => _toggle(),
                    ),
                  },
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: open || _hovered
                          ? Retro95BevelBorder(
                              style: open
                                  ? Retro95BevelStyle.sunkenThin
                                  : Retro95BevelStyle.raisedThin,
                              colors: Retro95BevelColors.fromTheme(theme),
                            )
                          : const Border(),
                    ),
                    child: Padding(
                      padding: open
                          ? const EdgeInsets.fromLTRB(7, 2, 5, 0)
                          : const EdgeInsets.fromLTRB(6, 1, 6, 1),
                      child: Retro95FocusRing(
                        visible: _anchorFocus.hasFocus && !open,
                        child: Retro95Label(child: Text(widget.label)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A command inside a [Retro95Menu].
class Retro95MenuItem extends StatefulWidget {
  /// Creates a menu command. A null [onPressed] shows it disabled.
  const Retro95MenuItem({
    super.key,
    required this.label,
    required this.onPressed,
    this.shortcutLabel,
    this.checked = false,
  });

  /// The command name.
  final String label;

  /// Called when chosen. The menu closes first.
  final VoidCallback? onPressed;

  /// Right-aligned shortcut hint such as "Ctrl+O". Display only.
  final String? shortcutLabel;

  /// Whether to show a check mark in the left gutter.
  final bool checked;

  @override
  State<Retro95MenuItem> createState() => _Retro95MenuItemState();
}

class _Retro95MenuItemState extends State<Retro95MenuItem> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'Retro95MenuItem');

  bool get _enabled => widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  void _activate() {
    final VoidCallback? onPressed = widget.onPressed;
    if (onPressed == null) {
      return;
    }
    (_MenuBarScope.maybeOf(context) ?? MenuController.maybeOf(context))
        ?.close();
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool highlighted = _focusNode.hasFocus;
    final Color fg = highlighted ? theme.selectionText : theme.text;
    final String? shortcut = widget.shortcutLabel;

    Widget text(String s) => _enabled
        ? Text(s, style: theme.textStyle.copyWith(color: fg))
        : Retro95Label(enabled: false, child: Text(s));

    return Semantics(
      role: SemanticsRole.menuItem,
      button: true,
      enabled: _enabled,
      checked: widget.checked ? true : null,
      child: FocusableActionDetector(
        focusNode: _focusNode,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: MouseRegion(
          onEnter: (_) => _focusNode.requestFocus(),
          onExit: (_) => _focusNode.unfocus(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _enabled ? _activate : null,
            child: ColoredBox(
              color: highlighted ? theme.selection : const Color(0x00000000),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 3, 16, 3),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 16,
                      child: widget.checked
                          ? Retro95GlyphIcon(
                              Retro95Glyph.check,
                              color: _enabled ? fg : theme.disabledText,
                              size: const Size(7, 7),
                            )
                          : null,
                    ),
                    Expanded(child: text(widget.label)),
                    if (shortcut != null) ...<Widget>[
                      const SizedBox(width: 24),
                      text(shortcut),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An etched separator line between groups of [Retro95MenuItem]s.
class Retro95MenuDivider extends StatelessWidget {
  /// Creates a menu separator.
  const Retro95MenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(height: 1, child: ColoredBox(color: theme.shadow)),
          SizedBox(height: 1, child: ColoredBox(color: theme.highlight)),
        ],
      ),
    );
  }
}
