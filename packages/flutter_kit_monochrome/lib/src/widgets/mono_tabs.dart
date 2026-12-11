import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A row of folder-style tabs. The selected tab joins the panel below it.
///
/// The bar is a single focus stop: Left / Right arrows move the selection.
/// Pair it with your own content, or use [MonoTabView] for both together.
class MonoTabBar extends StatefulWidget {
  /// Creates a tab bar.
  const MonoTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.focusNode,
  });

  /// Tab labels.
  final List<String> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the index the user picked. Null disables the bar.
  final ValueChanged<int>? onChanged;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  State<MonoTabBar> createState() => _MonoTabBarState();
}

class _MoveTabIntent extends Intent {
  const _MoveTabIntent(this.delta);
  final int delta;
}

class _MonoTabBarState extends State<MonoTabBar> {
  bool _focused = false;

  void _move(int delta) {
    final int n = widget.tabs.length;
    widget.onChanged?.call((widget.selectedIndex + delta + n) % n);
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.tabs.isNotEmpty, 'MonoTabBar needs at least one tab.');
    final MonoThemeData theme = MonoTheme.of(context);
    final bool enabled = widget.onChanged != null;
    return FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveTabIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowRight): _MoveTabIntent(1),
      },
      actions: <Type, Action<Intent>>{
        _MoveTabIntent: CallbackAction<_MoveTabIntent>(
          onInvoke: (_MoveTabIntent i) => _move(i.delta),
        ),
      },
      // The baseline runs the full width; tabs sit on top of it and scroll
      // sideways when they do not fit. The selected tab paints over the
      // baseline so it joins the panel below.
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: _BaselinePainter(theme),
              child: SizedBox(height: theme.stroke),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Semantics(
              role: SemanticsRole.tabBar,
              container: true,
              explicitChildNodes: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < widget.tabs.length; i++)
                    _Tab(
                      label: widget.tabs[i],
                      selected: i == widget.selectedIndex,
                      focused: _focused && i == widget.selectedIndex,
                      enabled: enabled,
                      theme: theme,
                      onTap: () => widget.onChanged?.call(i),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.focused,
    required this.enabled,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool focused;
  final bool enabled;
  final MonoThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.tab,
      container: true,
      selected: selected,
      button: true,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          excludeFromSemantics: true,
          child: CustomPaint(
            painter: _TabPainter(theme, selected),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                selected ? 4 : 3,
                12,
                selected ? 4 : 3,
              ),
              child: MonoDisabledMask(
                enabled: enabled,
                child: MonoFocusRing(
                  focused: focused,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    label,
                    style: selected ? theme.titleStyle : theme.bodyStyle,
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

class _TabPainter extends CustomPainter {
  const _TabPainter(this.theme, this.selected);

  final MonoThemeData theme;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = theme.stroke;
    final double r = 5 * theme.pixel;
    final Rect rect = Offset.zero & size;
    final RRect shape = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(r),
      topRight: Radius.circular(r),
    );
    MonoPainting.fillRRect(canvas, shape, theme.ink);
    final RRect inner = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        rect.left + s,
        rect.top + s,
        rect.right - s,
        rect.bottom - (selected ? 0 : s),
      ),
      topLeft: Radius.circular(r - s),
      topRight: Radius.circular(r - s),
    );
    MonoPainting.fillRRect(canvas, inner, theme.paper);
  }

  @override
  bool shouldRepaint(_TabPainter old) =>
      old.theme != theme || old.selected != selected;
}

class _BaselinePainter extends CustomPainter {
  const _BaselinePainter(this.theme);

  final MonoThemeData theme;

  @override
  void paint(Canvas canvas, Size size) =>
      MonoPainting.fill(canvas, Offset.zero & size, theme.ink);

  @override
  bool shouldRepaint(_BaselinePainter old) => old.theme != theme;
}

/// A [MonoTabBar] above a framed panel showing the selected page.
///
/// Manages its own selection unless [selectedIndex] and [onChanged] are
/// supplied.
class MonoTabView extends StatefulWidget {
  /// Creates a tab view.
  const MonoTabView({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.padding = const EdgeInsets.all(12),
  });

  /// Tab labels.
  final List<String> tabs;

  /// One page per tab.
  final List<Widget> children;

  /// Initially selected tab.
  final int initialIndex;

  /// Padding inside the panel.
  final EdgeInsets padding;

  @override
  State<MonoTabView> createState() => _MonoTabViewState();
}

class _MonoTabViewState extends State<MonoTabView> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabs.length == widget.children.length,
      'MonoTabView needs one child per tab.',
    );
    final MonoThemeData theme = MonoTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        MonoTabBar(
          tabs: widget.tabs,
          selectedIndex: _index,
          onChanged: (int i) => setState(() => _index = i),
        ),
        CustomPaint(
          painter: _PanelPainter(theme),
          child: Semantics(
            role: SemanticsRole.tabPanel,
            container: true,
            explicitChildNodes: true,
            child: Padding(
              padding:
                  widget.padding +
                  EdgeInsets.fromLTRB(
                    theme.stroke,
                    0,
                    theme.stroke,
                    theme.stroke,
                  ),
              child: IndexedStack(
                index: _index,
                sizing: StackFit.loose,
                children: widget.children,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PanelPainter extends CustomPainter {
  const _PanelPainter(this.theme);

  final MonoThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double s = theme.stroke;
    MonoPainting.fill(canvas, r, theme.paper);
    MonoPainting.fill(canvas, Rect.fromLTWH(0, 0, s, size.height), theme.ink);
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(size.width - s, 0, s, size.height),
      theme.ink,
    );
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(0, size.height - s, size.width, s),
      theme.ink,
    );
  }

  @override
  bool shouldRepaint(_PanelPainter old) => old.theme != theme;
}
