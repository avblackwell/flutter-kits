import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_glyph.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// Builds the widget that opens a menu, given its [MenuController].
typedef EinkMenuAnchorBuilder = Widget Function(
  BuildContext context,
  MenuController controller,
);

/// Anchors a drop-down menu panel to a widget.
///
/// The panel is a paper card with a hairline border and a hard, unblurred
/// offset shadow, like a slip of paper laid on the page. It opens and closes
/// instantly. Escape or a tap outside closes it; Up and Down move between
/// items.
///
/// Built on [RawMenuAnchor].
class EinkMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const EinkMenuAnchor({
    super.key,
    required this.builder,
    required this.menuChildren,
    this.controller,
    this.minWidth = 200,
  });

  /// Builds the anchor, usually a button that calls `controller.open()`.
  final EinkMenuAnchorBuilder builder;

  /// Items in the panel, typically [EinkMenuItem] and [EinkMenuDivider].
  final List<Widget> menuChildren;

  /// Optional external controller.
  final MenuController? controller;

  /// Minimum panel width. The panel is never narrower than the anchor.
  final double minWidth;

  @override
  State<EinkMenuAnchor> createState() => _EinkMenuAnchorState();
}

class _EinkMenuAnchorState extends State<EinkMenuAnchor> {
  MenuController? _ownController;
  MenuController get _controller =>
      widget.controller ?? (_ownController ??= MenuController());
  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'EinkMenu');

  @override
  void dispose() {
    _menuScope.dispose();
    super.dispose();
  }

  // Moves keyboard focus into the panel once it is laid out, so Up and Down
  // start moving between items straight away.
  void _focusPanel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.isOpen) {
        _menuScope.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      consumeOutsideTaps: true,
      onOpen: _focusPanel,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _MenuLayout(
              anchor: info.anchorRect,
              textDirection: Directionality.of(context),
              minWidth: math.max(widget.minWidth, info.anchorRect.width),
            ),
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: EinkTheme(
                data: theme,
                child: _EinkMenuPanel(
                  scope: _menuScope,
                  children: widget.menuChildren,
                ),
              ),
            ),
          ),
        );
      },
      builder: (
        BuildContext context,
        MenuController controller,
        Widget? child,
      ) => widget.builder(context, controller),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({
    required this.anchor,
    required this.textDirection,
    required this.minWidth,
  });

  final Rect anchor;
  final TextDirection textDirection;
  final double minWidth;

  static const double _margin = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double maxW = constraints.maxWidth - _margin * 2;
    return BoxConstraints(
      minWidth: math.min(minWidth, maxW),
      maxWidth: maxW,
      maxHeight: constraints.maxHeight - _margin * 2,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double x = textDirection == TextDirection.ltr
        ? anchor.left
        : anchor.right - childSize.width;
    x = x.clamp(
      _margin,
      math.max(_margin, size.width - childSize.width - _margin),
    );
    double y = anchor.bottom + 4;
    if (y + childSize.height > size.height - _margin &&
        anchor.top - childSize.height - 4 >= _margin) {
      y = anchor.top - childSize.height - 4;
    }
    y = y.clamp(
      _margin,
      math.max(_margin, size.height - childSize.height - _margin),
    );
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor ||
      old.textDirection != textDirection ||
      old.minWidth != minWidth;
}

class _EinkMenuPanel extends StatelessWidget {
  const _EinkMenuPanel({required this.scope, required this.children});

  final FocusScopeNode scope;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      role: SemanticsRole.menu,
      explicitChildNodes: true,
      child: FocusScope(
        node: scope,
        child: Shortcuts(
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
            SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
          },
          child: Container(
            decoration: BoxDecoration(
              color: theme.paper,
              border: Border.all(color: theme.ink, width: theme.hairlineWidth),
              boxShadow: <BoxShadow>[
                BoxShadow(color: theme.ink, offset: const Offset(3, 3)),
              ],
            ),
            padding: EdgeInsets.symmetric(vertical: theme.unit / 2),
            child: SingleChildScrollView(
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One entry in an [EinkMenuAnchor] panel. Activating it closes the menu.
class EinkMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const EinkMenuItem({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
    this.shortcutText,
    this.checked,
    this.closeOnActivate = true,
  });

  /// Item text.
  final String label;

  /// Called when chosen. Null disables the item.
  final VoidCallback? onPressed;

  /// Optional leading glyph.
  final EinkGlyphs? glyph;

  /// Optional trailing hint such as "Ctrl+F".
  final String? shortcutText;

  /// When non-null, the item is a checkable item and shows a tick when true.
  final bool? checked;

  /// Whether choosing the item closes its menu.
  final bool closeOnActivate;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    void activate() {
      onPressed?.call();
      if (closeOnActivate) {
        MenuController.maybeOf(context)?.close();
      }
    }

    final VoidCallback? handler = onPressed == null ? null : activate;
    return Semantics(
      role: SemanticsRole.menuItem,
      button: true,
      enabled: onPressed != null,
      checked: checked,
      label: label,
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: handler,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool lit =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered);
          final Color fg = disabled
              ? theme.faintInk
              : lit
              ? theme.paper
              : theme.ink;
          return Container(
            constraints: BoxConstraints(minHeight: theme.minTapTarget - 4),
            color: lit && !disabled ? theme.ink : null,
            padding: EdgeInsets.symmetric(horizontal: theme.unit * 1.5),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 24,
                  child: checked == true
                      ? EinkGlyph(EinkGlyphs.check, size: 16, color: fg)
                      : glyph != null
                      ? EinkGlyph(glyph!, size: 16, color: fg)
                      : null,
                ),
                SizedBox(width: theme.unit / 2),
                Expanded(
                  child: Text(
                    label,
                    style: theme.typography.body.copyWith(color: fg),
                  ),
                ),
                if (shortcutText != null) ...<Widget>[
                  SizedBox(width: theme.unit * 3),
                  Text(
                    shortcutText!,
                    style: theme.typography.caption.copyWith(
                      color: lit && !disabled ? theme.paper : theme.faintInk,
                      fontStyle: FontStyle.italic,
                    ),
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

/// A hairline between groups of menu items.
class EinkMenuDivider extends StatelessWidget {
  /// Creates a menu divider.
  const EinkMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: theme.unit / 2,
        horizontal: theme.unit,
      ),
      child: Container(height: theme.hairlineWidth, color: theme.ink),
    );
  }
}

/// An option in an [EinkSelect].
@immutable
class EinkSelectOption<T> {
  /// Creates an option.
  const EinkSelectOption({required this.value, required this.label});

  /// The value chosen.
  final T value;

  /// The text shown.
  final String label;
}

/// A drop-down picker: a field-like button that opens a menu of options.
class EinkSelect<T> extends StatelessWidget {
  /// Creates a select.
  const EinkSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder = 'Choose…',
  });

  /// The options.
  final List<EinkSelectOption<T>> options;

  /// The selected value, or null.
  final T? value;

  /// Called with the chosen value. Null disables the select.
  final ValueChanged<T>? onChanged;

  /// Accessible name and caption above.
  final String? label;

  /// Shown when nothing is selected.
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    String? current;
    for (final o in options) {
      if (o.value == value) {
        current = o.label;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(bottom: theme.unit / 2),
              child: Text(
                label!.toUpperCase(),
                style: theme.typography.caption.copyWith(
                  color: onChanged == null ? theme.faintInk : theme.ink,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        EinkMenuAnchor(
          menuChildren: <Widget>[
            for (final o in options)
              EinkMenuItem(
                label: o.label,
                checked: o.value == value,
                onPressed: () => onChanged?.call(o.value),
              ),
          ],
          builder: (BuildContext context, MenuController controller) {
            final VoidCallback? toggle = onChanged == null
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open();
            return Semantics(
              container: true,
              button: true,
              expanded: controller.isOpen,
              enabled: onChanged != null,
              label: label,
              value: current ?? placeholder,
              child: EinkPressable(
                excludeChildSemantics: true,
                onPressed: toggle,
                builder: (BuildContext context, Set<WidgetState> states) {
                  final bool disabled = states.contains(WidgetState.disabled);
                  final Color fg = disabled ? theme.faintInk : theme.ink;
                  return EinkFocusFrame(
                    focused: states.contains(WidgetState.focused),
                    child: Container(
                      height: theme.controlHeight,
                      padding: EdgeInsets.symmetric(
                        horizontal: theme.unit * 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: states.contains(WidgetState.hovered)
                            ? theme.wash
                            : theme.paper,
                        border: Border.all(
                          color: fg,
                          width: theme.hairlineWidth,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              current ?? placeholder,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.copyWith(
                                color: current == null ? theme.faintInk : fg,
                                fontStyle: current == null
                                    ? FontStyle.italic
                                    : null,
                              ),
                            ),
                          ),
                          EinkGlyph(
                            EinkGlyphs.chevronDown,
                            size: 16,
                            color: fg,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
