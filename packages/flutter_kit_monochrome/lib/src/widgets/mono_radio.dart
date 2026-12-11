import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A round radio button with an optional [label].
///
/// Place radios under a [RadioGroup] from the widgets library, which owns the
/// selected value and provides arrow-key navigation between the radios:
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (Size? v) => setState(() => size = v!),
///   child: const Column(children: <Widget>[
///     MonoRadio<Size>(value: Size.small, label: Text('Small')),
///     MonoRadio<Size>(value: Size.large, label: Text('Large')),
///   ]),
/// )
/// ```
class MonoRadio<T> extends StatefulWidget {
  /// Creates a radio button.
  const MonoRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value this radio represents.
  final T value;

  /// Optional label to the right. Tapping it selects the radio.
  final Widget? label;

  /// Whether the radio responds to input.
  final bool enabled;

  /// Whether tapping a selected radio clears the group's value.
  final bool toggleable;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<MonoRadio<T>> createState() => _MonoRadioState<T>();
}

class _MonoRadioState<T> extends State<MonoRadio<T>> {
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'MonoRadio'));

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    assert(
      registry != null,
      'MonoRadio<$T> must be placed under a RadioGroup<$T>.',
    );
    final bool enabled = widget.enabled && registry != null;
    return RawRadio<T>(
      value: widget.value,
      groupRegistry: registry,
      enabled: enabled,
      toggleable: widget.toggleable,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      mouseCursor: WidgetStateProperty.resolveWith<MouseCursor>(
        (Set<WidgetState> s) => s.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
      builder: (BuildContext context, ToggleableStateMixin state) {
        final bool selected = state.value ?? false;
        final bool focused = state.states.contains(WidgetState.focused);
        final bool pressed = state.states.contains(WidgetState.pressed);
        final Widget dot = CustomPaint(
          size: Size.square(theme.controlSize),
          painter: _RadioPainter(
            theme: theme,
            selected: selected,
            pressed: pressed,
          ),
        );
        return MonoDisabledMask(
          enabled: enabled,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.label == null)
                MonoFocusRing(focused: focused, child: dot)
              else ...<Widget>[
                dot,
                const SizedBox(width: 4),
                MonoFocusRing(
                  focused: focused,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 1,
                  ),
                  child: widget.label!,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.theme,
    required this.selected,
    required this.pressed,
  });

  final MonoThemeData theme;
  final bool selected;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    MonoPainting.circle(canvas, r, theme.paper);
    MonoPainting.circle(
      canvas,
      r,
      theme.ink,
      strokeWidth: theme.stroke * (pressed ? 2 : 1),
    );
    if (selected) {
      MonoPainting.circle(canvas, r.deflate(size.width * 0.28), theme.ink);
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.theme != theme || old.selected != selected || old.pressed != pressed;
}
