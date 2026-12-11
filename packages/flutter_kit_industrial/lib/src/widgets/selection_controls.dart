import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';
import 'lamps.dart';

/// A square checkbox whose check mark lights up like an indicator.
///
/// With [tristate], a null [value] shows a dash (mixed).
class IndustrialCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const IndustrialCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
  }) : assert(tristate || value != null);

  /// Checked, unchecked or (with [tristate]) null for mixed.
  final bool? value;

  /// Called with the next value. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Text beside the box; also the accessible label.
  final String? label;

  /// Whether null is a valid value.
  final bool tristate;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Semantics(
      container: true,
      checked: value ?? false,
      mixed: tristate && value == null,
      enabled: onChanged != null,
      label: label,
      child: Pressable(
        onActivate: onChanged == null ? null : () => onChanged!(_next),
        builder: (BuildContext context, Set<WidgetState> states) => Opacity(
          opacity: states.contains(WidgetState.disabled) ? 0.45 : 1,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FocusRing(
                    focused: states.contains(WidgetState.focused),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: bevelDecoration(t, raised: false),
                      child: value == false
                          ? null
                          : CustomPaint(
                              painter: _CheckPainter(
                                color: t.accent,
                                lit: true,
                                mixed: value == null,
                              ),
                            ),
                    ),
                  ),
                  if (label != null) ...<Widget>[
                    const SizedBox(width: 10),
                    Flexible(child: Text(label!, style: t.bodyStyle)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.color, required this.lit, required this.mixed});
  final Color color;
  final bool lit;
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.square;
    final Path path = mixed
        ? (Path()
            ..moveTo(size.width * 0.22, size.height * 0.5)
            ..lineTo(size.width * 0.78, size.height * 0.5))
        : (Path()
            ..moveTo(size.width * 0.2, size.height * 0.52)
            ..lineTo(size.width * 0.42, size.height * 0.74)
            ..lineTo(size.width * 0.8, size.height * 0.28));
    if (lit) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.color != color || old.lit != lit || old.mixed != mixed;
}

/// An option in an [IndustrialRadioGroup].
@immutable
class IndustrialRadioOption<T> {
  /// Creates an option.
  const IndustrialRadioOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value selected by this option.
  final T value;

  /// Option text and accessible label.
  final String label;

  /// Whether this single option can be selected.
  final bool enabled;
}

/// A group of mutually exclusive options, each drawn as a small pilot lamp
/// that lights when selected. Tab moves between options; Enter or Space
/// selects.
class IndustrialRadioGroup<T> extends StatelessWidget {
  /// Creates a radio group.
  const IndustrialRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.direction = Axis.vertical,
    this.spacing = 0,
  });

  /// The options.
  final List<IndustrialRadioOption<T>> options;

  /// The selected value, or null for none.
  final T? value;

  /// Called with the chosen value. Null disables the group.
  final ValueChanged<T>? onChanged;

  /// Layout direction.
  final Axis direction;

  /// Gap between options.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final List<Widget> children = <Widget>[
      for (final IndustrialRadioOption<T> o in options)
        _RadioItem(
          label: o.label,
          selected: o.value == value,
          onSelect: onChanged != null && o.enabled
              ? () => onChanged!(o.value)
              : null,
          theme: t,
        ),
    ];
    return FocusTraversalGroup(
      child: Flex(
        direction: direction,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: children,
      ),
    );
  }
}

class _RadioItem extends StatelessWidget {
  const _RadioItem({
    required this.label,
    required this.selected,
    required this.onSelect,
    required this.theme,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelect;
  final IndustrialThemeData theme;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = theme;
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onSelect != null,
      label: label,
      child: Pressable(
        onActivate: onSelect,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) => Opacity(
          opacity: states.contains(WidgetState.disabled) ? 0.45 : 1,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FocusRing(
                    focused: states.contains(WidgetState.focused),
                    shape: BoxShape.circle,
                    child: CustomPaint(
                      size: const Size.square(22),
                      painter: LampPainter(
                        theme: t,
                        color: t.accent,
                        on: selected,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(child: Text(label, style: t.bodyStyle)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
