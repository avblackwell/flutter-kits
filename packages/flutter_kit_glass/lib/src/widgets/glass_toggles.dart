import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A border for small controls in their off state, so they stay visible on
/// pale glass where a white-on-white outline would disappear.
Color _offBorder(GlassThemeData theme) => Color.alphaBlend(
  theme.foregroundColor.withValues(alpha: 0.18),
  theme.borderColor,
);

/// Lays out a control next to an optional tappable [label], merging their
/// semantics so screen readers announce them as one item.
class _Labeled extends StatelessWidget {
  const _Labeled({required this.control, this.label, this.onLabelTap});

  final Widget control;
  final Widget? label;
  final VoidCallback? onLabelTap;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return control;
    }
    final GlassThemeData theme = GlassTheme.of(context);
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          control,
          const SizedBox(width: 10),
          Flexible(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onLabelTap,
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(
                  color: onLabelTap == null
                      ? theme.secondaryForegroundColor
                      : theme.foregroundColor,
                ),
                child: label!,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A glass checkbox with an optional [label].
///
/// When [tristate] is true, [value] may be null, which shows a dash and
/// cycles false → true → null → false.
class GlassCheckbox extends StatelessWidget {
  /// Creates a glass checkbox.
  const GlassCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether the box is checked. Null means mixed, and needs [tristate].
  final bool? value;

  /// Called with the new value when toggled. Disabled when null.
  final ValueChanged<bool?>? onChanged;

  /// Whether the checkbox has a third, mixed state.
  final bool tristate;

  /// An optional label shown after the box. Tapping it toggles the box.
  final Widget? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether the checkbox focuses itself when first shown.
  final bool autofocus;

  void _toggle() {
    final bool? next = switch (value) {
      false => true,
      true => tristate ? null : false,
      null => false,
    };
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = GlassTheme.motionOf(context);
    final VoidCallback? onTap = onChanged == null ? null : _toggle;
    final BorderRadius radius = BorderRadius.circular(theme.radiusSmall * 0.7);
    final bool on = value ?? true;

    final Widget box = MergeSemantics(
      child: Semantics(
        checked: value ?? false,
        mixed: tristate && value == null,
        enabled: onChanged != null,
        child: GlassInteractionBuilder(
          onTap: onTap,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (BuildContext context, Set<WidgetState> states) {
            final Color fill = on
                ? theme.accentColor.withValues(alpha: 0.85)
                : theme.surfaceColor;
            return GlassFocusRing(
              visible: states.contains(WidgetState.focused),
              borderRadius: radius,
              child: AnimatedOpacity(
                opacity: glassOpacityFor(states),
                duration: motion,
                child: SizedBox.square(
                  dimension: 24,
                  child: GlassSurface(
                    borderRadius: radius,
                    tint: glassStateTint(theme, fill, states),
                    borderColor: on ? null : _offBorder(theme),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: on ? 1 : 0),
                      duration: motion,
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double t, _) {
                        return CustomPaint(
                          painter: _CheckPainter(
                            progress: t,
                            mixed: value == null,
                            color: theme.onAccentColor,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return _Labeled(control: box, label: label, onLabelTap: onTap);
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.progress,
    required this.mixed,
    required this.color,
  });

  final double progress;
  final bool mixed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double w = size.width;
    if (mixed) {
      final double half = w * 0.25 * progress;
      canvas.drawLine(
        Offset(w / 2 - half, w / 2),
        Offset(w / 2 + half, w / 2),
        paint,
      );
      return;
    }
    // Draw the check as a single stroke that grows with progress.
    final Path full = Path()
      ..moveTo(w * 0.26, w * 0.52)
      ..lineTo(w * 0.43, w * 0.69)
      ..lineTo(w * 0.75, w * 0.33);
    for (final metric in full.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.mixed != mixed ||
      oldDelegate.color != color;
}

/// A glass radio button. Place several inside a [RadioGroup], which holds the
/// selected value and handles arrow-key navigation between them.
///
/// ```dart
/// RadioGroup<Size>(
///   groupValue: size,
///   onChanged: (Size? s) => setState(() => size = s!),
///   child: Column(children: <Widget>[
///     GlassRadio<Size>(value: Size.small, label: Text('Small')),
///     GlassRadio<Size>(value: Size.large, label: Text('Large')),
///   ]),
/// )
/// ```
class GlassRadio<T> extends StatefulWidget {
  /// Creates a glass radio button.
  const GlassRadio({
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

  /// An optional label shown after the radio. Tapping it selects the radio.
  final Widget? label;

  /// Whether the radio responds to input.
  final bool enabled;

  /// Whether tapping a selected radio clears the selection.
  final bool toggleable;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether the radio focuses itself when first shown.
  final bool autofocus;

  @override
  State<GlassRadio<T>> createState() => _GlassRadioState<T>();
}

class _GlassRadioState<T> extends State<GlassRadio<T>> {
  FocusNode? _ownedFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = GlassTheme.motionOf(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    assert(
      registry != null,
      'GlassRadio<$T> must be placed inside a RadioGroup<$T>.',
    );
    final BorderRadius radius = BorderRadius.circular(12);

    final Widget radio = RawRadio<T>(
      value: widget.value,
      groupRegistry: registry,
      enabled: widget.enabled,
      toggleable: widget.toggleable,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      mouseCursor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
      builder: (BuildContext context, ToggleableStateMixin state) {
        final bool selected = state.value ?? false;
        final Set<WidgetState> states = state.states;
        return GlassFocusRing(
          visible: states.contains(WidgetState.focused),
          borderRadius: radius,
          child: AnimatedOpacity(
            opacity: glassOpacityFor(states),
            duration: motion,
            child: SizedBox.square(
              dimension: 24,
              child: GlassSurface(
                borderRadius: radius,
                borderColor: selected ? null : _offBorder(theme),
                tint: glassStateTint(
                  theme,
                  selected
                      ? theme.accentColor.withValues(alpha: 0.85)
                      : theme.surfaceColor,
                  states,
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: motion,
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: theme.onAccentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    return _Labeled(
      control: radio,
      label: widget.label,
      onLabelTap: widget.enabled && registry != null
          ? () => registry.onChanged(widget.value)
          : null,
    );
  }
}

/// A glass on/off switch with an optional [label]. The thumb can be tapped
/// or dragged.
class GlassSwitch extends StatefulWidget {
  /// Creates a glass switch.
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when toggled. Disabled when null.
  final ValueChanged<bool>? onChanged;

  /// An optional label shown after the switch. Tapping it toggles the switch.
  final Widget? label;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether the switch focuses itself when first shown.
  final bool autofocus;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch> {
  static const double _width = 54;
  static const double _height = 32;
  static const double _thumb = 26;
  static const double _travel = _width - _thumb - 6;

  /// Thumb position from 0 (off) to 1 (on) while dragging, otherwise null.
  double? _dragPosition;

  void _toggle() => widget.onChanged?.call(!widget.value);

  void _onDragUpdate(DragUpdateDetails details) {
    final double delta =
        details.primaryDelta! /
        _travel *
        (Directionality.of(context) == TextDirection.rtl ? -1 : 1);
    setState(() {
      _dragPosition = ((_dragPosition ?? (widget.value ? 1 : 0)) + delta).clamp(
        0.0,
        1.0,
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final bool next = (_dragPosition ?? 0) >= 0.5;
    setState(() => _dragPosition = null);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = _dragPosition != null
        ? Duration.zero
        : GlassTheme.motionOf(context);
    final bool enabled = widget.onChanged != null;
    final double position = _dragPosition ?? (widget.value ? 1 : 0);
    final BorderRadius radius = BorderRadius.circular(_height / 2);

    final Widget control = MergeSemantics(
      child: Semantics(
        toggled: widget.value,
        enabled: enabled,
        child: GlassInteractionBuilder(
          onTap: enabled ? _toggle : null,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          builder: (BuildContext context, Set<WidgetState> states) {
            return GestureDetector(
              // Dragging is a pointer convenience; assistive tech toggles.
              excludeFromSemantics: true,
              onHorizontalDragUpdate: enabled ? _onDragUpdate : null,
              onHorizontalDragEnd: enabled ? _onDragEnd : null,
              child: GlassFocusRing(
                visible: states.contains(WidgetState.focused),
                borderRadius: radius,
                child: AnimatedOpacity(
                  opacity: glassOpacityFor(states),
                  duration: motion,
                  child: SizedBox(
                    width: _width,
                    height: _height,
                    child: GlassSurface(
                      borderRadius: radius,
                      borderColor: position < 0.5 ? _offBorder(theme) : null,
                      tint: glassStateTint(
                        theme,
                        Color.lerp(
                          theme.surfaceColor,
                          theme.accentColor.withValues(alpha: 0.8),
                          position,
                        )!,
                        states,
                      ),
                      child: AnimatedAlign(
                        alignment: AlignmentDirectional(
                          position * 2 - 1,
                          0,
                        ).resolve(Directionality.of(context)),
                        duration: motion,
                        curve: Curves.easeOutCubic,
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: AnimatedScale(
                            scale: states.contains(WidgetState.pressed)
                                ? 1.08
                                : 1,
                            duration: motion,
                            child: _Thumb(size: _thumb, theme: theme),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return _Labeled(
      control: control,
      label: widget.label,
      onLabelTap: enabled ? _toggle : null,
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.size, required this.theme});

  final double size;
  final GlassThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFFFFF), Color(0xFFE6EAF5)],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.shadowColor,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
