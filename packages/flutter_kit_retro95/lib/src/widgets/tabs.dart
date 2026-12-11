import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';

/// One page of a [Retro95TabView].
@immutable
class Retro95Tab {
  /// Creates a tab with a [label] and the [content] shown when selected.
  const Retro95Tab({required this.label, required this.content});

  /// The tab caption.
  final String label;

  /// The page body.
  final Widget content;
}

/// A property-sheet style tab control: a row of tabs over a raised panel.
///
/// Controlled: pass [selectedIndex] and update it from [onChanged]. Left and
/// right arrow keys move between tabs when one has focus.
class Retro95TabView extends StatelessWidget {
  /// Creates a tab view.
  const Retro95TabView({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.padding = const EdgeInsets.all(10),
  }) : assert(tabs.length > 0);

  /// The pages.
  final List<Retro95Tab> tabs;

  /// Index of the visible page.
  final int selectedIndex;

  /// Called with the index of a tab the user picks.
  final ValueChanged<int> onChanged;

  /// Space inside the panel.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final int selected = selectedIndex.clamp(0, tabs.length - 1);
    // Laid out bottom-up so the tab strip paints *after* the panel, letting
    // the selected tab cover the panel's top edge.
    return Column(
      verticalDirection: VerticalDirection.up,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(
          child: Semantics(
            role: SemanticsRole.tabPanel,
            container: true,
            explicitChildNodes: true,
            child: _Panel(
              padding: padding,
              child: KeyedSubtree(
                key: ValueKey<int>(selected),
                child: tabs[selected].content,
              ),
            ),
          ),
        ),
        FocusTraversalGroup(
          child: Shortcuts(
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.arrowRight): _MoveTabIntent(1),
              SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveTabIntent(-1),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                _MoveTabIntent: CallbackAction<_MoveTabIntent>(
                  onInvoke: (_MoveTabIntent i) {
                    final int next = (selected + i.delta) % tabs.length;
                    onChanged(next);
                    return null;
                  },
                ),
              },
              child: Semantics(
                role: SemanticsRole.tabBar,
                container: true,
                explicitChildNodes: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    for (int i = 0; i < tabs.length; i++)
                      _TabButton(
                        label: tabs[i].label,
                        selected: i == selected,
                        first: i == 0,
                        onTap: () => onChanged(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoveTabIntent extends Intent {
  const _MoveTabIntent(this.delta);
  final int delta;
}

/// The panel is a window bevel whose top edge is drawn by [_Panel] so the
/// selected tab can merge into it.
class _Panel extends StatelessWidget {
  const _Panel({required this.padding, required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Retro95Bevel(
      style: Retro95BevelStyle.window,
      padding: padding,
      child: child,
    );
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.first,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool first;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool sel = widget.selected;
    return Semantics(
      role: SemanticsRole.tab,
      selected: sel,
      button: true,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onTap,
          // Selected tabs are 2px taller and overlap the panel's top edge;
          // unselected tabs sit 2px lower.
          child: Transform.translate(
            offset: Offset(sel && !widget.first ? -2 : 0, sel ? 2 : 0),
            child: Padding(
              padding: EdgeInsets.only(top: sel ? 0 : 2),
              child: CustomPaint(
                painter: _TabPainter(theme: theme, selected: sel),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    sel ? 8 : 6,
                    sel ? 4 : 3,
                    sel ? 8 : 6,
                    sel ? 4 : 2,
                  ),
                  child: Retro95FocusRing(
                    visible: _focused,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Retro95Label(child: Text(widget.label)),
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

class _TabPainter extends CustomPainter {
  _TabPainter({required this.theme, required this.selected});

  final Retro95ThemeData theme;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p..color = c);
    final double w = size.width;
    final double h = size.height;
    // Face (extends to the bottom so a selected tab hides the panel edge).
    rect(1, 1, w - 2, h, theme.face);
    // Left + top highlight with a clipped corner.
    rect(0, 2, 1, h - 2, theme.highlight);
    rect(1, 1, 1, 1, theme.highlight);
    rect(2, 0, w - 4, 1, theme.highlight);
    // Right shadow.
    rect(w - 2, 1, 1, 1, theme.darkShadow);
    rect(w - 1, 2, 1, h - 2, theme.darkShadow);
    rect(w - 2, 2, 1, h - 2, theme.shadow);
  }

  @override
  bool shouldRepaint(_TabPainter old) =>
      old.selected != selected || old.theme != theme;
}
