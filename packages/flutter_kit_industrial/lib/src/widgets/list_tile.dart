/// @docImport 'lamps.dart';
/// @docImport 'trend.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../foundation/process_limits.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A list row with an engraved divider, optional leading and trailing
/// widgets and a lit selection bar.
class IndustrialListTile extends StatelessWidget {
  /// Creates a list tile.
  const IndustrialListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.dense = false,
  });

  /// Main text.
  final String title;

  /// Secondary text.
  final String? subtitle;

  /// Widget before the text, for example an [IndicatorLamp].
  final Widget? leading;

  /// Widget after the text, for example a value or a switch.
  final Widget? trailing;

  /// Called when tapped. Null makes the row non-interactive.
  final VoidCallback? onTap;

  /// Whether the row is selected.
  final bool selected;

  /// Tighter vertical padding.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    Widget row(Set<WidgetState> states) {
      final bool hovered = states.contains(WidgetState.hovered);
      return FocusRing(
        focused: states.contains(WidgetState.focused),
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? Color.lerp(t.panel, t.accent, 0.16)
                : hovered
                ? Color.lerp(t.panel, t.edgeLight, 0.08)
                : null,
            border: Border(
              left: BorderSide(
                color: selected ? t.accent : const Color(0x00000000),
                width: 4,
              ),
              bottom: BorderSide(color: t.edgeDark),
            ),
          ),
          padding: EdgeInsets.fromLTRB(12, dense ? 6 : 10, 12, dense ? 6 : 10),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: t.bodyStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: t.labelStyle.copyWith(letterSpacing: 0.4),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
        ),
      );
    }

    if (onTap == null) {
      return Semantics(
        container: true,
        selected: selected,
        child: row(const <WidgetState>{}),
      );
    }
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Pressable(
        onActivate: onTap,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) => row(states),
      ),
    );
  }
}

/// A list row for a process variable: tag and description on the left,
/// value, unit and limit tag on the right. Drawn neutral when normal and
/// in the limit color when abnormal.
class ProcessVariableTile extends StatelessWidget {
  /// Creates a process variable row.
  const ProcessVariableTile({
    super.key,
    required this.tag,
    required this.value,
    this.description,
    this.unit,
    this.limits = ProcessLimits.none,
    this.fractionDigits = 1,
    this.trend,
    this.onTap,
  });

  /// Instrument tag.
  final String tag;

  /// Current value, or null for no data.
  final double? value;

  /// Description.
  final String? description;

  /// Engineering unit.
  final String? unit;

  /// Limits to evaluate [value] against.
  final ProcessLimits limits;

  /// Decimals shown.
  final int fractionDigits;

  /// Optional sparkline, typically a compact [TrendChart].
  final Widget? trend;

  /// Called when tapped, for example to open a faceplate.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final LimitState state = value == null
        ? LimitState.normal
        : limits.evaluate(value!);
    final Color? lc = t.limitColor(state);
    final String shown = formatValue(value, fractionDigits);
    return MergeSemantics(
      child: IndustrialListTile(
        title: tag,
        subtitle: description,
        onTap: onTap,
        dense: true,
        trailing: Semantics(
          value: value == null
              ? 'no data'
              : '$shown${unit == null ? '' : ' $unit'}${state.isAbnormal ? ', ${state.name} limit' : ''}',
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (trend != null) ...<Widget>[
                  SizedBox(width: 90, height: 28, child: trend),
                  const SizedBox(width: 12),
                ],
                Container(
                  width: 28,
                  alignment: Alignment.center,
                  child: Text(
                    state.shortLabel,
                    style: t.titleStyle.copyWith(
                      fontSize: 11,
                      color: lc ?? t.inkMuted,
                    ),
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 84),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  color: lc ?? t.screen,
                  child: Text(
                    shown,
                    textAlign: TextAlign.end,
                    style: t.valueStyle.copyWith(
                      fontSize: 15,
                      color: lc == null ? t.screenInk : t.onColor(lc),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      unit ?? '',
                      style: t.labelStyle.copyWith(letterSpacing: 0.3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
