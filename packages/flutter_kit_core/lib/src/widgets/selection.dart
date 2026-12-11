import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';

/// Lays out a small indicator in a full-size tap target, with an optional
/// label after it. The whole row is the tap target.
class _IndicatorRow extends StatelessWidget {
  const _IndicatorRow({
    required this.indicator,
    required this.indicatorWidth,
    this.label,
    this.enabled = true,
  });

  final Widget indicator;
  final double indicatorWidth;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final double target = metrics.minTapTarget;
    // The indicator sits in a box at least as big as the tap target so that
    // a bare checkbox is still easy to hit; the label sits right after it.
    final double box = indicatorWidth > target ? indicatorWidth : target;
    return SizedBox(
      height: target,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: label == null ? box : indicatorWidth,
            child: Center(child: indicator),
          ),
          if (label != null) ...<Widget>[
            SizedBox(width: metrics.spaceSm),
            Flexible(
              child: KitText(
                label!,
                color: enabled ? null : theme.colors.mutedForeground,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A checkbox, optionally with a [label] that is also tappable.
///
/// With [tristate], a null [value] shows the indeterminate state and taps
/// cycle false, true, null.
class KitCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const KitCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.tristate = false,
    this.error = false,
  }) : assert(tristate || value != null);

  /// Whether the box is checked. Null is indeterminate (needs [tristate]).
  final bool? value;

  /// Called with the new value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Optional visible label.
  final String? label;

  /// A label for screen readers when there is no visible [label].
  final String? semanticLabel;

  /// Whether null is a valid value.
  final bool tristate;

  /// Whether to show the error state.
  final bool error;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      checked: value ?? false,
      mixed: tristate && value == null,
      enabled: onChanged != null,
      label: label ?? semanticLabel,
      excludeSemantics: true,
      child: KitPressable(
        onPressed: onChanged == null ? null : () => onChanged!(_next),
        selected: value ?? true,
        builder: (BuildContext context, Set<WidgetState> states) =>
            _IndicatorRow(
              label: label,
              enabled: onChanged != null,
              indicatorWidth: metrics.indicatorSize,
              indicator: SizedBox.square(
                dimension: metrics.indicatorSize,
                child: KitSurface(
                  part: KitPart.checkbox,
                  states: <WidgetState>{
                    ...states,
                    if (error) WidgetState.error,
                  },
                  child: value == false
                      ? const SizedBox.expand()
                      : Center(
                          child: KitIcon(
                            value == null ? KitGlyph.minus : KitGlyph.check,
                            size: metrics.indicatorSize - 4,
                          ),
                        ),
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
      ..add(DiagnosticsProperty<bool?>('value', value))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// Holds a set of [KitRadio]s and tracks which one is chosen.
///
/// Arrow keys move between radios in the group.
class KitRadioGroup<T> extends StatelessWidget {
  /// Creates a radio group.
  const KitRadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
  });

  /// The chosen value, or null for none.
  final T? value;

  /// Called with the newly chosen value.
  final ValueChanged<T?> onChanged;

  /// The radios, laid out however you like.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RadioGroup<T>(groupValue: value, onChanged: onChanged, child: child);
}

/// One choice in a [KitRadioGroup].
class KitRadio<T> extends StatefulWidget {
  /// Creates a radio.
  const KitRadio({
    super.key,
    required this.value,
    this.label,
    this.semanticLabel,
    this.enabled = true,
  });

  /// The value this radio stands for.
  final T value;

  /// Optional visible label.
  final String? label;

  /// A label for screen readers when there is no visible [label].
  final String? semanticLabel;

  /// Whether the radio can be chosen.
  final bool enabled;

  @override
  State<KitRadio<T>> createState() => _KitRadioState<T>();
}

class _KitRadioState<T> extends State<KitRadio<T>> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'KitRadio');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    return Semantics(
      label: widget.label ?? widget.semanticLabel,
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> states) => states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
        ),
        toggleable: false,
        focusNode: _focusNode,
        autofocus: false,
        groupRegistry: registry,
        enabled: enabled,
        builder: (BuildContext context, ToggleableStateMixin state) =>
            _IndicatorRow(
              label: widget.label,
              enabled: enabled,
              indicatorWidth: metrics.indicatorSize,
              indicator: SizedBox.square(
                dimension: metrics.indicatorSize,
                child: KitSurface(
                  part: KitPart.radio,
                  states: state.states,
                  child: state.value ?? false
                      ? Center(
                          child: SizedBox.square(
                            dimension: metrics.indicatorSize / 2,
                            child: const _RadioDot(),
                          ),
                        )
                      : const SizedBox.expand(),
                ),
              ),
            ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot();

  @override
  Widget build(BuildContext context) {
    final KitThemeData theme = KitTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: IconTheme.of(context).color,
        shape: theme.skin.shape(theme, KitPart.radio),
      ),
    );
  }
}

/// An on/off switch, optionally with a [label] that is also tappable.
class KitSwitch extends StatelessWidget {
  /// Creates a switch.
  const KitSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional visible label.
  final String? label;

  /// A label for screen readers when there is no visible [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final KitMotion motion = theme.motion.resolve(context);
    final Size track = metrics.switchTrackSize;
    final double thumb = metrics.switchThumbSize;
    final double inset = (track.height - thumb) / 2;
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: label ?? semanticLabel,
      excludeSemantics: true,
      child: KitPressable(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        selected: value,
        builder: (BuildContext context, Set<WidgetState> states) =>
            _IndicatorRow(
              label: label,
              enabled: onChanged != null,
              indicatorWidth: track.width,
              indicator: SizedBox.fromSize(
                size: track,
                child: KitSurface(
                  part: KitPart.switchTrack,
                  states: states,
                  child: Stack(
                    children: <Widget>[
                      AnimatedPositionedDirectional(
                        duration: motion.normal,
                        curve: motion.curve,
                        top: inset,
                        start: value ? track.width - thumb - inset : inset,
                        width: thumb,
                        height: thumb,
                        child: KitSurface(
                          part: KitPart.switchThumb,
                          states: states.difference(<WidgetState>{
                            WidgetState.focused,
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'on'));
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.direction);
  final int direction;
}

/// A slider for picking a number in a range.
///
/// Drag or tap the track, or use the arrow keys when focused.
class KitSlider extends StatefulWidget {
  /// Creates a slider.
  const KitSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
  }) : assert(min < max),
       assert(value >= min && value <= max);

  /// The current value, between [min] and [max].
  final double value;

  /// Called with the new value while dragging. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Snap to this many equal steps, or null for continuous values.
  final int? divisions;

  /// What the slider controls, for screen readers.
  final String? semanticLabel;

  @override
  State<KitSlider> createState() => _KitSliderState();
}

class _KitSliderState extends State<KitSlider> {
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _t => (widget.value - widget.min) / (widget.max - widget.min);

  double _snap(double t) {
    final double clamped = t.clamp(0.0, 1.0);
    final int? divisions = widget.divisions;
    return divisions == null
        ? clamped
        : (clamped * divisions).round() / divisions;
  }

  void _emit(double t) {
    final double next = widget.min + _snap(t) * (widget.max - widget.min);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
  }

  void _fromPosition(double dx, double width, double thumb) {
    final double travel = width - thumb;
    if (travel <= 0) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double t = (dx - thumb / 2) / travel;
    _emit(rtl ? 1 - t : t);
  }

  double get _step => widget.divisions == null ? 0.05 : 1 / widget.divisions!;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final double thumb = metrics.sliderThumbSize;
    final double trackHeight = metrics.sliderTrackHeight;
    final Set<WidgetState> states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _hovered) WidgetState.hovered,
      if (_enabled && _dragging) WidgetState.pressed,
    };
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final String percent = '${(_t * 100).round()}%';
    String percentFor(double t) => '${(_snap(t) * 100).round()}%';
    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: percent,
      increasedValue: percentFor(_t + _step),
      decreasedValue: percentFor(_t - _step),
      onIncrease: _enabled ? () => _emit(_t + _step) : null,
      onDecrease: _enabled ? () => _emit(_t - _step) : null,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(
            rtl ? -1 : 1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(
            1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(
            rtl ? 1 : -1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const _StepIntent(-1),
        },
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent intent) =>
                _emit(_t + intent.direction * _step),
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final double travel = (width - thumb).clamp(0.0, double.infinity);
            final double thumbStart = rtl ? travel * (1 - _t) : travel * _t;
            final double rangeWidth = thumb / 2 + travel * _t;
            final double top = (metrics.minTapTarget - trackHeight) / 2;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _enabled
                  ? (TapDownDetails d) =>
                        _fromPosition(d.localPosition.dx, width, thumb)
                  : null,
              onHorizontalDragStart: _enabled
                  ? (DragStartDetails d) {
                      setState(() => _dragging = true);
                      _fromPosition(d.localPosition.dx, width, thumb);
                    }
                  : null,
              onHorizontalDragUpdate: _enabled
                  ? (DragUpdateDetails d) =>
                        _fromPosition(d.localPosition.dx, width, thumb)
                  : null,
              onHorizontalDragEnd: _enabled
                  ? (_) => setState(() => _dragging = false)
                  : null,
              onHorizontalDragCancel: _enabled
                  ? () => setState(() => _dragging = false)
                  : null,
              child: SizedBox(
                height: metrics.minTapTarget,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(
                      left: thumb / 2,
                      right: thumb / 2,
                      top: top,
                      height: trackHeight,
                      child: KitSurface(
                        part: KitPart.sliderTrack,
                        states: states,
                      ),
                    ),
                    PositionedDirectional(
                      start: 0,
                      width: rangeWidth,
                      top: top,
                      height: trackHeight,
                      child: KitSurface(
                        part: KitPart.sliderRange,
                        states: states,
                      ),
                    ),
                    Positioned(
                      left: thumbStart,
                      top: (metrics.minTapTarget - thumb) / 2,
                      width: thumb,
                      height: thumb,
                      child: KitSurface(
                        part: KitPart.sliderThumb,
                        states: <WidgetState>{
                          ...states,
                          if (_enabled && _focused) WidgetState.focused,
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A bar showing how far a task has got.
class KitProgress extends StatelessWidget {
  /// Creates a progress bar for [value], from 0 to 1.
  const KitProgress({super.key, required this.value, this.semanticLabel})
    : assert(value >= 0 && value <= 1);

  /// How much is done, from 0 to 1.
  final double value;

  /// What is in progress, for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    return Semantics(
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: SizedBox(
        height: metrics.progressHeight,
        child: KitSurface(
          part: KitPart.progressTrack,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value),
            duration: motion.normal,
            curve: motion.curve,
            builder: (BuildContext context, double t, _) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: t,
                heightFactor: 1,
                child: const KitSurface(part: KitPart.progressIndicator),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
  }
}
