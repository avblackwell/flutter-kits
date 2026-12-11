import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';
import 'pixel_button.dart';

/// An entry in a [PixelMenu].
@immutable
class PixelMenuItem {
  /// Creates a menu entry.
  const PixelMenuItem({
    required this.label,
    this.onSelected,
    this.icon,
    this.trailing,
  });

  /// The entry's text.
  final String label;

  /// Called when the entry is chosen. The entry is disabled when null.
  final VoidCallback? onSelected;

  /// An optional icon shown before [label].
  final PixelIconData? icon;

  /// Optional short text aligned to the right, such as a cost or shortcut.
  final String? trailing;
}

/// A command menu in a raised frame. The highlighted entry gets a blinking
/// triangle cursor; arrow keys move between entries.
class PixelMenu extends StatelessWidget {
  /// Creates a menu.
  const PixelMenu({
    super.key,
    required this.items,
    this.autofocus = false,
    this.minWidth,
  });

  /// The entries, top to bottom.
  final List<PixelMenuItem> items;

  /// Whether the first enabled entry takes focus when built.
  final bool autofocus;

  /// Optional minimum width.
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final int firstEnabled = items.indexWhere(
      (PixelMenuItem item) => item.onSelected != null,
    );
    return Semantics(
      role: SemanticsRole.menu,
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth ?? 0),
          child: PixelPanel(
            padding: EdgeInsets.symmetric(vertical: theme.px(2)),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < items.length; i++)
                    PixelMenuEntry(
                      item: items[i],
                      autofocus: autofocus && i == firstEnabled,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a [PixelMenu].
class PixelMenuEntry extends StatelessWidget {
  /// Creates a menu row for [item].
  const PixelMenuEntry({super.key, required this.item, this.autofocus = false});

  /// The entry to show.
  final PixelMenuItem item;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final bool enabled = item.onSelected != null;
    return Semantics(
      role: SemanticsRole.menuItem,
      label: item.label,
      enabled: enabled,
      onTap: item.onSelected,
      child: PixelTappable(
        excludeChildSemantics: true,
        onTap: item.onSelected,
        autofocus: autofocus,
        builder: (BuildContext context, PixelControlState state) {
          final bool active = state.hovered || state.focused;
          final Color content = !enabled
              ? theme.textMuted
              : active
              ? theme.primary
              : theme.text;
          return Container(
            color: active ? theme.surfaceSunken : null,
            padding: EdgeInsets.fromLTRB(
              theme.px(2),
              theme.px(1),
              theme.px(4),
              theme.px(1),
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: theme.px(7),
                  child: active
                      ? PixelBlink(
                          child: PixelIcon(PixelIcons.cursor, color: content),
                        )
                      : null,
                ),
                if (item.icon != null) ...<Widget>[
                  PixelIcon(item.icon!, color: content),
                  SizedBox(width: theme.px(2)),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    style: theme.labelStyle.copyWith(color: content),
                  ),
                ),
                if (item.trailing != null) ...<Widget>[
                  SizedBox(width: theme.px(6)),
                  Text(
                    item.trailing!,
                    style: theme.labelStyle.copyWith(color: theme.textMuted),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A button that opens a [PixelMenu] below itself.
///
/// The menu closes when an entry is chosen, on Escape, or on a tap outside.
class PixelMenuButton extends StatefulWidget {
  /// Creates a menu button.
  const PixelMenuButton({
    super.key,
    required this.label,
    required this.items,
    this.icon,
    this.variant = PixelButtonVariant.neutral,
  });

  /// The button's text.
  final String label;

  /// The menu's entries.
  final List<PixelMenuItem> items;

  /// An optional icon for the button.
  final PixelIconData? icon;

  /// The button's color role.
  final PixelButtonVariant variant;

  @override
  State<PixelMenuButton> createState() => _PixelMenuButtonState();
}

class _PixelMenuButtonState extends State<PixelMenuButton> {
  final MenuController _controller = MenuController();

  List<PixelMenuItem> get _closingItems => <PixelMenuItem>[
    for (final PixelMenuItem item in widget.items)
      PixelMenuItem(
        label: item.label,
        icon: item.icon,
        trailing: item.trailing,
        onSelected: item.onSelected == null
            ? null
            : () {
                _controller.close();
                item.onSelected!();
              },
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return CustomSingleChildLayout(
          delegate: _BelowAnchorLayout(
            anchor: info.anchorRect,
            gap: theme.px(1),
          ),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            child: PixelMenu(
              items: _closingItems,
              autofocus: true,
              minWidth: info.anchorRect.width,
            ),
          ),
        );
      },
      builder: (BuildContext context, MenuController controller, Widget? _) {
        return Semantics(
          expanded: controller.isOpen,
          child: PixelButton(
            label: widget.label,
            icon: widget.icon ?? PixelIcons.arrowDown,
            variant: widget.variant,
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        );
      },
    );
  }
}

class _BelowAnchorLayout extends SingleChildLayoutDelegate {
  const _BelowAnchorLayout({required this.anchor, required this.gap});

  final Rect anchor;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double x = anchor.left;
    double y = anchor.bottom + gap;
    if (y + childSize.height > size.height) {
      // Not enough room below: open upwards instead.
      y = math.max(0, anchor.top - gap - childSize.height);
    }
    x = x.clamp(0, math.max(0, size.width - childSize.width)).toDouble();
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_BelowAnchorLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.gap != gap;
}
