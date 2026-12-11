import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glass_icon.dart';
import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A dropdown menu of [menuChildren] that floats on frosted glass below
/// whatever [builder] draws.
///
/// Built on the framework's [RawMenuAnchor], so it closes on outside taps
/// and Escape, and nests correctly with other menus. Use the
/// [MenuController] passed to [builder] to open and close it:
///
/// ```dart
/// GlassMenu(
///   menuChildren: <Widget>[
///     GlassMenuItem(onPressed: rename, child: const Text('Rename')),
///     const GlassMenuDivider(),
///     GlassMenuItem(onPressed: delete, destructive: true,
///         child: const Text('Delete')),
///   ],
///   builder: (context, controller, child) => GlassIconButton(
///     semanticLabel: 'More',
///     icon: const GlassIcon(GlassIcons.more),
///     onPressed: () =>
///         controller.isOpen ? controller.close() : controller.open(),
///   ),
/// )
/// ```
class GlassMenu extends StatefulWidget {
  /// Creates a glass dropdown menu.
  const GlassMenu({
    super.key,
    required this.menuChildren,
    required this.builder,
    this.controller,
    this.width = 220,
    this.onOpen,
    this.onClose,
  });

  /// The items in the menu, usually [GlassMenuItem]s and
  /// [GlassMenuDivider]s.
  final List<Widget> menuChildren;

  /// Builds the widget the menu is anchored to.
  final RawMenuAnchorChildBuilder builder;

  /// Controls the menu. One is created if null.
  final MenuController? controller;

  /// The width of the menu panel.
  final double width;

  /// Called when the menu opens.
  final VoidCallback? onOpen;

  /// Called when the menu closes.
  final VoidCallback? onClose;

  @override
  State<GlassMenu> createState() => _GlassMenuState();
}

class _GlassMenuState extends State<GlassMenu> {
  final MenuController _ownedController = MenuController();
  final FocusNode _anchorFocusNode = FocusNode(debugLabel: 'GlassMenu anchor');

  MenuController get _controller => widget.controller ?? _ownedController;

  @override
  void dispose() {
    _anchorFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = GlassTheme.motionOf(context);
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _anchorFocusNode,
      onOpen: widget.onOpen,
      onClose: widget.onClose,
      builder: widget.builder,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return CustomSingleChildLayout(
          delegate: _MenuLayout(
            anchor: info.anchorRect,
            textDirection: Directionality.of(context),
          ),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (_) => _controller.close(),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: motion,
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  Opacity(
                    opacity: t,
                    child: Transform.scale(
                      scale: 0.96 + 0.04 * t,
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
                  ),
              child: Semantics(
                role: SemanticsRole.menu,
                explicitChildNodes: true,
                container: true,
                child: SizedBox(
                  width: widget.width,
                  child: BackdropGroup(
                    child: GlassSurface(
                      elevation: GlassElevation.floating,
                      borderRadius: BorderRadius.circular(theme.radiusMedium),
                      padding: const EdgeInsets.all(6),
                      child: FocusScope(
                        autofocus: true,
                        child: Shortcuts(
                          shortcuts: const <ShortcutActivator, Intent>{
                            SingleActivator(LogicalKeyboardKey.arrowDown):
                                NextFocusIntent(),
                            SingleActivator(LogicalKeyboardKey.arrowUp):
                                PreviousFocusIntent(),
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: widget.menuChildren,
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
      },
    );
  }
}

/// Places the menu below its anchor, or above when there is not enough room
/// below, keeping it inside the screen.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({required this.anchor, required this.textDirection});

  final Rect anchor;
  final TextDirection textDirection;

  static const double _gap = 6;
  static const double _margin = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double x = textDirection == TextDirection.ltr
        ? anchor.left
        : anchor.right - childSize.width;
    x = x.clamp(_margin, size.width - childSize.width - _margin);
    double y = anchor.bottom + _gap;
    if (y + childSize.height > size.height - _margin &&
        anchor.top - _gap - childSize.height >= _margin) {
      y = anchor.top - _gap - childSize.height;
    }
    return Offset(x, y.clamp(_margin, size.height - childSize.height));
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.textDirection != textDirection;
}

/// An entry in a [GlassMenu].
class GlassMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const GlassMenuItem({
    super.key,
    required this.onPressed,
    required this.child,
    this.leading,
    this.trailing,
    this.destructive = false,
    this.closeOnActivate = true,
  });

  /// Called when the item is chosen. The item is disabled when null.
  final VoidCallback? onPressed;

  /// The item's label, usually a [Text].
  final Widget child;

  /// An optional widget before the label, usually a [GlassIcon].
  final Widget? leading;

  /// An optional widget after the label, such as a shortcut hint.
  final Widget? trailing;

  /// Whether the item performs a destructive action.
  final bool destructive;

  /// Whether choosing the item closes the menu.
  final bool closeOnActivate;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(theme.radiusSmall);
    final Color color = destructive ? theme.dangerColor : theme.foregroundColor;
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.menuItem,
        button: true,
        enabled: onPressed != null,
        child: GlassInteractionBuilder(
          onTap: onPressed == null
              ? null
              : () {
                  if (closeOnActivate) {
                    MenuController.maybeOf(context)?.close();
                  }
                  onPressed!();
                },
          builder: (BuildContext context, Set<WidgetState> states) {
            final bool active =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed);
            return AnimatedOpacity(
              opacity: glassOpacityFor(states),
              duration: GlassTheme.motionOf(context),
              child: AnimatedContainer(
                duration: GlassTheme.motionOf(context),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: active
                      ? (destructive ? theme.dangerColor : theme.accentColor)
                            .withValues(alpha: 0.16)
                      : const Color(0x00000000),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: color, size: 18),
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.body.copyWith(color: color),
                    child: Row(
                      children: <Widget>[
                        if (leading != null) ...<Widget>[
                          leading!,
                          const SizedBox(width: 10),
                        ],
                        Expanded(child: child),
                        if (trailing != null)
                          DefaultTextStyle.merge(
                            style: theme.textTheme.caption.copyWith(
                              color: theme.secondaryForegroundColor,
                            ),
                            child: trailing!,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A thin separator between groups of items in a [GlassMenu] or list.
class GlassMenuDivider extends StatelessWidget {
  /// Creates a divider.
  const GlassMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: GlassDivider(),
    );
  }
}

/// A hairline divider in the theme's border color.
class GlassDivider extends StatelessWidget {
  /// Creates a divider.
  const GlassDivider({super.key, this.vertical = false});

  /// Whether the divider runs vertically.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return SizedBox(
      width: vertical ? theme.borderWidth : null,
      height: vertical ? null : theme.borderWidth,
      child: ColoredBox(color: theme.borderColor),
    );
  }
}

/// One option in a [GlassSelect].
@immutable
class GlassSelectOption<T> {
  /// Creates a select option.
  const GlassSelectOption({required this.value, required this.label});

  /// The value reported when this option is chosen.
  final T value;

  /// The text shown for this option.
  final String label;
}

/// A dropdown field for picking one of several [options], drawn as a glass
/// field that opens a [GlassMenu].
class GlassSelect<T> extends StatelessWidget {
  /// Creates a glass select.
  const GlassSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select',
    this.semanticLabel,
    this.width = 220,
  });

  /// The choices.
  final List<GlassSelectOption<T>> options;

  /// The currently chosen value, or null for none.
  final T? value;

  /// Called with the chosen value. Disabled when null.
  final ValueChanged<T>? onChanged;

  /// Text shown when [value] is null.
  final String placeholder;

  /// What is being chosen, for assistive technology.
  final String? semanticLabel;

  /// The width of the field and its menu.
  final double width;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    String? current;
    for (final GlassSelectOption<T> option in options) {
      if (option.value == value) {
        current = option.label;
      }
    }
    final BorderRadius radius = BorderRadius.circular(theme.radiusMedium);
    return GlassMenu(
      width: width,
      menuChildren: <Widget>[
        for (final GlassSelectOption<T> option in options)
          GlassMenuItem(
            onPressed: () => onChanged?.call(option.value),
            trailing: option.value == value
                ? GlassIcon(GlassIcons.check, color: theme.accentColor)
                : null,
            child: Text(option.label),
          ),
      ],
      builder: (BuildContext context, MenuController controller, _) {
        return Semantics(
          label: semanticLabel,
          value: current,
          expanded: controller.isOpen,
          button: true,
          enabled: onChanged != null,
          excludeSemantics: true,
          onTap: onChanged == null
              ? null
              : () =>
                    controller.isOpen ? controller.close() : controller.open(),
          child: GlassInteractionBuilder(
            onTap: onChanged == null
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
            builder: (BuildContext context, Set<WidgetState> states) {
              return GlassFocusRing(
                visible: states.contains(WidgetState.focused),
                borderRadius: radius,
                child: AnimatedOpacity(
                  opacity: glassOpacityFor(states),
                  duration: GlassTheme.motionOf(context),
                  child: SizedBox(
                    width: width,
                    child: GlassSurface(
                      borderRadius: radius,
                      tint: glassStateTint(theme, theme.surfaceColor, states),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              current ?? placeholder,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.body.copyWith(
                                color: current == null
                                    ? theme.secondaryForegroundColor
                                    : theme.foregroundColor,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: controller.isOpen ? 0.5 : 0,
                            duration: GlassTheme.motionOf(context),
                            child: GlassIcon(
                              GlassIcons.chevronDown,
                              size: 18,
                              color: theme.secondaryForegroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
