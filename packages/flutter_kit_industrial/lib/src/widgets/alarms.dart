import 'package:flutter/widgets.dart';

import '../foundation/alarm.dart';
import '../foundation/flasher.dart';
import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';
import 'buttons.dart';
import 'panel.dart';

/// A full-width alarm message bar.
///
/// Unacknowledged alarms flash their severity block; acknowledged ones are
/// steady. Critical alarms get a hazard-striped edge. The banner is a live
/// region so screen readers announce it when it appears or changes.
class AlarmBanner extends StatelessWidget {
  /// Creates an alarm banner.
  const AlarmBanner({
    super.key,
    required this.severity,
    required this.message,
    this.tag,
    this.timestamp,
    this.acknowledged = false,
    this.onAcknowledge,
    this.onDismiss,
  });

  /// Severity; sets the color and announcement wording.
  final AlarmSeverity severity;

  /// The alarm text, for example "Discharge pressure high".
  final String message;

  /// Source tag, for example "PT-101".
  final String? tag;

  /// When the alarm was raised. Shown as HH:MM:SS.
  final DateTime? timestamp;

  /// Whether the operator has acknowledged it.
  final bool acknowledged;

  /// Shows an ACK button while unacknowledged.
  final VoidCallback? onAcknowledge;

  /// Shows a clear button once acknowledged.
  final VoidCallback? onDismiss;

  static String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color c = t.severityColor(severity);
    final String? time = timestamp == null
        ? null
        : '${_two(timestamp!.hour)}:${_two(timestamp!.minute)}:${_two(timestamp!.second)}';
    final bool critical = severity == AlarmSeverity.critical;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${severity.label}${tag == null ? '' : ', $tag'}: $message',
      value: acknowledged ? 'acknowledged' : 'unacknowledged',
      child: DecoratedBox(
        decoration: bevelDecoration(t, raised: true, color: t.panelRaised),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (critical)
                const RotatedBox(
                  quarterTurns: 1,
                  child: HazardStripe(height: 10),
                ),
              Flasher(
                active: !acknowledged,
                halfPeriod: t.fastFlash,
                builder: (BuildContext context, bool phase) => Container(
                  width: 92,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                  color: phase ? c : Color.lerp(c, t.panelSunken, 0.75),
                  child: ExcludeSemantics(
                    child: Text(
                      severity.label.toUpperCase(),
                      style: t.titleStyle.copyWith(
                        fontSize: 11,
                        color: phase ? t.onColor(c) : t.ink,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (tag != null || time != null)
                          Text(
                            <String>[?time, ?tag].join('  ·  '),
                            style: t.labelStyle.copyWith(letterSpacing: 0.6),
                          ),
                        Text(
                          message,
                          style: t.bodyStyle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!acknowledged && onAcknowledge != null)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Center(
                    child: IndustrialButton(
                      onPressed: onAcknowledge,
                      label: 'Ack',
                      minWidth: 64,
                    ),
                  ),
                ),
              if (acknowledged && onDismiss != null)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Center(
                    child: IndustrialButton(
                      onPressed: onDismiss,
                      label: 'Clear',
                      minWidth: 64,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One window of an [AnnunciatorPanel].
@immutable
class AnnunciatorWindow {
  /// Creates a window.
  const AnnunciatorWindow({
    required this.legend,
    this.state = AnnunciatorState.normal,
    this.severity = AlarmSeverity.alarm,
  });

  /// Engraved legend, for example "LUBE OIL PRESS LOW".
  final String legend;

  /// Ring-back state.
  final AnnunciatorState state;

  /// Severity, which sets the backlight color.
  final AlarmSeverity severity;
}

/// A grid of backlit alarm windows, like a hard-wired annunciator.
///
/// Windows flash fast when a condition is new, burn steady once
/// acknowledged, and flash slowly when the condition clears before reset.
/// Tapping a window (or pressing Enter on it) calls [onWindowPressed].
class AnnunciatorPanel extends StatelessWidget {
  /// Creates an annunciator.
  const AnnunciatorPanel({
    super.key,
    required this.windows,
    this.columns = 4,
    this.windowHeight = 56,
    this.onWindowPressed,
  });

  /// Windows in reading order.
  final List<AnnunciatorWindow> windows;

  /// Windows per row.
  final int columns;

  /// Height of each window.
  final double windowHeight;

  /// Called with the index of a pressed window.
  final ValueChanged<int>? onWindowPressed;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final List<Widget> rows = <Widget>[];
    for (int r = 0; r * columns < windows.length; r++) {
      rows.add(
        Row(
          children: <Widget>[
            for (int c = 0; c < columns; c++)
              Expanded(
                child: r * columns + c < windows.length
                    ? _AnnunciatorTile(
                        window: windows[r * columns + c],
                        height: windowHeight,
                        theme: t,
                        onPressed: onWindowPressed == null
                            ? null
                            : () => onWindowPressed!(r * columns + c),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: 'Annunciator',
      child: Container(
        padding: const EdgeInsets.all(3),
        color: t.edgeDark,
        child: Column(mainAxisSize: MainAxisSize.min, children: rows),
      ),
    );
  }
}

class _AnnunciatorTile extends StatelessWidget {
  const _AnnunciatorTile({
    required this.window,
    required this.height,
    required this.theme,
    required this.onPressed,
  });

  final AnnunciatorWindow window;
  final double height;
  final IndustrialThemeData theme;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = theme;
    final Color c = t.severityColor(window.severity);
    final String stateText = switch (window.state) {
      AnnunciatorState.normal => 'normal',
      AnnunciatorState.activeUnacknowledged => 'active, unacknowledged',
      AnnunciatorState.activeAcknowledged => 'active, acknowledged',
      AnnunciatorState.clearedUnacknowledged => 'cleared, unacknowledged',
    };
    return Semantics(
      container: true,
      label: window.legend,
      value: stateText,
      button: onPressed != null,
      child: Pressable(
        onActivate: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) => Flasher(
          active: window.state.flashes,
          halfPeriod: window.state == AnnunciatorState.clearedUnacknowledged
              ? t.slowFlash
              : t.fastFlash,
          builder: (BuildContext context, bool phase) {
            final bool lit = window.state.isLit && phase;
            final Color bg = lit
                ? Color.lerp(c, const Color(0xFFFFFFFF), 0.08)!
                : Color.lerp(t.panelRaised, c, 0.06)!;
            return FocusRing(
              focused: states.contains(WidgetState.focused),
              child: Container(
                height: height,
                margin: const EdgeInsets.all(1.5),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.1,
                    colors: <Color>[
                      Color.lerp(
                        bg,
                        const Color(0xFFFFFFFF),
                        lit ? 0.25 : 0.04,
                      )!,
                      bg,
                    ],
                  ),
                  border: Border.all(color: Color.lerp(t.edgeDark, bg, 0.3)!),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    window.legend.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelStyle.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.6,
                      color: lit ? t.onColor(bg) : t.inkMuted,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
