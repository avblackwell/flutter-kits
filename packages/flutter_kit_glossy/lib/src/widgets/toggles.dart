import 'package:flutter/widgets.dart';

import '../painting/brushed_metal_painter.dart';
import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';

/// A recessed, inner-shadowed well used behind unchecked toggles, tracks
/// and fields.
class GlossyWell extends StatelessWidget {
  /// Creates a well.
  const GlossyWell({super.key, required this.borderRadius, this.child});

  /// Shape of the well.
  final BorderRadius borderRadius;

  /// Content inside the well.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: theme.border),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(theme.surfaceSunken, theme.border, 0.35)!,
            theme.surfaceSunken,
            theme.surfaceSunken,
          ],
          stops: const <double>[0, 0.35, 1],
        ),
      ),
      child: child,
    );
  }
}

/// A gel check box with an optional label.
///
/// When [tristate] is true, [value] may be null for the mixed state.
class GlossyCheckbox extends StatelessWidget {
  /// Creates a check box.
  const GlossyCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
    this.focusNode,
  }) : assert(tristate || value != null);

  /// Whether the box is checked; null is the mixed state.
  final bool? value;

  /// Called with the next value; null disables the box.
  final ValueChanged<bool?>? onChanged;

  /// Optional text label, which is also tappable.
  final String? label;

  /// Whether the box cycles through a mixed state.
  final bool tristate;

  /// Optional focus node.
  final FocusNode? focusNode;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = BorderRadius.circular(theme.radius * 0.45);
    final checked = value ?? false;
    return Semantics(
      checked: value ?? false,
      mixed: tristate && value == null,
      enabled: onChanged != null,
      label: label,
      container: true,
      child: GlossyPressable(
        onPressed: onChanged == null ? null : () => onChanged!(_next),
        focusNode: focusNode,
        builder: (context, states) {
          final on = value != false;
          final box = SizedBox.square(
            dimension: 20,
            child: GlossyFocusGlow(
              visible: states.contains(WidgetState.focused),
              color: theme.focusRing,
              borderRadius: radius,
              child: AnimatedSwitcher(
                duration: theme.animationDuration,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: <Widget>[...previous, ?current],
                ),
                child: on
                    ? GelSurface(
                        key: const ValueKey<bool>(true),
                        color: theme.accent,
                        borderRadius: radius,
                        glossStrength: theme.glossStrength,
                        pressed: states.contains(WidgetState.pressed),
                        child: CustomPaint(
                          painter: checked
                              ? CheckGlyphPainter(color: theme.onAccent)
                              : _MixedPainter(theme.onAccent),
                        ),
                      )
                    : GlossyWell(
                        key: const ValueKey<bool>(false),
                        borderRadius: radius,
                      ),
              ),
            ),
          );
          return _Labeled(
            disabled: states.contains(WidgetState.disabled),
            label: label,
            control: box,
          );
        },
      ),
    );
  }
}

class _MixedPainter extends CustomPainter {
  _MixedPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(size.width * 0.28, size.height / 2),
      Offset(size.width * 0.72, size.height / 2),
      Paint()
        ..color = color
        ..strokeWidth = size.height * 0.14
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MixedPainter oldDelegate) => oldDelegate.color != color;
}

/// Lays out a control with an optional trailing label and fades it when
/// disabled.
class _Labeled extends StatelessWidget {
  const _Labeled({
    required this.disabled,
    required this.label,
    required this.control,
  });

  final bool disabled;
  final String? label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return Opacity(
      opacity: disabled ? theme.disabledOpacity : 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          control,
          if (label != null) ...<Widget>[
            const SizedBox(width: 8),
            Flexible(child: Text(label!, style: theme.labelStyle)),
          ],
        ],
      ),
    );
  }
}

/// Holds the selected value for a set of [GlossyRadio] buttons below it.
///
/// Following the current Flutter pattern, the group owns `groupValue` and
/// `onChanged` instead of every radio repeating them.
class GlossyRadioGroup<T> extends InheritedWidget {
  /// Creates a radio group.
  const GlossyRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required super.child,
  });

  /// The currently selected value.
  final T? groupValue;

  /// Called when a radio is chosen; null disables the group.
  final ValueChanged<T>? onChanged;

  /// The nearest group of type [T], or null.
  static GlossyRadioGroup<T>? maybeOf<T>(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlossyRadioGroup<T>>();

  @override
  bool updateShouldNotify(GlossyRadioGroup<T> oldWidget) =>
      groupValue != oldWidget.groupValue || onChanged != oldWidget.onChanged;
}

/// A round gel radio button. Place it under a [GlossyRadioGroup] of the same
/// type.
class GlossyRadio<T> extends StatelessWidget {
  /// Creates a radio button for [value].
  const GlossyRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
  });

  /// The value this radio selects.
  final T value;

  /// Optional text label.
  final String? label;

  /// Whether this radio can be chosen.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final group = GlossyRadioGroup.maybeOf<T>(context);
    assert(group != null, 'GlossyRadio<$T> needs a GlossyRadioGroup<$T>.');
    final theme = GlossyTheme.of(context);
    final selected = group?.groupValue == value;
    final onChanged = enabled ? group?.onChanged : null;
    const size = 20.0;
    final radius = BorderRadius.circular(size / 2);
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onChanged != null,
      label: label,
      container: true,
      child: GlossyPressable(
        onPressed: onChanged == null ? null : () => onChanged(value),
        selected: selected,
        builder: (context, states) {
          final dot = SizedBox.square(
            dimension: size,
            child: GlossyFocusGlow(
              visible: states.contains(WidgetState.focused),
              color: theme.focusRing,
              borderRadius: radius,
              child: selected
                  ? GelSurface(
                      color: theme.accent,
                      borderRadius: radius,
                      glossStrength: theme.glossStrength,
                      child: Center(
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.onAccent,
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x55000000),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : GlossyWell(borderRadius: radius),
            ),
          );
          return _Labeled(
            disabled: states.contains(WidgetState.disabled),
            label: label,
            control: dot,
          );
        },
      ),
    );
  }
}

/// A pill-shaped on/off switch with a sliding gel thumb.
class GlossySwitch extends StatelessWidget {
  /// Creates a switch.
  const GlossySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional text label.
  final String? label;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    const width = 50.0;
    const height = 26.0;
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: label,
      container: true,
      child: GlossyPressable(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        focusNode: focusNode,
        builder: (context, states) {
          final track = GlossyFocusGlow(
            visible: states.contains(WidgetState.focused),
            color: theme.focusRing,
            borderRadius: radius,
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(child: GlossyWell(borderRadius: radius)),
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: value ? 1 : 0,
                      duration: theme.animationDuration,
                      child: GelSurface(
                        color: theme.accent,
                        borderRadius: radius,
                        glossStrength: theme.glossStrength * 0.6,
                      ),
                    ),
                  ),
                  AnimatedAlign(
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    duration: theme.animationDuration,
                    curve: Curves.easeOutBack,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: SizedBox.square(
                        dimension: height - 4,
                        child: GelSurface(
                          color: theme.metalLight,
                          borderRadius: BorderRadius.circular(height),
                          glossStrength: 1,
                          pressed: states.contains(WidgetState.pressed),
                          shadowColor: theme.shadow,
                          shadowBlur: 3,
                          outlineColor: theme.border,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          return _Labeled(
            disabled: states.contains(WidgetState.disabled),
            label: label,
            control: track,
          );
        },
      ),
    );
  }
}
