import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_tokens.dart';

/// One tab in a [KitTabs] strip.
@immutable
class KitTab<T> {
  /// Creates a tab for [value].
  const KitTab({required this.value, required this.label, this.enabled = true});

  /// The value this tab selects.
  final T value;

  /// The tab's text.
  final String label;

  /// Whether the tab can be selected.
  final bool enabled;
}

/// A strip of tabs, one of which is selected.
///
/// This is only the tab strip; show the selected tab's content below it.
/// The strip is exactly one medium control tall.
class KitTabs<T> extends StatelessWidget {
  /// Creates a tab strip.
  const KitTabs({
    super.key,
    required this.value,
    required this.onChanged,
    required this.tabs,
    this.expand = false,
  });

  /// The selected tab's value.
  final T value;

  /// Called with the value of the tab the user picks.
  final ValueChanged<T> onChanged;

  /// The tabs.
  final List<KitTab<T>> tabs;

  /// Whether the tabs share the full width equally.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final double pad = metrics.tabListPadding;
    final double tabHeight = metrics.controlHeight(KitControlSize.md) - pad * 2;
    Widget buildTab(KitTab<T> tab) {
      final bool selected = tab.value == value;
      return Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        enabled: tab.enabled,
        child: KitPressable(
          onPressed: tab.enabled ? () => onChanged(tab.value) : null,
          selected: selected,
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: KitPart.tab,
                states: states,
                weight: KitFontWeight.medium,
                child: SizedBox(
                  height: tabHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: metrics.controlPaddingX(KitControlSize.sm),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
        ),
      );
    }

    return Semantics(
      role: SemanticsRole.tabBar,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: KitSurface(
          part: KitPart.tabList,
          child: Padding(
            padding: EdgeInsets.all(pad),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              spacing: pad,
              children: <Widget>[
                for (final KitTab<T> tab in tabs)
                  if (expand) Expanded(child: buildTab(tab)) else buildTab(tab),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('tabs', tabs.length));
  }
}
