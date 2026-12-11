import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/terminal_control.dart';
import '../theme/terminal_theme.dart';
import 'terminal_box.dart';

/// An entry in a terminal menu.
@immutable
class TerminalMenuItem {
  /// Creates a selectable menu item. A null [onSelected] disables it.
  const TerminalMenuItem({
    required this.label,
    required this.onSelected,
    this.shortcutLabel,
    this.checked,
  }) : isDivider = false;

  /// Creates a separator line.
  const TerminalMenuItem.divider()
    : label = '',
      onSelected = null,
      shortcutLabel = null,
      checked = null,
      isDivider = true;

  /// Item text.
  final String label;

  /// Called when chosen.
  final VoidCallback? onSelected;

  /// Key hint shown at the right, such as `^S`. Display only.
  final String? shortcutLabel;

  /// If non-null, shows a `*` marker when true.
  final bool? checked;

  /// Whether this entry is a separator.
  final bool isDivider;
}

class _CloseMenuIntent extends Intent {
  const _CloseMenuIntent();
}

/// The framed list of items shown when a menu is open.
class _TerminalMenuPanel extends StatelessWidget {
  const _TerminalMenuPanel({required this.items, required this.onClose});

  final List<TerminalMenuItem> items;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final int firstEnabled = items.indexWhere(
      (TerminalMenuItem i) => !i.isDivider && i.onSelected != null,
    );
    final bool anyChecks = items.any((TerminalMenuItem i) => i.checked != null);
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
        SingleActivator(LogicalKeyboardKey.escape): _CloseMenuIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _CloseMenuIntent: CallbackAction<_CloseMenuIntent>(
            onInvoke: (_) => onClose(),
          ),
        },
        child: FocusScope(
          child: DefaultTextStyle.merge(
            style: theme.baseTextStyle,
            child: TerminalBox(
              padding: EdgeInsets.symmetric(vertical: theme.spacing / 2),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < items.length; i++)
                      if (items[i].isDivider)
                        const TerminalDivider()
                      else
                        _item(
                          theme,
                          items[i],
                          autofocus: i == firstEnabled,
                          checks: anyChecks,
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    TerminalThemeData theme,
    TerminalMenuItem item, {
    required bool autofocus,
    required bool checks,
  }) {
    return Semantics(
      button: true,
      label: item.label,
      checked: item.checked,
      enabled: item.onSelected != null,
      child: TerminalControl(
        autofocus: autofocus,
        onActivate: item.onSelected == null
            ? null
            : () {
                onClose();
                item.onSelected!();
              },
        builder: (BuildContext context, Set<WidgetState> states) =>
            TerminalInk.resolve(theme, states).paint(
              theme,
              ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: theme.cellWidth),
                  child: Row(
                    children: <Widget>[
                      if (checks) Text(item.checked ?? false ? '* ' : '  '),
                      Text(item.label),
                      SizedBox(width: theme.cellWidth * 3),
                      const Spacer(),
                      if (item.shortcutLabel != null) Text(item.shortcutLabel!),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}

/// Builds the widget that opens a menu, given whether it is open and a toggle
/// callback.
typedef TerminalMenuAnchorBuilder = Widget Function(
  BuildContext context,
  bool isOpen,
  VoidCallback toggle,
  FocusNode focusNode,
);

/// Anchors a terminal drop-down menu to a widget built by [builder].
///
/// Built on [RawMenuAnchor]: the menu opens below the anchor, closes on an
/// outside tap, Escape or selection, and focus returns to the anchor when it
/// closes. Inside the menu, Up/Down move between items.
class TerminalMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const TerminalMenuAnchor({
    super.key,
    required this.items,
    required this.builder,
  });

  /// Menu entries.
  final List<TerminalMenuItem> items;

  /// Builds the anchor.
  final TerminalMenuAnchorBuilder builder;

  @override
  State<TerminalMenuAnchor> createState() => _TerminalMenuAnchorState();
}

class _TerminalMenuAnchorState extends State<TerminalMenuAnchor> {
  final MenuController _controller = MenuController();
  final FocusNode _anchorFocus = FocusNode(debugLabel: 'TerminalMenuAnchor');

  @override
  void dispose() {
    _anchorFocus.dispose();
    super.dispose();
  }

  void _toggle() =>
      _controller.isOpen ? _controller.close() : _controller.open();

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _anchorFocus,
      onOpen: () => setState(() {}),
      onClose: () {
        setState(() {});
        if (mounted) _anchorFocus.requestFocus();
      },
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return Positioned(
          left: info.anchorRect.left,
          top: info.anchorRect.bottom,
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            child: _TerminalMenuPanel(
              items: widget.items,
              onClose: _controller.close,
            ),
          ),
        );
      },
      builder: (
        BuildContext context,
        MenuController controller,
        Widget? child,
      ) => widget.builder(context, controller.isOpen, _toggle, _anchorFocus),
    );
  }
}

/// A top-level menu in a [TerminalMenuBar].
@immutable
class TerminalMenu {
  /// Creates a menu.
  const TerminalMenu({required this.label, required this.items});

  /// Menu title.
  final String label;

  /// Menu entries.
  final List<TerminalMenuItem> items;
}

/// A horizontal menu bar: ` FILE  EDIT  VIEW  HELP `.
///
/// Left/Right move between menus; Enter, Space or Down opens one.
class TerminalMenuBar extends StatelessWidget {
  /// Creates a menu bar.
  const TerminalMenuBar({super.key, required this.menus});

  /// The menus, left to right.
  final List<TerminalMenu> menus;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
          TraversalDirection.left,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
          TraversalDirection.right,
        ),
      },
      child: FocusTraversalGroup(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: ColoredBox(
            color: theme.foreground.withValues(alpha: 0.12),
            child: Row(
              children: <Widget>[
                for (final TerminalMenu menu in menus)
                  TerminalMenuAnchor(
                    items: menu.items,
                    builder:
                        (
                          BuildContext context,
                          bool isOpen,
                          VoidCallback toggle,
                          FocusNode node,
                        ) => Semantics(
                          button: true,
                          expanded: isOpen,
                          label: menu.label,
                          child: TerminalControl(
                            focusNode: node,
                            selected: isOpen,
                            onActivate: toggle,
                            shortcuts: <ShortcutActivator, Intent>{
                              const SingleActivator(
                                LogicalKeyboardKey.arrowDown,
                              ): const ActivateIntent(),
                            },
                            builder:
                                (
                                  BuildContext context,
                                  Set<WidgetState> states,
                                ) => TerminalInk.resolve(theme, states).paint(
                                  theme,
                                  ExcludeSemantics(
                                    child: Text(
                                      ' ${menu.label.toUpperCase()} ',
                                    ),
                                  ),
                                ),
                          ),
                        ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An option in a [TerminalDropdown].
@immutable
class TerminalDropdownItem<T> {
  /// Creates an option.
  const TerminalDropdownItem({required this.value, required this.label});

  /// The option's value.
  final T value;

  /// The option's text.
  final String label;
}

/// A select box: `Label [ CURRENT     v]`, opening a menu of options.
class TerminalDropdown<T> extends StatelessWidget {
  /// Creates a dropdown.
  const TerminalDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.width = 14,
  });

  /// Options.
  final List<TerminalDropdownItem<T>> items;

  /// The selected value.
  final T? value;

  /// Called with the chosen value. Null disables the dropdown.
  final ValueChanged<T>? onChanged;

  /// Optional label shown before the box.
  final String? label;

  /// Width of the value area in characters.
  final int width;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final String current =
        items
            .where((TerminalDropdownItem<T> i) => i.value == value)
            .map((TerminalDropdownItem<T> i) => i.label)
            .firstOrNull ??
        '';
    final String shown = current.length > width
        ? '${current.substring(0, width - 1)}~'
        : current.padRight(width);
    return TerminalMenuAnchor(
      items: <TerminalMenuItem>[
        for (final TerminalDropdownItem<T> item in items)
          TerminalMenuItem(
            label: item.label,
            checked: item.value == value,
            onSelected: onChanged == null ? null : () => onChanged!(item.value),
          ),
      ],
      builder:
          (
            BuildContext context,
            bool isOpen,
            VoidCallback toggle,
            FocusNode node,
          ) => Semantics(
            button: true,
            expanded: isOpen,
            label: label,
            value: current,
            child: TerminalControl(
              focusNode: node,
              onActivate: onChanged == null ? null : toggle,
              shortcuts: <ShortcutActivator, Intent>{
                const SingleActivator(LogicalKeyboardKey.arrowDown):
                    const ActivateIntent(),
              },
              builder: (BuildContext context, Set<WidgetState> states) {
                final TerminalInk ink = TerminalInk.resolve(theme, states);
                return ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (label != null)
                        Flexible(
                          child: Text(
                            '$label ',
                            style: theme.styleFor(theme.foreground),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      Flexible(
                        child: ink.paint(
                          theme,
                          Text(
                            '[ $shown ${isOpen ? '^' : 'v'}]',
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
    );
  }
}
