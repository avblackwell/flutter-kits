import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/anchored.dart';
import '../foundation/commands.dart';
import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_tokens.dart';
import 'display.dart';
import 'popover.dart';

/// Gives menu items the controller of the outermost menu, so choosing an
/// item closes the whole menu tree.
class _KitMenuScope extends InheritedWidget {
  const _KitMenuScope({required this.root, required super.child});

  final MenuController root;

  static MenuController? rootOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_KitMenuScope>()?.root;

  @override
  bool updateShouldNotify(_KitMenuScope oldWidget) => root != oldWidget.root;
}

/// The panel that holds menu entries. Focuses its first entry when shown so
/// the arrow keys work straight away.
class KitMenuPanel extends StatefulWidget {
  /// Creates a menu panel holding [children].
  const KitMenuPanel({super.key, required this.children});

  /// The entries: [KitMenuItem], [KitMenuCheckboxItem], [KitSubmenu],
  /// [KitMenuLabel] and [KitMenuSeparator].
  final List<Widget> children;

  @override
  State<KitMenuPanel> createState() => _KitMenuPanelState();
}

class _KitMenuPanelState extends State<KitMenuPanel> {
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'KitMenuPanel');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scope
          ..requestFocus()
          ..nextFocus();
      }
    });
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      role: SemanticsRole.menu,
      explicitChildNodes: true,
      child: FocusScope(
        node: _scope,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: metrics.menuMinWidth),
          child: IntrinsicWidth(
            child: KitPanel(
              padding: EdgeInsets.all(metrics.menuPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _menuOverlay(
  RawMenuOverlayInfo info,
  MenuController root,
  List<Widget> children, {
  KitPlacement placement = KitPlacement.below,
}) {
  return KitAnchoredLayout(
    anchor: info.anchorRect,
    placement: placement,
    point: info.position,
    child: TapRegion(
      groupId: info.tapRegionGroupId,
      child: _KitMenuScope(
        root: root,
        child: KitMenuPanel(children: children),
      ),
    ),
  );
}

/// A menu that drops down from a trigger.
///
/// ```dart
/// KitDropdownMenu(
///   builder: (context, controller) => KitButton(
///     label: 'Options',
///     onPressed: controller.open,
///   ),
///   children: [
///     KitMenuItem(label: 'Rename', onSelected: rename),
///     const KitMenuSeparator(),
///     KitMenuItem(label: 'Delete', onSelected: delete, destructive: true),
///   ],
/// )
/// ```
class KitDropdownMenu extends StatefulWidget {
  /// Creates a dropdown menu.
  const KitDropdownMenu({
    super.key,
    required this.builder,
    required this.children,
    this.controller,
  });

  /// Builds the trigger, which should call `controller.open`.
  final KitAnchorBuilder builder;

  /// The menu's entries.
  final List<Widget> children;

  /// An optional controller. One is created if null.
  final MenuController? controller;

  @override
  State<KitDropdownMenu> createState() => _KitDropdownMenuState();
}

class _KitDropdownMenuState extends State<KitDropdownMenu> {
  MenuController? _owned;

  MenuController get _controller =>
      widget.controller ?? (_owned ??= MenuController());

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _menuOverlay(info, _controller, widget.children),
      builder: (BuildContext context, MenuController controller, _) =>
          widget.builder(context, controller),
    );
  }
}

/// Shows a menu when [child] is right-clicked or long-pressed.
class KitContextMenu extends StatefulWidget {
  /// Creates a context menu region.
  const KitContextMenu({
    super.key,
    required this.child,
    required this.children,
  });

  /// The region that opens the menu.
  final Widget child;

  /// The menu's entries.
  final List<Widget> children;

  @override
  State<KitContextMenu> createState() => _KitContextMenuState();
}

class _KitContextMenuState extends State<KitContextMenu> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _menuOverlay(
            info,
            _controller,
            widget.children,
            placement: KitPlacement.point,
          ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapDown: (TapDownDetails d) =>
            _controller.open(position: d.localPosition),
        onLongPressStart: (LongPressStartDetails d) =>
            _controller.open(position: d.localPosition),
        child: widget.child,
      ),
    );
  }
}

/// A command in a menu.
class KitMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const KitMenuItem({
    super.key,
    required this.label,
    this.onSelected,
    this.leading,
    this.shortcut,
    this.shortcutActivator,
    this.intent,
    this.destructive = false,
    this.closeOnSelect = true,
  });

  /// The item's text.
  final String label;

  /// Called when the item is chosen. Null disables the item, unless
  /// [intent] is given.
  final VoidCallback? onSelected;

  /// An intent to invoke instead of [onSelected]. The item is enabled while
  /// an enabled [Action] for it is in scope.
  final Intent? intent;

  /// The keyboard shortcut to show, written for the platform (`⌘S` or
  /// `Ctrl+S`). Ignored when [shortcut] is given. Showing it does not bind
  /// it: put the same activator in a [Shortcuts] widget.
  final SingleActivator? shortcutActivator;

  /// An optional icon before the label.
  final Widget? leading;

  /// An optional shortcut hint shown at the end, such as "⌘K".
  final String? shortcut;

  /// Whether this item does something destructive.
  final bool destructive;

  /// Whether choosing the item closes the menu.
  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    final String? hint =
        shortcut ??
        (shortcutActivator == null
            ? null
            : kitShortcutLabel(shortcutActivator!));
    return kitBindPress(
      onPressed: onSelected,
      intent: intent,
      builder: (BuildContext context, VoidCallback? onSelected) => Semantics(
        role: SemanticsRole.menuItem,
        child: _MenuRow(
          label: label,
          leading: leading,
          trailing: hint == null
              ? null
              : KitText(hint, size: KitTextSize.xs, muted: !destructive),
          destructive: destructive,
          onPressed: onSelected == null
              ? null
              : () {
                  if (closeOnSelect) {
                    _KitMenuScope.rootOf(context)?.close();
                  }
                  onSelected();
                },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}

/// A menu item that can be checked on and off.
class KitMenuCheckboxItem extends StatelessWidget {
  /// Creates a checkbox menu item.
  const KitMenuCheckboxItem({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.closeOnSelect = false,
  });

  /// The item's text.
  final String label;

  /// Whether the item is checked.
  final bool value;

  /// Called with the new value. Null disables the item.
  final ValueChanged<bool>? onChanged;

  /// Whether choosing the item closes the menu.
  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.menuItemCheckbox,
      checked: value,
      child: _MenuRow(
        label: label,
        leading: value ? const KitIcon(KitGlyph.check) : const SizedBox(),
        onPressed: onChanged == null
            ? null
            : () {
                if (closeOnSelect) {
                  _KitMenuScope.rootOf(context)?.close();
                }
                onChanged!(!value);
              },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'checked'));
  }
}

/// A non-interactive heading inside a menu.
class KitMenuLabel extends StatelessWidget {
  /// Creates a menu heading.
  const KitMenuLabel(this.text, {super.key});

  /// The heading text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return SizedBox(
      height: metrics.menuItemHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            header: true,
            child: KitText(
              text,
              size: KitTextSize.xs,
              weight: KitFontWeight.medium,
              muted: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// A line between groups of menu entries.
class KitMenuSeparator extends StatelessWidget {
  /// Creates a menu separator.
  const KitMenuSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.spaceXs),
      child: const KitSeparator(),
    );
  }
}

/// A menu item that opens a nested menu to its side.
class KitSubmenu extends StatefulWidget {
  /// Creates a submenu.
  const KitSubmenu({
    super.key,
    required this.label,
    required this.children,
    this.leading,
  });

  /// The item's text.
  final String label;

  /// The nested menu's entries.
  final List<Widget> children;

  /// An optional icon before the label.
  final Widget? leading;

  @override
  State<KitSubmenu> createState() => _KitSubmenuState();
}

class _KitSubmenuState extends State<KitSubmenu> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final MenuController root = _KitMenuScope.rootOf(context) ?? _controller;
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _menuOverlay(
            info,
            root,
            widget.children,
            placement: KitPlacement.side,
          ),
      builder: (BuildContext context, MenuController controller, _) =>
          Semantics(
            role: SemanticsRole.menuItem,
            expanded: controller.isOpen,
            child: Shortcuts(
              shortcuts: <ShortcutActivator, Intent>{
                SingleActivator(
                  Directionality.of(context) == TextDirection.rtl
                      ? LogicalKeyboardKey.arrowLeft
                      : LogicalKeyboardKey.arrowRight,
                ): const ActivateIntent(),
              },
              child: _MenuRow(
                label: widget.label,
                leading: widget.leading,
                selected: controller.isOpen,
                trailing: KitIcon(
                  Directionality.of(context) == TextDirection.rtl
                      ? KitGlyph.chevronLeft
                      : KitGlyph.chevronRight,
                ),
                onHover: controller.open,
                onPressed: controller.open,
              ),
            ),
          ),
    );
  }
}

/// One row of a menu: highlight on hover or keyboard focus.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.destructive = false,
    this.selected = false,
    this.onHover,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final bool destructive;
  final bool selected;
  final VoidCallback? onHover;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final MenuController? parent = MenuController.maybeOf(context);
    return MouseRegion(
      onEnter: (_) {
        if (onHover != null) {
          onHover!();
        } else {
          parent?.closeChildren();
        }
      },
      child: KitPressable(
        onPressed: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.menuItem,
          states: <WidgetState>{
            ...states.difference(<WidgetState>{WidgetState.focused}),
            if (states.contains(WidgetState.focused) || selected)
              WidgetState.hovered,
            if (destructive) WidgetState.error,
          },
          iconSize: metrics.iconSize(KitControlSize.sm),
          child: SizedBox(
            height: metrics.menuItemHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
              child: Row(
                spacing: metrics.spaceSm,
                children: <Widget>[
                  if (leading != null)
                    SizedBox.square(
                      dimension: metrics.iconSize(KitControlSize.sm),
                      child: Center(child: leading),
                    ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One menu in a [KitMenubar].
@immutable
class KitMenubarMenu {
  /// Creates a menubar menu.
  const KitMenubarMenu({required this.label, required this.children});

  /// The title shown in the bar.
  final String label;

  /// The menu's entries.
  final List<Widget> children;
}

/// A horizontal bar of menus, as at the top of a desktop window.
///
/// Once one menu is open, hovering another title switches to it.
class KitMenubar extends StatefulWidget {
  /// Creates a menubar.
  const KitMenubar({super.key, required this.menus});

  /// The menus, in order.
  final List<KitMenubarMenu> menus;

  @override
  State<KitMenubar> createState() => _KitMenubarState();
}

class _KitMenubarState extends State<KitMenubar> {
  final MenuController _group = MenuController();

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return RawMenuAnchorGroup(
      controller: _group,
      child: Semantics(
        role: SemanticsRole.menuBar,
        explicitChildNodes: true,
        child: KitSurface(
          part: KitPart.menubar,
          child: SizedBox(
            height: metrics.menubarHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spaceXs),
              child: FocusTraversalGroup(
                child: Row(
                  spacing: metrics.spaceXs,
                  children: <Widget>[
                    for (final KitMenubarMenu menu in widget.menus)
                      _MenubarButton(menu: menu, group: _group),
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

class _MenubarButton extends StatefulWidget {
  const _MenubarButton({required this.menu, required this.group});

  final KitMenubarMenu menu;
  final MenuController group;

  @override
  State<_MenubarButton> createState() => _MenubarButtonState();
}

class _MenubarButtonState extends State<_MenubarButton> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          _menuOverlay(info, _controller, widget.menu.children),
      builder: (BuildContext context, MenuController controller, _) =>
          Semantics(
            role: SemanticsRole.menuItem,
            expanded: controller.isOpen,
            child: MouseRegion(
              onEnter: (_) {
                if (widget.group.isOpen && !controller.isOpen) {
                  widget.group.closeChildren();
                  controller.open();
                }
              },
              child: KitPressable(
                selected: controller.isOpen,
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                builder: (BuildContext context, Set<WidgetState> states) =>
                    KitSurface(
                      part: KitPart.menubarItem,
                      states: states,
                      weight: KitFontWeight.medium,
                      child: SizedBox(
                        height: metrics.menuItemHeight,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: metrics.spaceMd,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(widget.menu.label, maxLines: 1),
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
