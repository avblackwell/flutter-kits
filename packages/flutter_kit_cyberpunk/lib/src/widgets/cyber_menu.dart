import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_interactive.dart';
import '../painting/chamfer_border.dart';
import '../painting/cyber_glyph.dart';
import '../theme/cyber_theme.dart';

/// One entry in a [CyberMenu].
@immutable
class CyberMenuItem {
  /// Creates a menu entry. Disabled when [onSelected] is null.
  const CyberMenuItem({
    required this.label,
    this.onSelected,
    this.glyph,
    this.shortcutLabel,
    this.tone,
  });

  /// Item text.
  final String label;

  /// Called after the menu closes. Null disables the item.
  final VoidCallback? onSelected;

  /// Optional leading glyph.
  final CyberGlyphKind? glyph;

  /// Optional hint shown at the end, such as "CTRL+S". Display only; bind
  /// real shortcuts with [Shortcuts].
  final String? shortcutLabel;

  /// Overrides the hover color role, for example [CyberTone.danger].
  final CyberTone? tone;
}

/// A dropdown menu anchored to the widget built by [builder].
///
/// Built on [RawMenuAnchor], so it closes on outside taps and Escape. The
/// first enabled item receives focus when opened; arrow keys move through the
/// items.
///
/// ```dart
/// CyberMenu(
///   items: [CyberMenuItem(label: 'Jack in', onSelected: connect)],
///   builder: (context, controller) => CyberButton(
///     label: 'Options',
///     onPressed: controller.isOpen ? controller.close : controller.open,
///   ),
/// )
/// ```
class CyberMenu extends StatefulWidget {
  /// Creates a menu.
  const CyberMenu({
    super.key,
    required this.items,
    required this.builder,
    this.width = 220,
  });

  /// Menu entries.
  final List<CyberMenuItem> items;

  /// Builds the anchor, usually a button that toggles the menu.
  final Widget Function(BuildContext context, MenuController controller)
  builder;

  /// Width of the menu panel.
  final double width;

  @override
  State<CyberMenu> createState() => _CyberMenuState();
}

class _CyberMenuState extends State<CyberMenu> {
  final MenuController _controller = MenuController();
  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'CyberMenu');

  @override
  void dispose() {
    _menuScope.dispose();
    super.dispose();
  }

  void _select(CyberMenuItem item) {
    _controller.close();
    item.onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      onOpen: () => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _menuScope.nextFocus();
        }
      }),
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        final CyberThemeData theme = CyberTheme.of(context);
        final double left = info.anchorRect.left
            .clamp(
              8,
              (info.overlaySize.width - widget.width - 8).clamp(
                8,
                double.infinity,
              ),
            )
            .toDouble();
        return Stack(
          children: <Widget>[
            Positioned(
              left: left,
              top: info.anchorRect.bottom + 6,
              width: widget.width,
              child: TapRegion(
                groupId: info.tapRegionGroupId,
                onTapOutside: (_) => _controller.close(),
                child: FocusScope(
                  node: _menuScope,
                  child: Shortcuts(
                    shortcuts: const <ShortcutActivator, Intent>{
                      SingleActivator(LogicalKeyboardKey.arrowDown):
                          NextFocusIntent(),
                      SingleActivator(LogicalKeyboardKey.arrowUp):
                          PreviousFocusIntent(),
                    },
                    child: Semantics(
                      role: SemanticsRole.menu,
                      explicitChildNodes: true,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: theme.surfaceRaised,
                          shape: ChamferBorder(
                            side: BorderSide(
                              color: theme.primary,
                              width: theme.borderWidth,
                            ),
                            cut: theme.cutSize * 0.75,
                          ),
                          shadows: <BoxShadow>[
                            ...theme.glow(theme.primary, strength: 0.6),
                            const BoxShadow(
                              color: Color(0xAA000000),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (final CyberMenuItem item in widget.items)
                                _MenuRow(
                                  item: item,
                                  onTap: item.onSelected == null
                                      ? null
                                      : () => _select(item),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      builder: (BuildContext context, MenuController controller, Widget? _) =>
          widget.builder(context, controller),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item, required this.onTap});

  final CyberMenuItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color tone = (item.tone ?? CyberTone.primary).resolve(theme);
    return CyberInteractive(
      semantics: SemanticsProperties(
        role: SemanticsRole.menuItem,
        button: true,
        enabled: onTap != null,
        label: item.label,
        onTap: onTap,
      ),
      onTap: onTap,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool disabled = states.contains(WidgetState.disabled);
        final bool hot =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        final Color fg = disabled
            ? theme.onSurfaceMuted.withValues(alpha: 0.6)
            : (hot ? theme.onPrimary : theme.onSurface);
        return Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          color: hot ? tone : null,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 22,
                child: item.glyph == null
                    ? null
                    : CyberGlyph(item.glyph!, size: 14, color: fg),
              ),
              Expanded(
                child: Text(
                  item.label.toUpperCase(),
                  style: theme.labelStyle(size: 12, color: fg),
                ),
              ),
              if (item.shortcutLabel != null)
                Text(
                  item.shortcutLabel!,
                  style: theme.labelStyle(
                    size: 10,
                    weight: FontWeight.w400,
                    color: hot ? fg : theme.onSurfaceMuted,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
