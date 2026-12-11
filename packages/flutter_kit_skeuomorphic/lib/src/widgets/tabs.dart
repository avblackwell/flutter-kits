import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// A row of leather folder tabs. The selected tab is raised and joins the
/// panel below it; pair it with a [SkeuoTabPanel].
///
/// Arrow keys move focus between tabs; Enter or Space selects.
class SkeuoTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const SkeuoTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(tabs.length > 0);

  /// Tab captions.
  final List<String> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab the user selects. When null the tabs are
  /// disabled.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final ValueChanged<int>? changed = onChanged;
    return Semantics(
      container: true,
      role: SemanticsRole.tabBar,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (int i = 0; i < tabs.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _SkeuoTab(
                  label: tabs[i],
                  selected: i == selectedIndex,
                  onPressed: changed == null ? null : () => changed(i),
                  theme: theme,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SkeuoTab extends StatelessWidget {
  const _SkeuoTab({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.theme,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final SkeuoThemeData theme;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.vertical(
      top: Radius.circular(theme.radius),
    );
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: selected,
      enabled: onPressed != null,
      child: SkeuoPressable(
        onPressed: onPressed,
        builder: (BuildContext context, Set<WidgetState> states, Widget? _) {
          final bool hovered = states.contains(WidgetState.hovered);
          return SkeuoFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(theme.radius + 3),
            ),
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.only(top: selected ? 0 : (hovered ? 3 : 6)),
              child: CustomPaint(
                painter: LeatherPainter(
                  theme: theme,
                  borderRadius: radius,
                  color: selected
                      ? null
                      : Color.lerp(theme.leather, theme.leatherShade, 0.45),
                  stitched: false,
                ),
                foregroundPainter: _TabSeamPainter(theme, selected),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18, 10, 18, selected ? 12 : 8),
                  child: Text(
                    label.toUpperCase(),
                    style: theme.labelStyle.copyWith(
                      color: selected
                          ? theme.engraving
                          : theme.engraving.withValues(alpha: 0.65),
                      shadows: <Shadow>[
                        Shadow(
                          color: theme.shadow.withValues(alpha: 0.6),
                          offset: const Offset(0, -1),
                        ),
                      ],
                    ),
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

class _TabSeamPainter extends CustomPainter {
  const _TabSeamPainter(this.theme, this.selected);

  final SkeuoThemeData theme;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = theme.stitchInset * 0.7;
    final double r = theme.radius - inset / 2;
    final Path seam = Path()
      ..moveTo(inset, size.height)
      ..lineTo(inset, inset + r)
      ..arcToPoint(Offset(inset + r, inset), radius: Radius.circular(r))
      ..lineTo(size.width - inset - r, inset)
      ..arcToPoint(
        Offset(size.width - inset, inset + r),
        radius: Radius.circular(r),
      )
      ..lineTo(size.width - inset, size.height);
    paintStitches(canvas, seam, theme);
    if (!selected) {
      // Shadow cast by the raised panel edge.
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 5, size.width, 5),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[
              theme.shadow.withValues(alpha: 0.45),
              theme.shadow.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, size.height - 5, size.width, 5)),
      );
    }
  }

  @override
  bool shouldRepaint(_TabSeamPainter oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.selected != selected;
}

/// The leather panel a [SkeuoTabBar] sits on. Its top-left corner is square
/// so the first tab joins it seamlessly.
class SkeuoTabPanel extends StatelessWidget {
  /// Creates a tab panel.
  const SkeuoTabPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  /// The content of the selected tab, often a `SkeuoPaper`.
  final Widget child;

  /// Space around [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final Radius r = Radius.circular(theme.radius);
    return Semantics(
      container: true,
      role: SemanticsRole.tabPanel,
      child: SkeuoLeather(
        borderRadius: BorderRadius.only(
          topRight: r,
          bottomLeft: r,
          bottomRight: r,
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}
