import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../painting/glyphs.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';

/// Signature for building the widget a menu is anchored to. Call [toggle] to
/// open or close the menu.
typedef GlossyMenuAnchorBuilder =
    Widget Function(BuildContext context, bool isOpen, VoidCallback toggle);

/// Shows a translucent glossy menu panel below the widget built by
/// [builder].
///
/// The panel lives in the nearest [Overlay] through an [OverlayPortal], is
/// dismissed by Escape or a tap outside, and supports arrow-key navigation.
class GlossyMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const GlossyMenuAnchor({
    super.key,
    required this.builder,
    required this.menuChildren,
    this.minWidth = 180,
  });

  /// Builds the anchor, usually a button.
  final GlossyMenuAnchorBuilder builder;

  /// Entries of the menu, usually [GlossyMenuItem]s and [GlossyMenuDivider]s.
  final List<Widget> menuChildren;

  /// Minimum width of the panel.
  final double minWidth;

  @override
  State<GlossyMenuAnchor> createState() => _GlossyMenuAnchorState();
}

class _GlossyMenuAnchorState extends State<GlossyMenuAnchor> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'GlossyMenu');
  final Object _tapGroup = Object();

  void _toggle() => _portal.isShowing ? _close() : _open();

  void _open() {
    setState(_portal.show);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _portal.isShowing) _menuScope.nextFocus();
    });
  }

  void _close() {
    if (!_portal.isShowing) return;
    setState(_portal.hide);
  }

  @override
  void dispose() {
    _menuScope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MenuScope(
      close: _close,
      child: TapRegion(
        groupId: _tapGroup,
        child: CompositedTransformTarget(
          link: _link,
          child: OverlayPortal(
            controller: _portal,
            overlayChildBuilder: (context) => _buildPanel(context),
            child: widget.builder(context, _portal.isShowing, _toggle),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = BorderRadius.circular(theme.radius * 0.8);
    return CompositedTransformFollower(
      link: _link,
      targetAnchor: Alignment.bottomLeft,
      offset: const Offset(0, 4),
      child: Align(
        alignment: Alignment.topLeft,
        child: TapRegion(
          groupId: _tapGroup,
          onTapOutside: (_) => _close(),
          child: _MenuScope(
            close: _close,
            child: Shortcuts(
              shortcuts: const <ShortcutActivator, Intent>{
                SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
                SingleActivator(LogicalKeyboardKey.arrowDown):
                    NextFocusIntent(),
                SingleActivator(LogicalKeyboardKey.arrowUp):
                    PreviousFocusIntent(),
              },
              child: Actions(
                actions: <Type, Action<Intent>>{
                  DismissIntent: CallbackAction<DismissIntent>(
                    onInvoke: (_) => _close(),
                  ),
                },
                child: FocusScope(
                  node: _menuScope,
                  child: Semantics(
                    explicitChildNodes: true,
                    scopesRoute: true,
                    namesRoute: true,
                    label: 'Menu',
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: widget.minWidth),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          color: theme.surface.withValues(alpha: 0.96),
                          border: Border.all(
                            color: theme.border.withValues(alpha: 0.7),
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: theme.shadow,
                              blurRadius: theme.shadowBlur * 2,
                              offset: Offset(0, theme.shadowBlur / 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: IntrinsicWidth(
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
          ),
        ),
      ),
    );
  }
}

class _MenuScope extends InheritedWidget {
  const _MenuScope({required this.close, required super.child});

  final VoidCallback close;

  static VoidCallback? maybeCloseOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MenuScope>()?.close;

  @override
  bool updateShouldNotify(_MenuScope oldWidget) => false;
}

/// One entry in a glossy menu. Hovered or focused entries light up as a gel
/// bar; choosing one closes the menu.
class GlossyMenuItem extends StatelessWidget {
  /// Creates a menu entry.
  const GlossyMenuItem({
    super.key,
    required this.label,
    required this.onSelected,
    this.glyph,
    this.shortcutLabel,
    this.checked = false,
  });

  /// The entry text.
  final String label;

  /// Called when chosen; null disables the entry.
  final VoidCallback? onSelected;

  /// Optional leading glyph.
  final GlossyGlyphs? glyph;

  /// Optional hint of a keyboard shortcut, such as "Ctrl+S".
  final String? shortcutLabel;

  /// Shows a check mark, for toggle entries.
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return Semantics(
      button: true,
      enabled: onSelected != null,
      checked: checked ? true : null,
      label: label,
      container: true,
      child: GlossyPressable(
        onPressed: onSelected == null
            ? null
            : () {
                _MenuScope.maybeCloseOf(context)?.call();
                onSelected!();
              },
        builder: (context, states) {
          final lit =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          final fg = lit ? theme.onAccent : theme.text;
          final row = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 18,
                  child: checked
                      ? GlossyGlyph(GlossyGlyphs.check, size: 14, color: fg)
                      : glyph != null
                      ? GlossyGlyph(glyph!, size: 14, color: fg)
                      : null,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.labelStyle.copyWith(color: fg),
                  ),
                ),
                if (shortcutLabel != null) ...<Widget>[
                  const SizedBox(width: 24),
                  Text(
                    shortcutLabel!,
                    style: theme.labelStyle.copyWith(
                      color: lit ? fg : theme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Opacity(
              opacity: states.contains(WidgetState.disabled)
                  ? theme.disabledOpacity
                  : 1,
              child: lit
                  ? GelSurface(
                      color: theme.accent,
                      borderRadius: BorderRadius.circular(theme.radius * 0.5),
                      glossStrength: theme.glossStrength * 0.8,
                      child: row,
                    )
                  : row,
            ),
          );
        },
      ),
    );
  }
}

/// A hairline separator between groups of menu entries.
class GlossyMenuDivider extends StatelessWidget {
  /// Creates a menu divider.
  const GlossyMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Container(height: 1, color: theme.border.withValues(alpha: 0.35)),
    );
  }
}

/// An entry of a [GlossyDropdown].
@immutable
class GlossyDropdownItem<T> {
  /// Creates a dropdown entry.
  const GlossyDropdownItem({required this.value, required this.label});

  /// The value chosen by this entry.
  final T value;

  /// The entry text.
  final String label;
}

/// A pop-up button showing the current choice, with a gel chevron cap,
/// that opens a glossy menu of [items].
class GlossyDropdown<T> extends StatelessWidget {
  /// Creates a dropdown.
  const GlossyDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.placeholder = 'Choose…',
    this.semanticLabel,
  });

  /// The selected value, or null for none.
  final T? value;

  /// The choices.
  final List<GlossyDropdownItem<T>> items;

  /// Called with the chosen value; null disables the dropdown.
  final ValueChanged<T>? onChanged;

  /// Text shown when [value] is null.
  final String placeholder;

  /// Accessible name of the dropdown.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    String? current;
    for (final item in items) {
      if (item.value == value) current = item.label;
    }
    final radius = BorderRadius.circular(theme.radius * 0.6);
    return GlossyMenuAnchor(
      menuChildren: <Widget>[
        for (final item in items)
          GlossyMenuItem(
            label: item.label,
            checked: item.value == value,
            onSelected: onChanged == null ? null : () => onChanged!(item.value),
          ),
      ],
      builder: (context, isOpen, toggle) => Semantics(
        button: true,
        expanded: isOpen,
        enabled: onChanged != null,
        label: semanticLabel,
        value: current ?? placeholder,
        container: true,
        child: GlossyPressable(
          onPressed: onChanged == null ? null : toggle,
          builder: (context, states) => Opacity(
            opacity: states.contains(WidgetState.disabled)
                ? theme.disabledOpacity
                : 1,
            child: GlossyFocusGlow(
              visible: states.contains(WidgetState.focused),
              color: theme.focusRing,
              borderRadius: radius,
              child: GelSurface(
                color: theme.surface,
                borderRadius: radius,
                glossStrength: theme.glossStrength,
                pressed: states.contains(WidgetState.pressed),
                shadowColor: theme.shadow,
                shadowBlur: theme.shadowBlur / 2,
                outlineColor: theme.border,
                child: SizedBox(
                  height: theme.controlHeight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          current ?? placeholder,
                          style: theme.labelStyle.copyWith(
                            color: current == null
                                ? theme.textMuted
                                : theme.text,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: theme.controlHeight,
                        height: theme.controlHeight,
                        child: GelSurface(
                          color: theme.accent,
                          glossStrength: theme.glossStrength,
                          borderRadius: BorderRadius.only(
                            topRight: radius.topRight,
                            bottomRight: radius.bottomRight,
                          ),
                          child: Center(
                            child: GlossyGlyph(
                              GlossyGlyphs.chevronDown,
                              size: 14,
                              color: theme.onAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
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
