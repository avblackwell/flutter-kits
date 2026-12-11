import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';

/// A row of joined gel segments where exactly one is selected. Works as a
/// tab strip or a segmented control.
///
/// Left and right arrow keys move the selection while a segment has focus.
class GlossySegmentedTabs extends StatelessWidget {
  /// Creates a segmented tab strip.
  const GlossySegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  /// Text of each segment.
  final List<String> labels;

  /// Index of the selected segment.
  final int selectedIndex;

  /// Called with the chosen index; null disables the strip.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    assert(labels.isNotEmpty, 'GlossySegmentedTabs needs at least one label.');
    final theme = GlossyTheme.of(context);
    final r = Radius.circular(theme.controlHeight / 2);
    final last = labels.length - 1;

    void move(int delta) {
      final next = (selectedIndex + delta).clamp(0, last);
      if (next != selectedIndex) onChanged?.call(next);
    }

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowRight): _Step(1),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _Step(-1),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _Step: CallbackAction<_Step>(onInvoke: (i) => move(i.delta)),
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(r),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: theme.shadow,
                blurRadius: theme.shadowBlur,
                offset: Offset(0, theme.shadowBlur / 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (var i = 0; i < labels.length; i++)
                Flexible(
                  child: _Segment(
                    label: labels[i],
                    selected: i == selectedIndex,
                    index: i,
                    count: labels.length,
                    borderRadius: BorderRadius.horizontal(
                      left: i == 0 ? r : Radius.zero,
                      right: i == last ? r : Radius.zero,
                    ),
                    onPressed: onChanged == null ? null : () => onChanged!(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends Intent {
  const _Step(this.delta);
  final int delta;
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.index,
    required this.count,
    required this.borderRadius,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final int index;
  final int count;
  final BorderRadius borderRadius;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      hint: 'Tab ${index + 1} of $count',
      container: true,
      child: GlossyPressable(
        onPressed: onPressed,
        selected: selected,
        builder: (context, states) {
          final focused = states.contains(WidgetState.focused);
          final hovered = states.contains(WidgetState.hovered);
          final color = selected
              ? theme.accent
              : hovered
              ? Color.lerp(theme.neutral, theme.accent, 0.15)!
              : theme.neutral;
          return Opacity(
            opacity: states.contains(WidgetState.disabled)
                ? theme.disabledOpacity
                : 1,
            child: GelSurface(
              color: color,
              borderRadius: borderRadius,
              glossStrength: theme.glossStrength,
              pressed: states.contains(WidgetState.pressed),
              outlineColor: theme.border,
              child: Container(
                height: theme.controlHeight,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                foregroundDecoration: focused
                    ? BoxDecoration(
                        borderRadius: borderRadius,
                        border: Border.all(color: theme.focusRing, width: 2),
                      )
                    : null,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.labelStyle.copyWith(
                    color: selected ? theme.onAccent : theme.text,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

/// A tab strip above a brushed panel that shows the selected page.
///
/// Pages that are not selected are kept alive but not painted, so their
/// state survives switching tabs.
class GlossyTabView extends StatefulWidget {
  /// Creates a tab view with one page per label.
  const GlossyTabView({
    super.key,
    required this.labels,
    required this.children,
    this.initialIndex = 0,
    this.onChanged,
  });

  /// Tab captions.
  final List<String> labels;

  /// Pages, one per label.
  final List<Widget> children;

  /// Initially selected tab.
  final int initialIndex;

  /// Called when the selected tab changes.
  final ValueChanged<int>? onChanged;

  @override
  State<GlossyTabView> createState() => _GlossyTabViewState();
}

class _GlossyTabViewState extends State<GlossyTabView> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.labels.length == widget.children.length,
      'GlossyTabView needs exactly one child per label.',
    );
    final theme = GlossyTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: GlossySegmentedTabs(
            labels: widget.labels,
            selectedIndex: _index,
            onChanged: (i) {
              setState(() => _index = i);
              widget.onChanged?.call(i);
            },
          ),
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(theme.radius),
            border: Border.all(color: theme.border.withValues(alpha: 0.6)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: IndexedStack(index: _index, children: widget.children),
          ),
        ),
      ],
    );
  }
}
