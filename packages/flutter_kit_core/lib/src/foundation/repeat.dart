import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// A press target that fires [onStep] on press and then repeatedly while
/// it is held, like the arrows of a classic scrollbar or a spinner.
///
/// Not exported: used by the scrollbar, spinner and number field.
class KitRepeatPressable extends StatefulWidget {
  /// Creates a repeating press target.
  const KitRepeatPressable({
    super.key,
    required this.onStep,
    required this.builder,
  });

  /// Called on press and then on every repeat. Null disables the target.
  final VoidCallback? onStep;

  /// Builds the content for the current states (hovered, pressed, disabled).
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// How long the press is held before repeating starts.
  static const Duration delay = Duration(milliseconds: 400);

  /// The time between repeats.
  static const Duration interval = Duration(milliseconds: 60);

  @override
  State<KitRepeatPressable> createState() => _KitRepeatPressableState();
}

class _KitRepeatPressableState extends State<KitRepeatPressable> {
  Timer? _timer;
  bool _pressed = false;
  bool _hovered = false;

  void _start(PointerDownEvent event) {
    if (widget.onStep == null || event.buttons != kPrimaryButton) {
      return;
    }
    setState(() => _pressed = true);
    widget.onStep!();
    _timer = Timer(KitRepeatPressable.delay, () {
      _timer = Timer.periodic(KitRepeatPressable.interval, (_) {
        if (widget.onStep == null) {
          _stop();
        } else {
          widget.onStep!();
        }
      });
    });
  }

  void _stop([Object? _]) {
    _timer?.cancel();
    _timer = null;
    if (_pressed && mounted) {
      setState(() => _pressed = false);
    }
  }

  @override
  void didUpdateWidget(KitRepeatPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onStep == null) {
      _timer?.cancel();
      _timer = null;
      _pressed = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onStep != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _start,
        onPointerUp: _stop,
        onPointerCancel: _stop,
        child: widget.builder(context, <WidgetState>{
          if (!enabled) WidgetState.disabled,
          if (enabled && _hovered) WidgetState.hovered,
          if (enabled && _pressed) WidgetState.pressed,
        }),
      ),
    );
  }
}
