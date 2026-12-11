import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/clay_pressable.dart';
import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// Builds the widget that opens a [ClayMenuAnchor], usually a button that
/// calls [MenuController.open].
typedef ClayMenuAnchorBuilder = Widget Function(
  BuildContext context,
  MenuController controller,
);

/// Shows a puffy clay panel of [menuChildren] below whatever [builder]
/// returns.
///
/// Built on [RawMenuAnchor], so it gets tap-outside dismissal, Escape to
/// close and nested menu bookkeeping from the framework. Arrow keys move
/// between items, and the first item takes focus when the menu opens.
///
/// ```dart
/// ClayMenuAnchor(
///   builder: (context, controller) => ClayButton(
///     onPressed: () => controller.isOpen ? controller.close() : controller.open(),
///     child: const Text('Options'),
///   ),
///   menuChildren: <Widget>[
///     ClayMenuItem(onPressed: rename, child: const Text('Rename')),
///     ClayMenuItem(onPressed: delete, child: const Text('Delete')),
///   ],
/// )
/// ```
class ClayMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const ClayMenuAnchor({
    super.key,
    required this.builder,
    required this.menuChildren,
    this.controller,
    this.width = 220,
    this.onOpen,
    this.onClose,
  });

  /// Builds the anchor.
  final ClayMenuAnchorBuilder builder;

  /// The menu entries, typically [ClayMenuItem]s and [ClayDivider]s.
  final List<Widget> menuChildren;

  /// An optional controller. If null, the anchor creates its own.
  final MenuController? controller;

  /// Width of the menu panel.
  final double width;

  /// Called after the menu opens.
  final VoidCallback? onOpen;

  /// Called after the menu closes.
  final VoidCallback? onClose;

  @override
  State<ClayMenuAnchor> createState() => _ClayMenuAnchorState();
}

class _ClayMenuAnchorState extends State<ClayMenuAnchor> {
  MenuController? _own;
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'ClayMenu');

  MenuController get _controller =>
      widget.controller ?? (_own ??= MenuController());

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  void _handleOpen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.isOpen) {
        _scope
          ..requestFocus()
          ..nextFocus();
      }
    });
    widget.onOpen?.call();
  }

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      };

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      onOpen: _handleOpen,
      onClose: widget.onClose,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return CustomSingleChildLayout(
          delegate: _MenuLayout(info.anchorRect, Directionality.of(context)),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (PointerDownEvent event) => _controller.close(),
            child: Shortcuts(
              shortcuts: _shortcuts,
              child: Actions(
                actions: <Type, Action<Intent>>{
                  DismissIntent: DismissMenuAction(controller: _controller),
                },
                child: FocusScope(
                  node: _scope,
                  child: Semantics(
                    explicitChildNodes: true,
                    scopesRoute: true,
                    child: ClayTheme(
                      data: theme,
                      child: ClaySurface(
                        width: widget.width,
                        depth: 1.2,
                        borderRadius: BorderRadius.circular(theme.radiusMedium),
                        padding: const EdgeInsets.all(8),
                        child: DefaultTextStyle(
                          style: theme.bodyStyle,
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
      builder: (BuildContext context, MenuController controller, _) =>
          widget.builder(context, controller),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchor, this.textDirection);

  final Rect anchor;
  final TextDirection textDirection;
  static const double _gap = 10;
  static const double _margin = 12;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size child) {
    double x = textDirection == TextDirection.ltr
        ? anchor.left
        : anchor.right - child.width;
    double y = anchor.bottom + _gap;
    if (y + child.height > size.height - _margin) {
      final double above = anchor.top - _gap - child.height;
      y = above >= _margin ? above : size.height - _margin - child.height;
    }
    x = x.clamp(_margin, size.width - _margin - child.width);
    return Offset(x, y.clamp(_margin, size.height));
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor || old.textDirection != textDirection;
}

/// An entry in a [ClayMenuAnchor]. It lifts on hover, sinks when pressed,
/// and closes the menu after [onPressed] runs.
class ClayMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const ClayMenuItem({
    super.key,
    required this.onPressed,
    required this.child,
    this.leading,
    this.trailing,
    this.closeOnActivate = true,
  });

  /// Called when chosen. Null disables the item.
  final VoidCallback? onPressed;

  /// The label.
  final Widget child;

  /// An optional leading glyph.
  final Widget? leading;

  /// Optional trailing content, such as a shortcut hint.
  final Widget? trailing;

  /// Whether choosing the item closes the menu.
  final bool closeOnActivate;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return ClayPressable(
      onPressed: onPressed == null
          ? null
          : () {
              onPressed!();
              if (closeOnActivate) MenuController.maybeOf(context)?.close();
            },
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        final bool disabled = states.contains(WidgetState.disabled);
        final Color fg = disabled ? theme.onSurfaceMuted : theme.onSurface;
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.minTapTarget),
          child: ClaySurface(
            depth: states.contains(WidgetState.pressed)
                ? -0.6
                : active
                ? 0.55
                : 0,
            color: active
                ? Color.lerp(theme.surface, theme.secondary, 0.35)
                : null,
            gloss: false,
            borderRadius: BorderRadius.circular(theme.radiusSmall),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: IconTheme(
              data: IconThemeData(color: fg, size: 18),
              child: DefaultTextStyle.merge(
                style: theme.bodyStyle.copyWith(color: fg),
                child: Row(
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(width: 12),
                    ],
                    Expanded(child: child),
                    if (trailing != null)
                      DefaultTextStyle.merge(
                        style: theme.captionStyle,
                        child: trailing!,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
