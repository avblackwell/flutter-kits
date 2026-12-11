import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A sliding on/off toggle: a square knob in a framed track that fills with
/// dither when on.
class MonoSwitch extends StatefulWidget {
  /// Creates a switch.
  const MonoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional label shown to the right.
  final Widget? label;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<MonoSwitch> createState() => _MonoSwitchState();
}

class _MonoSwitchState extends State<MonoSwitch> {
  bool _focused = false;

  bool get _enabled => widget.onChanged != null;

  void _toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double h = theme.controlSize + 2;
    final double w = h * 2;
    final Widget track = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: widget.value ? 1 : 0),
      duration: reduceMotion ? Duration.zero : theme.animationDuration,
      builder: (BuildContext context, double t, Widget? _) => CustomPaint(
        size: Size(w, h),
        painter: _SwitchPainter(theme: theme, t: t),
      ),
    );
    return Semantics(
      container: true,
      toggled: widget.value,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _toggle(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? _toggle : null,
          onHorizontalDragEnd: _enabled
              ? (DragEndDetails d) {
                  final double v = d.primaryVelocity ?? 0;
                  if ((v > 0 && !widget.value) || (v < 0 && widget.value)) {
                    _toggle();
                  }
                }
              : null,
          child: MonoDisabledMask(
            enabled: _enabled,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                MonoFocusRing(
                  focused: _focused && widget.label == null,
                  padding: const EdgeInsets.all(2),
                  child: track,
                ),
                if (widget.label != null) ...<Widget>[
                  const SizedBox(width: 4),
                  MonoFocusRing(
                    focused: _focused,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 1,
                    ),
                    child: widget.label!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  const _SwitchPainter({required this.theme, required this.t});

  final MonoThemeData theme;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double px = theme.pixel;
    final double knob = size.height;
    final double knobLeft = ((size.width - knob) * t / px).roundToDouble() * px;
    // Track: dithered on the "on" side of the knob, paper on the other.
    MonoPainting.fill(canvas, r, theme.paper);
    if (knobLeft > 0) {
      MonoPainting.fillPattern(
        canvas,
        Rect.fromLTWH(0, 0, knobLeft + knob / 2, size.height),
        MonoPattern.gray50,
        ink: theme.ink,
        paper: theme.paper,
        pixel: px,
      );
    }
    MonoPainting.frame(canvas, r, theme.ink, theme.stroke);
    final Rect k = Rect.fromLTWH(knobLeft, 0, knob, knob);
    MonoPainting.fill(canvas, k, theme.paper);
    MonoPainting.frame(canvas, k, theme.ink, theme.stroke);
    // Grip lines on the knob.
    for (int i = -1; i <= 1; i++) {
      final double x = (k.center.dx / px).floorToDouble() * px + i * 2 * px;
      MonoPainting.fill(
        canvas,
        Rect.fromLTWH(x, k.top + 4 * px, px, knob - 8 * px),
        theme.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter old) => old.theme != theme || old.t != t;
}
