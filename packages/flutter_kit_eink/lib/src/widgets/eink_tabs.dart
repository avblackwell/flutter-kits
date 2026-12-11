import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A row of text tabs over a hairline. The selected tab is set in bold with
/// a heavy rule beneath; switching is instant.
///
/// Left and right arrow keys move between tabs.
class EinkTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const EinkTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  /// Tab labels.
  final List<String> tabs;

  /// The selected tab.
  final int selectedIndex;

  /// Called with the tapped tab. Null disables the bar.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    assert(tabs.isNotEmpty, 'EinkTabBar needs at least one tab.');
    final EinkThemeData theme = EinkTheme.of(context);
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight):
              DirectionalFocusIntent(TraversalDirection.right),
          SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
            TraversalDirection.left,
          ),
        },
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: theme.hairline)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Semantics(
              container: true,
              role: SemanticsRole.tabBar,
              explicitChildNodes: true,
              child: Row(
                children: <Widget>[
                  for (var i = 0; i < tabs.length; i++)
                    _EinkTab(
                      label: tabs[i],
                      selected: i == selectedIndex,
                      onPressed: onChanged == null ? null : () => onChanged!(i),
                      position: i,
                      count: tabs.length,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EinkTab extends StatelessWidget {
  const _EinkTab({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.position,
    required this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final int position;
  final int count;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      button: true,
      enabled: onPressed != null,
      label: label,
      hint: 'Tab ${position + 1} of $count',
      child: EinkPressable(
        excludeChildSemantics: true,
        onPressed: onPressed,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool pressed = states.contains(WidgetState.pressed);
          final bool disabled = states.contains(WidgetState.disabled);
          final Color fg = disabled
              ? theme.faintInk
              : pressed
              ? theme.paper
              : theme.ink;
          return EinkFocusFrame(
            focused: states.contains(WidgetState.focused),
            gap: -2,
            child: Container(
              height: theme.controlHeight + 4,
              padding: EdgeInsets.symmetric(horizontal: theme.unit * 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pressed ? theme.ink : null,
                border: Border(
                  bottom: BorderSide(
                    color: selected ? theme.ink : const Color(0x00000000),
                    width: theme.ruleWidth * 2,
                  ),
                ),
              ),
              child: Text(
                label,
                style: theme.typography.label.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  fontVariations: <FontVariation>[
                    FontVariation.weight(selected ? 700 : 400),
                  ],
                  decoration: states.contains(WidgetState.hovered) && !selected
                      ? TextDecoration.underline
                      : null,
                  decorationColor: fg,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A [EinkTabBar] with one page per tab. Only the selected page is built.
class EinkTabs extends StatefulWidget {
  /// Creates tabs; [tabs] and [children] must have the same length.
  const EinkTabs({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.onChanged,
    this.expand = false,
  });

  /// Whether the page fills the remaining height. Set this when the tabs sit
  /// in a bounded area and the pages scroll.
  final bool expand;

  /// Tab labels.
  final List<String> tabs;

  /// One page per tab.
  final List<Widget> children;

  /// The tab selected at first.
  final int initialIndex;

  /// Called when the selected tab changes.
  final ValueChanged<int>? onChanged;

  @override
  State<EinkTabs> createState() => _EinkTabsState();
}

class _EinkTabsState extends State<EinkTabs> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabs.length == widget.children.length,
      'EinkTabs needs one child per tab.',
    );
    final Widget page = KeyedSubtree(
      key: ValueKey<int>(_index),
      child: widget.children[_index],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        EinkTabBar(
          tabs: widget.tabs,
          selectedIndex: _index,
          onChanged: (int i) {
            setState(() => _index = i);
            widget.onChanged?.call(i);
          },
        ),
        if (widget.expand) Expanded(child: page) else page,
      ],
    );
  }
}
