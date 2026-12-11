import 'package:flutter/widgets.dart';

/// Rebuilds [builder] with an on/off phase at [halfPeriod] while [active].
///
/// When the platform asks for reduced motion, the phase stays on (steady)
/// so information is never hidden. Not exported; internal to the package.
class Flasher extends StatefulWidget {
  /// Creates a flasher.
  const Flasher({
    super.key,
    required this.active,
    required this.halfPeriod,
    required this.builder,
  });

  /// Whether to flash. When false, the phase is always on.
  final bool active;

  /// Time spent in each phase.
  final Duration halfPeriod;

  /// Builds the child for the current phase.
  final Widget Function(BuildContext context, bool phaseOn) builder;

  @override
  State<Flasher> createState() => _FlasherState();
}

class _FlasherState extends State<Flasher> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.halfPeriod * 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Flasher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.halfPeriod != widget.halfPeriod) {
      _controller.duration = widget.halfPeriod * 2;
    }
    _sync();
  }

  bool get _shouldRun =>
      widget.active && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  void _sync() {
    if (_shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!_shouldRun && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldRun) return widget.builder(context, true);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) =>
          widget.builder(context, _controller.value < 0.5),
    );
  }
}
