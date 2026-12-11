import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A square check box with an optional [label]. Tapping the label toggles it.
///
/// When [tristate] is true, [value] may be null, which draws a dash and
/// reports a "mixed" state to accessibility services.
class MonoCheckbox extends StatefulWidget {
  /// Creates a check box.
  const MonoCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         tristate || value != null,
         'value may only be null when tristate is true',
       );

  /// Checked (true), unchecked (false) or mixed (null, tristate only).
  final bool? value;

  /// Called with the next value. Null disables the control.
  final ValueChanged<bool?>? onChanged;

  /// Optional label shown to the right.
  final Widget? label;

  /// Whether the box cycles through a mixed state.
  final bool tristate;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<MonoCheckbox> createState() => _MonoCheckboxState();
}

class _MonoCheckboxState extends State<MonoCheckbox> {
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onChanged != null;

  void _toggle() {
    final bool? next = switch (widget.value) {
      false => true,
      true => widget.tristate ? null : false,
      null => false,
    };
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final Widget box = CustomPaint(
      size: Size.square(theme.controlSize),
      painter: _CheckPainter(
        theme: theme,
        value: widget.value,
        pressed: _pressed,
      ),
    );
    return Semantics(
      container: true,
      checked: widget.value ?? false,
      mixed: widget.tristate && widget.value == null,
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
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: _enabled ? _toggle : null,
          child: MonoDisabledMask(
            enabled: _enabled,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.label == null)
                  MonoFocusRing(focused: _focused, child: box)
                else ...<Widget>[
                  box,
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

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.theme,
    required this.value,
    required this.pressed,
  });

  final MonoThemeData theme;
  final bool? value;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double px = theme.pixel;
    MonoPainting.fill(canvas, r, theme.paper);
    MonoPainting.frame(canvas, r, theme.ink, theme.stroke * (pressed ? 2 : 1));
    final Paint ink = Paint()
      ..color = theme.ink
      ..isAntiAlias = false;
    if (value == null) {
      final double inset = 3 * px;
      canvas.drawRect(
        Rect.fromLTRB(
          inset,
          r.center.dy - px,
          r.right - inset,
          r.center.dy + px,
        ),
        ink,
      );
    } else if (value!) {
      // A crisp X drawn as diagonal pixel steps.
      final int n = (size.width / px).floor();
      for (int i = 0; i < n; i++) {
        final double o = i * px;
        canvas
          ..drawRect(Rect.fromLTWH(o, o, px, px), ink)
          ..drawRect(Rect.fromLTWH(size.width - o - px, o, px, px), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.theme != theme || old.value != value || old.pressed != pressed;
}
