import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// An entry in an [IndustrialMenuButton].
@immutable
class IndustrialMenuItem {
  /// Creates a menu item.
  const IndustrialMenuItem({
    required this.label,
    this.onSelected,
    this.indicatorColor,
    this.trailingText,
  });

  /// Item text and accessible label.
  final String label;

  /// Called when chosen. Null disables the item.
  final VoidCallback? onSelected;

  /// Optional small lamp shown before the label, for example to show a
  /// mode's status.
  final Color? indicatorColor;

  /// Optional right-aligned text, for example a keyboard shortcut.
  final String? trailingText;
}

/// A push button that opens a drop-down menu panel.
///
/// Built on [RawMenuAnchor], so it gets outside-tap dismissal, Escape to
/// close and arrow-key traversal from the framework.
class IndustrialMenuButton extends StatefulWidget {
  /// Creates a menu button.
  const IndustrialMenuButton({
    super.key,
    required this.label,
    required this.items,
    this.menuWidth = 220,
  });

  /// Button legend and accessible label.
  final String label;

  /// Menu entries.
  final List<IndustrialMenuItem> items;

  /// Width of the drop-down panel.
  final double menuWidth;

  @override
  State<IndustrialMenuButton> createState() => _IndustrialMenuButtonState();
}

class _IndustrialMenuButtonState extends State<IndustrialMenuButton> {
  final MenuController _controller = MenuController();
  final FocusNode _buttonFocus = FocusNode(debugLabel: 'IndustrialMenuButton');
  final List<FocusNode> _itemFocus = <FocusNode>[];

  @override
  void dispose() {
    _buttonFocus.dispose();
    for (final FocusNode f in _itemFocus) {
      f.dispose();
    }
    super.dispose();
  }

  void _ensureFocusNodes() {
    while (_itemFocus.length < widget.items.length) {
      _itemFocus.add(FocusNode(debugLabel: 'menu item ${_itemFocus.length}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    _ensureFocusNodes();
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _buttonFocus,
      onOpen: () {
        final int first = widget.items.indexWhere(
          (IndustrialMenuItem i) => i.onSelected != null,
        );
        if (first >= 0) _itemFocus[first].requestFocus();
      },
      onClose: () {
        if (_itemFocus.any((FocusNode f) => f.hasFocus)) {
          _buttonFocus.requestFocus();
        }
      },
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        final Offset at = info.anchorRect.bottomLeft + const Offset(0, 4);
        final double left = at.dx.clamp(
          0,
          (info.overlaySize.width - widget.menuWidth).clamp(0, double.infinity),
        );
        return Positioned(
          left: left,
          top: at.dy,
          width: widget.menuWidth,
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              scopesRoute: true,
              namesRoute: true,
              label: widget.label,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: bevelDecoration(
                  t,
                  raised: true,
                  color: t.panel,
                  shadows: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: FocusTraversalGroup(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final (int i, IndustrialMenuItem item)
                          in widget.items.indexed)
                        _MenuEntry(
                          item: item,
                          focusNode: _itemFocus[i],
                          theme: t,
                          onChosen: item.onSelected == null
                              ? null
                              : () {
                                  _controller.close();
                                  item.onSelected!();
                                },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      builder:
          (BuildContext context, MenuController controller, Widget? child) =>
              Semantics(
                container: true,
                button: true,
                expanded: controller.isOpen,
                label: widget.label,
                child: Pressable(
                  focusNode: _buttonFocus,
                  onActivate: widget.items.isEmpty
                      ? null
                      : () => controller.isOpen
                            ? controller.close()
                            : controller.open(),
                  builder: (BuildContext context, Set<WidgetState> states) {
                    final bool down =
                        controller.isOpen ||
                        states.contains(WidgetState.pressed);
                    return FocusRing(
                      focused: states.contains(WidgetState.focused),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: bevelDecoration(t, raised: !down),
                        child: ExcludeSemantics(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                widget.label.toUpperCase(),
                                style: t.labelStyle.copyWith(
                                  color: t.ink,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 10),
                              CustomPaint(
                                size: const Size(10, 6),
                                painter: _Chevron(t.ink),
                              ),
                            ],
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

class _MenuEntry extends StatelessWidget {
  const _MenuEntry({
    required this.item,
    required this.focusNode,
    required this.theme,
    required this.onChosen,
  });

  final IndustrialMenuItem item;
  final FocusNode focusNode;
  final IndustrialThemeData theme;
  final VoidCallback? onChosen;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = theme;
    return Semantics(
      container: true,
      button: true,
      label: item.label,
      enabled: onChosen != null,
      child: Pressable(
        focusNode: focusNode,
        onActivate: onChosen,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool hot =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          return Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            color: hot ? t.accent : null,
            child: ExcludeSemantics(
              child: Opacity(
                opacity: onChosen == null ? 0.45 : 1,
                child: Row(
                  children: <Widget>[
                    if (item.indicatorColor != null) ...<Widget>[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: item.indicatorColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.edgeDark),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        item.label,
                        style: t.bodyStyle.copyWith(
                          color: hot ? t.onColor(t.accent) : t.ink,
                        ),
                      ),
                    ),
                    if (item.trailingText != null)
                      Text(
                        item.trailingText!,
                        style: t.labelStyle.copyWith(
                          color: hot ? t.onColor(t.accent) : t.inkMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Chevron extends CustomPainter {
  _Chevron(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Chevron old) => old.color != color;
}
