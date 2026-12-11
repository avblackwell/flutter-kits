import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/mono_icons.dart';
import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';
import 'mono_list.dart';

/// Something that can appear in a menu: a [MonoMenuItem] or a
/// [MonoMenuDivider].
@immutable
abstract class MonoMenuEntry {
  /// Const constructor for subclasses.
  const MonoMenuEntry();
}

/// A selectable menu command.
class MonoMenuItem extends MonoMenuEntry {
  /// Creates a menu item. A null [onSelected] shows the item dithered.
  const MonoMenuItem({
    required this.label,
    required this.onSelected,
    this.shortcutLabel,
    this.checked = false,
    this.icon,
  });

  /// Item text.
  final String label;

  /// Called when chosen. The menu closes first.
  final VoidCallback? onSelected;

  /// Right-aligned hint such as `Ctrl+S`. Display only; bind the actual
  /// shortcut with [Shortcuts] or [CallbackShortcuts].
  final String? shortcutLabel;

  /// Draws a check mark in the left gutter.
  final bool checked;

  /// Optional small bitmap in the left gutter.
  final MonoBitmap? icon;
}

/// A dotted separator line between groups of menu items.
class MonoMenuDivider extends MonoMenuEntry {
  /// Creates a separator.
  const MonoMenuDivider();
}

/// A titled pull-down menu for [MonoMenuBar].
@immutable
class MonoMenu {
  /// Creates a menu.
  const MonoMenu({required this.label, required this.entries, this.title});

  /// Label used for semantics, and shown in the bar unless [title] is set.
  final String label;

  /// Optional custom widget for the bar (for example an icon-only menu).
  final Widget? title;

  /// The menu contents.
  final List<MonoMenuEntry> entries;
}

/// A desktop menu bar with pull-down menus.
///
/// Click a title to open its menu; while one is open, moving the pointer
/// across the bar switches menus. Arrow keys move between items, Enter
/// chooses and Escape closes.
class MonoMenuBar extends StatefulWidget {
  /// Creates a menu bar.
  const MonoMenuBar({super.key, required this.menus, this.trailing});

  /// Menus, left to right.
  final List<MonoMenu> menus;

  /// Optional widget at the right end, such as a clock.
  final Widget? trailing;

  @override
  State<MonoMenuBar> createState() => _MonoMenuBarState();
}

class _MonoMenuBarState extends State<MonoMenuBar> {
  final MenuController _group = MenuController();

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawMenuAnchorGroup(
        controller: _group,
        child: CustomPaint(
          painter: _BarPainter(theme),
          child: Padding(
            padding: EdgeInsets.only(bottom: theme.stroke, left: 6, right: 6),
            child: Row(
              children: <Widget>[
                for (final MonoMenu menu in widget.menus)
                  _MenuBarButton(menu: menu, group: _group),
                const Spacer(),
                ?widget.trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.theme);

  final MonoThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    MonoPainting.fill(canvas, Offset.zero & size, theme.paper);
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(0, size.height - theme.stroke, size.width, theme.stroke),
      theme.ink,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.theme != theme;
}

class _MenuBarButton extends StatefulWidget {
  const _MenuBarButton({required this.menu, required this.group});

  final MonoMenu menu;
  final MenuController group;

  @override
  State<_MenuBarButton> createState() => _MenuBarButtonState();
}

class _MenuBarButtonState extends State<_MenuBarButton> {
  final MenuController _controller = MenuController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'MonoMenuBar title');
  bool _open = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _toggle() =>
      _controller.isOpen ? _controller.close() : _controller.open();

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _focusNode,
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _MenuOverlay(
            info: info,
            anchor: info.anchorRect.bottomLeft,
            entries: widget.menu.entries,
            onClose: _controller.close,
            theme: theme,
          ),
      child: Semantics(
        container: true,
        button: true,
        expanded: _open,
        label: widget.menu.label,
        excludeSemantics: true,
        child: FocusableActionDetector(
          focusNode: _focusNode,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          onShowHoverHighlight: (bool hovering) {
            if (hovering && widget.group.isOpen && !_controller.isOpen) {
              _controller.open();
            }
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _toggle(),
            ),
          },
          child: GestureDetector(
            onTap: _toggle,
            excludeFromSemantics: true,
            child: MonoInverted(
              inverted: _open,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: MonoFocusRing(
                  focused: _focused,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child:
                      widget.menu.title ??
                      Builder(
                        builder: (BuildContext context) => Text(
                          widget.menu.label,
                          style: MonoTheme.of(context).titleStyle,
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuOverlay extends StatelessWidget {
  const _MenuOverlay({
    required this.info,
    required this.anchor,
    required this.entries,
    required this.onClose,
    required this.theme,
    this.minWidth = 0,
    this.checkedFirstFocus = false,
  });

  final RawMenuOverlayInfo info;
  final Offset anchor;
  final List<MonoMenuEntry> entries;
  final VoidCallback onClose;
  final MonoThemeData theme;
  final double minWidth;
  final bool checkedFirstFocus;

  @override
  Widget build(BuildContext context) {
    return CustomSingleChildLayout(
      delegate: _MenuLayout(anchor),
      child: TapRegion(
        groupId: info.tapRegionGroupId,
        child: MonoTheme(
          data: theme,
          child: Actions(
            actions: <Type, Action<Intent>>{
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) => onClose(),
              ),
            },
            child: FocusScope(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: minWidth),
                  child: MonoFrame(
                    shadow: true,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: IntrinsicWidth(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildItems(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildItems() {
    int? autofocusIndex;
    for (int i = 0; i < entries.length; i++) {
      final MonoMenuEntry e = entries[i];
      if (e is MonoMenuItem && e.onSelected != null) {
        if (!checkedFirstFocus || e.checked) {
          autofocusIndex = i;
          break;
        }
        autofocusIndex ??= i;
      }
    }
    return <Widget>[
      for (int i = 0; i < entries.length; i++)
        switch (entries[i]) {
          final MonoMenuItem item => _MenuItemTile(
            item: item,
            onClose: onClose,
            autofocus: i == autofocusIndex,
          ),
          _ => const MonoDivider(dotted: true, margin: 3),
        },
    ];
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double dx = anchor.dx.clamp(
      0.0,
      math.max(0.0, size.width - childSize.width),
    );
    double dy = anchor.dy;
    if (dy + childSize.height > size.height) {
      dy = math.max(0, size.height - childSize.height);
    }
    return Offset(dx, dy);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) => oldDelegate.anchor != anchor;
}

class _MenuItemTile extends StatefulWidget {
  const _MenuItemTile({
    required this.item,
    required this.onClose,
    required this.autofocus,
  });

  final MonoMenuItem item;
  final VoidCallback onClose;
  final bool autofocus;

  @override
  State<_MenuItemTile> createState() => _MenuItemTileState();
}

class _MenuItemTileState extends State<_MenuItemTile> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'MonoMenuItem');
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _choose() {
    widget.onClose();
    widget.item.onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final MonoMenuItem item = widget.item;
    final bool enabled = item.onSelected != null;
    final bool highlighted = enabled && _focused;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      checked: item.checked ? true : null,
      label: item.label,
      excludeSemantics: true,
      onTap: enabled ? _choose : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        // Hovering moves focus, so pointer and keyboard share one highlight.
        onShowHoverHighlight: (bool v) {
          if (v) {
            _focusNode.requestFocus();
          }
        },
        onFocusChange: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _choose(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _choose : null,
          child: MonoInverted(
            inverted: highlighted,
            child: MonoDisabledMask(
              enabled: enabled,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 2, 12, 2),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 16,
                      child: item.checked
                          ? const Center(child: MonoIcon(MonoIcons.check))
                          : item.icon != null
                          ? Center(child: MonoIcon(item.icon!))
                          : null,
                    ),
                    const SizedBox(width: 2),
                    Expanded(child: Text(item.label)),
                    if (item.shortcutLabel != null) ...<Widget>[
                      const SizedBox(width: 24),
                      Text(item.shortcutLabel!),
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

/// Opens a menu of [entries] from any widget: a context menu, a toolbar
/// button, and so on. Call `controller.open()` from [builder], optionally
/// with a position relative to the anchor's top-left corner.
class MonoMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const MonoMenuAnchor({
    super.key,
    required this.entries,
    required this.builder,
  });

  /// Menu contents.
  final List<MonoMenuEntry> entries;

  /// Builds the anchor; use the controller to open and close the menu.
  final Widget Function(BuildContext context, MenuController controller)
  builder;

  @override
  State<MonoMenuAnchor> createState() => _MonoMenuAnchorState();
}

class _MonoMenuAnchorState extends State<MonoMenuAnchor> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _MenuOverlay(
            info: info,
            anchor: info.position != null
                ? info.anchorRect.topLeft + info.position!
                : info.anchorRect.bottomLeft,
            entries: widget.entries,
            onClose: _controller.close,
            theme: theme,
          ),
      builder: (BuildContext context, MenuController controller, Widget? _) =>
          widget.builder(context, controller),
    );
  }
}

/// One choice in a [MonoPopUpButton].
@immutable
class MonoPopUpItem<T> {
  /// Creates a choice.
  const MonoPopUpItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value reported when chosen.
  final T value;

  /// Text shown in the button and the menu.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A drop-down chooser: a shadowed box showing the current choice with a
/// small triangle. The menu opens over the box with the current choice
/// checked.
class MonoPopUpButton<T> extends StatefulWidget {
  /// Creates a pop-up button.
  const MonoPopUpButton({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.minWidth = 120,
  });

  /// The choices.
  final List<MonoPopUpItem<T>> items;

  /// The current value. Should match one item's value.
  final T value;

  /// Called with the new value. Null disables the button.
  final ValueChanged<T>? onChanged;

  /// Label read by screen readers.
  final String? semanticLabel;

  /// Minimum width.
  final double minWidth;

  @override
  State<MonoPopUpButton<T>> createState() => _MonoPopUpButtonState<T>();
}

class _MonoPopUpButtonState<T> extends State<MonoPopUpButton<T>> {
  final MenuController _controller = MenuController();
  bool _focused = false;
  bool _open = false;

  String get _currentLabel {
    for (final MonoPopUpItem<T> item in widget.items) {
      if (item.value == widget.value) {
        return item.label;
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final bool enabled = widget.onChanged != null;
    return RawMenuAnchor(
      controller: _controller,
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _MenuOverlay(
            info: info,
            anchor: info.anchorRect.topLeft,
            minWidth: info.anchorRect.width,
            checkedFirstFocus: true,
            theme: theme,
            onClose: _controller.close,
            entries: <MonoMenuEntry>[
              for (final MonoPopUpItem<T> item in widget.items)
                MonoMenuItem(
                  label: item.label,
                  checked: item.value == widget.value,
                  onSelected: item.enabled
                      ? () => widget.onChanged?.call(item.value)
                      : null,
                ),
            ],
          ),
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        expanded: _open,
        label: widget.semanticLabel,
        value: _currentLabel,
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _controller.open(),
            ),
          },
          child: GestureDetector(
            onTap: enabled ? _controller.open : null,
            excludeFromSemantics: true,
            child: MonoFrame(
              shadow: true,
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
              child: MonoDisabledMask(
                enabled: enabled,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    MonoFocusRing(
                      focused: _focused,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ConstrainedBox(
                        // Room left for padding, frame, gap and arrow.
                        constraints: BoxConstraints(
                          minWidth: math.max(0, widget.minWidth - 40),
                        ),
                        child: ExcludeSemantics(
                          child: Text(_currentLabel, style: theme.bodyStyle),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const MonoIcon(MonoIcons.arrowDown),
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
