import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';

/// A row of hand-drawn notebook tabs.
///
/// The selected tab is filled with paper and sits on top of a pencil
/// baseline. Use [SketchTabs] for a bar with switching content.
class SketchTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const SketchTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.scrollable = false,
  });

  /// Tab labels, usually [Text] widgets.
  final List<Widget> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the tapped tab's index.
  final ValueChanged<int> onSelected;

  /// Whether the bar scrolls horizontally when there are many tabs.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (int i = 0; i < tabs.length; i++)
          _SketchTab(
            selected: i == selectedIndex,
            onTap: () => onSelected(i),
            seed: i * 13 + 1,
            child: tabs[i],
          ),
      ],
    );
    return Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      child: CustomPaint(
        painter: _BaselinePainter(theme: theme, seed: 41),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: scrollable
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: row,
                )
              : row,
        ),
      ),
    );
  }
}

class _BaselinePainter extends SketchPainter {
  _BaselinePainter({required super.theme, required super.seed});

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Path p = Path();
    sketcher.line(
      p,
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
    );
    canvas.drawPath(p, inkPaint(theme.inkColor));
  }

  @override
  bool shouldRepaint(_BaselinePainter oldDelegate) =>
      oldDelegate.theme != theme;
}

class _SketchTab extends StatelessWidget {
  const _SketchTab({
    required this.selected,
    required this.onTap,
    required this.seed,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      button: true,
      child: SketchInteractive(
        onTap: onTap,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool hovered = states.contains(WidgetState.hovered);
          return SketchFocusRing(
            visible: states.contains(WidgetState.focused),
            outset: 2,
            child: Padding(
              padding: EdgeInsets.only(top: selected ? 0 : 6, right: 2),
              child: CustomPaint(
                painter: _TabPainter(
                  theme: theme,
                  seed: seed,
                  selected: selected,
                  hovered: hovered,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: selected ? 14 : 11,
                  ),
                  child: DefaultTextStyle.merge(
                    style: theme.textStyle.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                      color: selected ? theme.inkColor : theme.mutedInkColor,
                    ),
                    child: child,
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

class _TabPainter extends SketchPainter {
  _TabPainter({
    required super.theme,
    required super.seed,
    required this.selected,
    required this.hovered,
  });

  final bool selected;
  final bool hovered;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final double inset = theme.strokeWidth;
    final Rect r = Rect.fromLTRB(inset, inset, size.width - inset, size.height);
    const double slant = 6;
    final List<Offset> outline = <Offset>[
      r.bottomLeft,
      Offset(r.left + slant, r.top),
      Offset(r.right - slant, r.top),
      r.bottomRight,
    ];
    final Path shape = Path()..addPolygon(outline, true);
    if (selected) {
      canvas.drawPath(shape, Paint()..color = theme.surfaceColor);
      // Rub out the baseline beneath the selected tab.
      canvas.drawRect(
        Rect.fromLTRB(r.left + 1, r.bottom - 3, r.right - 1, r.bottom + 2),
        Paint()..color = theme.surfaceColor,
      );
    } else if (hovered) {
      canvas
        ..save()
        ..clipPath(shape)
        ..drawPath(
          sketcher.hatch(r, gap: theme.hatchGap, angle: theme.hatchAngle),
          inkPaint(
            theme.mutedInkColor.withValues(alpha: 0.4),
            widthFactor: 0.7,
          ),
        )
        ..restore();
    }
    final Path p = Path();
    final int passes = theme.doubleStroke ? 2 : 1;
    for (int i = 0; i < passes; i++) {
      sketcher.polyline(p, outline, overshoot: 1);
    }
    canvas.drawPath(
      p,
      inkPaint(selected ? theme.inkColor : theme.mutedInkColor),
    );
  }

  @override
  bool shouldRepaint(_TabPainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.hovered != hovered ||
      oldDelegate.theme != theme;
}

/// A tab bar plus the page for the selected tab, inside a paper panel.
class SketchTabs extends StatefulWidget {
  /// Creates tabs. [tabs] and [children] must be the same length.
  const SketchTabs({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.onChanged,
    this.padding = const EdgeInsets.all(16),
  });

  /// Tab labels.
  final List<Widget> tabs;

  /// One page per tab.
  final List<Widget> children;

  /// Tab selected first.
  final int initialIndex;

  /// Called when the selected tab changes.
  final ValueChanged<int>? onChanged;

  /// Padding inside the page panel.
  final EdgeInsetsGeometry padding;

  @override
  State<SketchTabs> createState() => _SketchTabsState();
}

class _SketchTabsState extends State<SketchTabs> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabs.length == widget.children.length,
      'SketchTabs needs one child per tab.',
    );
    final SketchThemeData theme = SketchTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SketchTabBar(
          tabs: widget.tabs,
          selectedIndex: _index,
          onSelected: (int i) {
            setState(() => _index = i);
            widget.onChanged?.call(i);
          },
        ),
        Semantics(
          role: SemanticsRole.tabPanel,
          container: true,
          child: DecoratedBox(
            decoration: SketchDecoration.fromTheme(
              theme,
              shape: SketchShape.none,
              fill: SketchFill.solid,
              fillColor: theme.surfaceColor,
            ).copyWith(roughness: 0),
            child: CustomPaint(
              foregroundPainter: _PanelSidesPainter(theme: theme, seed: 77),
              child: Padding(
                padding: widget.padding,
                child: IndexedStack(index: _index, children: widget.children),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PanelSidesPainter extends SketchPainter {
  _PanelSidesPainter({required super.theme, required super.seed});

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final double i = theme.strokeWidth;
    final Path p = Path();
    sketcher.polyline(p, <Offset>[
      Offset(i, 0),
      Offset(i, size.height - i),
      Offset(size.width - i, size.height - i),
      Offset(size.width - i, 0),
    ], overshoot: 1.5);
    canvas.drawPath(p, inkPaint(theme.inkColor));
  }

  @override
  bool shouldRepaint(_PanelSidesPainter oldDelegate) =>
      oldDelegate.theme != theme;
}
