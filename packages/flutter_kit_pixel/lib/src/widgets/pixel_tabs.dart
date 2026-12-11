import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// One tab in a [PixelTabBar].
@immutable
class PixelTab {
  /// Creates a tab description.
  const PixelTab({required this.label, this.icon});

  /// The tab's text.
  final String label;

  /// An optional icon shown before [label].
  final PixelIconData? icon;
}

/// A row of folder-style tabs. The selected tab rises and joins the panel
/// below it; see [PixelTabs] for a tab bar with its panel.
class PixelTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const PixelTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(tabs.length > 0);

  /// The tabs, in order.
  final List<PixelTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab the user picks.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return FocusTraversalGroup(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        // The tab bar role sits inside the scroll view so that its semantic
        // children are the tabs themselves.
        child: Semantics(
          role: SemanticsRole.tabBar,
          container: true,
          explicitChildNodes: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              SizedBox(width: theme.px(2)),
              for (int i = 0; i < tabs.length; i++)
                _PixelTabButton(
                  tab: tabs[i],
                  selected: i == selectedIndex,
                  onTap: onChanged == null ? null : () => onChanged!(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PixelTabButton extends StatelessWidget {
  const _PixelTabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final PixelTab tab;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final Color content = selected ? theme.text : theme.textMuted;
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      label: tab.label,
      onTap: onTap,
      child: PixelTappable(
        excludeChildSemantics: true,
        onTap: onTap,
        builder: (BuildContext context, PixelControlState state) {
          return Padding(
            padding: EdgeInsets.only(
              top: selected ? 0 : theme.px(2),
              right: theme.px(1),
            ),
            child: PixelFocusOutline(
              visible: state.focused,
              child: CustomPaint(
                painter: _TabPainter(
                  theme: theme,
                  selected: selected,
                  hovered: state.hovered,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    theme.px(4),
                    theme.px(selected ? 3 : 2),
                    theme.px(4),
                    theme.px(selected ? 2 : 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (tab.icon != null) ...<Widget>[
                        PixelIcon(tab.icon!, color: content),
                        SizedBox(width: theme.px(2)),
                      ],
                      Text(
                        tab.label,
                        style: theme.labelStyle.copyWith(color: content),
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
  }
}

class _TabPainter extends CustomPainter {
  const _TabPainter({
    required this.theme,
    required this.selected,
    required this.hovered,
  });

  final PixelThemeData theme;
  final bool selected;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = theme.pixelSize;
    final Paint paint = Paint()..isAntiAlias = false;
    final double w = size.width;
    final double h = size.height;
    // The selected tab reaches two art pixels below its box to cover the
    // panel's top outline and bevel, so the two read as one shape.
    final double bottom = selected ? h + p * 2 : h;

    paint.color = theme.outline;
    canvas
      ..drawRect(Rect.fromLTRB(p, 0, w - p, p), paint)
      ..drawRect(Rect.fromLTRB(0, p, p, selected ? h + p : h), paint)
      ..drawRect(Rect.fromLTRB(w - p, p, w, selected ? h + p : h), paint);

    Color fill = selected ? theme.surface : theme.surfaceSunken;
    if (hovered && !selected) {
      fill = Color.lerp(fill, theme.surface, 0.5)!;
    }
    paint.color = fill;
    canvas.drawRect(Rect.fromLTRB(p, p, w - p, bottom), paint);

    paint.color = selected ? theme.highlight : theme.shade;
    canvas
      ..drawRect(Rect.fromLTRB(p, p, w - p * 2, p * 2), paint)
      ..drawRect(Rect.fromLTRB(p, p, p * 2, bottom), paint);
    if (selected) {
      paint.color = theme.shade;
      canvas.drawRect(Rect.fromLTRB(w - p * 2, p * 2, w - p, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(_TabPainter old) =>
      old.theme != theme || old.selected != selected || old.hovered != hovered;
}

/// A [PixelTabBar] joined to a raised panel that shows the selected
/// [children] entry.
class PixelTabs extends StatelessWidget {
  /// Creates tabs with one child per tab.
  const PixelTabs({
    super.key,
    required this.tabs,
    required this.children,
    required this.selectedIndex,
    required this.onChanged,
    this.padding,
  }) : assert(tabs.length == children.length);

  /// The tabs, in order.
  final List<PixelTab> tabs;

  /// One panel body per tab.
  final List<Widget> children;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab the user picks.
  final ValueChanged<int>? onChanged;

  /// Padding inside the panel.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    // Laid out bottom-up so the tab bar paints after (on top of) the panel,
    // which lets the selected tab cover the panel's top edge.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      verticalDirection: VerticalDirection.up,
      children: <Widget>[
        Semantics(
          role: SemanticsRole.tabPanel,
          container: true,
          child: PixelPanel(
            padding: padding ?? EdgeInsets.all(theme.px(4)),
            child: KeyedSubtree(
              key: ValueKey<int>(selectedIndex),
              child: children[selectedIndex],
            ),
          ),
        ),
        PixelTabBar(
          tabs: tabs,
          selectedIndex: selectedIndex,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
