import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';
import 'display.dart';
import 'input.dart';

// ------------------------------------------------------------ one-time code

/// A row of boxes for a one-time code, one character per box.
///
/// Typing, pasting and the platform's one-time-code autofill all work: a
/// single hidden text field drives the boxes.
class KitOtpInput extends StatefulWidget {
  /// Creates a one-time-code input.
  const KitOtpInput({
    super.key,
    this.length = 6,
    this.groupSize = 3,
    this.onChanged,
    this.onCompleted,
    this.controller,
    this.autofocus = false,
    this.semanticLabel = 'One-time code',
    this.digitsOnly = true,
  });

  /// How many characters the code has.
  final int length;

  /// Characters per visual group, with a dash between groups. 0 for none.
  final int groupSize;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called once all boxes are filled.
  final ValueChanged<String>? onCompleted;

  /// An optional controller. One is created if null.
  final TextEditingController? controller;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// What the field is for, for screen readers.
  final String semanticLabel;

  /// Whether only digits are accepted.
  final bool digitsOnly;

  @override
  State<KitOtpInput> createState() => _KitOtpInputState();
}

class _KitOtpInputState extends State<KitOtpInput> {
  TextEditingController? _owned;
  final FocusNode _focus = FocusNode(debugLabel: 'KitOtpInput');

  TextEditingController get _controller =>
      widget.controller ?? (_owned ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _controller.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _owned?.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final String text = _controller.text;
    final int active = math.min(text.length, widget.length - 1);
    final double slot = metrics.otpSlotSize;
    final List<Widget> boxes = <Widget>[];
    for (int i = 0; i < widget.length; i++) {
      if (widget.groupSize > 0 && i > 0 && i % widget.groupSize == 0) {
        boxes.add(
          SizedBox(
            width: metrics.spaceXl,
            child: KitIcon(
              KitGlyph.minus,
              size: metrics.iconSize(KitControlSize.md),
              color: theme.colors.mutedForeground,
            ),
          ),
        );
      }
      boxes.add(
        SizedBox.square(
          dimension: slot,
          child: KitSurface(
            part: KitPart.input,
            states: <WidgetState>{
              if (_focus.hasFocus && i == active) WidgetState.focused,
            },
            textSize: KitTextSize.lg,
            weight: KitFontWeight.medium,
            child: Center(child: Text(i < text.length ? text[i] : '')),
          ),
        ),
      );
    }
    final TextStyle hidden = theme.typography.style(
      metrics,
      KitTextSize.sm,
      color: const Color(0x00000000),
    );
    return Semantics(
      label: widget.semanticLabel,
      value: text,
      textField: true,
      child: GestureDetector(
        onTap: _focus.requestFocus,
        child: Stack(
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.spaceXs,
              children: boxes,
            ),
            Positioned.fill(
              child: ExcludeSemantics(
                child: EditableText(
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  style: hidden,
                  cursorColor: const Color(0x00000000),
                  backgroundCursorColor: const Color(0x00000000),
                  showCursor: false,
                  enableInteractiveSelection: false,
                  keyboardType: widget.digitsOnly
                      ? TextInputType.number
                      : TextInputType.text,
                  autofillHints: const <String>[AutofillHints.oneTimeCode],
                  inputFormatters: <TextInputFormatter>[
                    if (widget.digitsOnly)
                      FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  onChanged: (String v) {
                    widget.onChanged?.call(v);
                    if (v.length == widget.length) {
                      widget.onCompleted?.call(v);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ toggle group

/// One option in a [KitToggleGroup].
@immutable
class KitToggleGroupItem<T> {
  /// Creates an option.
  const KitToggleGroupItem({
    required this.value,
    required this.child,
    this.semanticLabel,
  });

  /// The value this option stands for.
  final T value;

  /// The content, usually a [KitIcon] or a short label.
  final Widget child;

  /// A label for screen readers, needed when [child] is only an icon.
  final String? semanticLabel;
}

/// A row of toggles where one (or, with [multiple], several) can be on.
class KitToggleGroup<T> extends StatelessWidget {
  /// Creates a toggle group.
  const KitToggleGroup({
    super.key,
    required this.values,
    required this.onChanged,
    required this.items,
    this.multiple = false,
    this.size = KitControlSize.md,
  });

  /// The values that are on.
  final Set<T> values;

  /// Called with the new set of values. Null disables the group.
  final ValueChanged<Set<T>>? onChanged;

  /// The options.
  final List<KitToggleGroupItem<T>> items;

  /// Whether several options can be on at once.
  final bool multiple;

  /// The size of each toggle.
  final KitControlSize size;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spaceXs,
        children: <Widget>[
          for (final KitToggleGroupItem<T> item in items)
            KitToggle(
              value: values.contains(item.value),
              size: size,
              semanticLabel: item.semanticLabel,
              onChanged: onChanged == null
                  ? null
                  : (bool on) => onChanged!(
                      on
                          ? (multiple
                                ? <T>{...values, item.value}
                                : <T>{item.value})
                          : (Set<T>.of(values)..remove(item.value)),
                    ),
              child: item.child,
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- form

/// A labeled [KitInput] that takes part in a [Form]: it validates, shows its
/// error under the field, and saves.
///
/// Wrap fields in Flutter's own [Form] and call `validate()` on its state.
class KitTextFormField extends FormField<String> {
  /// Creates a form field.
  KitTextFormField({
    super.key,
    required String label,
    String? helper,
    String? placeholder,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    bool obscureText = false,
    TextInputType? keyboardType,
    int lines = 1,
  }) : super(
         initialValue: controller?.text ?? '',
         builder: (FormFieldState<String> state) => KitLabel(
           label,
           helper: helper,
           error: state.errorText,
           child: lines > 1
               ? KitInput.multiline(
                   controller: controller,
                   placeholder: placeholder,
                   lines: lines,
                   error: state.hasError,
                   onChanged: (String v) {
                     state.didChange(v);
                     onChanged?.call(v);
                   },
                 )
               : KitInput(
                   controller: controller,
                   placeholder: placeholder,
                   obscureText: obscureText,
                   keyboardType: keyboardType,
                   error: state.hasError,
                   onChanged: (String v) {
                     state.didChange(v);
                     onChanged?.call(v);
                   },
                 ),
         ),
       );
}

// --------------------------------------------------------------- resizable

class _ResizeIntent extends Intent {
  const _ResizeIntent(this.delta);
  final double delta;
}

/// Panels side by side (or stacked) with draggable dividers between them.
///
/// Give it a bounded size. Dividers are [KitMetrics.resizeHandleThickness]
/// thick and can also be moved with the arrow keys.
class KitResizablePanels extends StatefulWidget {
  /// Creates resizable panels.
  const KitResizablePanels({
    super.key,
    required this.children,
    this.axis = Axis.horizontal,
    this.initialFractions,
    this.minFraction = 0.1,
    this.withHandle = false,
    this.onChanged,
  });

  /// The panels.
  final List<Widget> children;

  /// The direction the panels are laid out in.
  final Axis axis;

  /// The starting share of each panel, summing to 1. Defaults to equal.
  final List<double>? initialFractions;

  /// The smallest share a panel can be dragged to.
  final double minFraction;

  /// Whether to show a grip on each divider.
  final bool withHandle;

  /// Called with the panel shares after each change.
  final ValueChanged<List<double>>? onChanged;

  @override
  State<KitResizablePanels> createState() => _KitResizablePanelsState();
}

class _KitResizablePanelsState extends State<KitResizablePanels> {
  late List<double> _fractions =
      widget.initialFractions ??
      List<double>.filled(widget.children.length, 1 / widget.children.length);

  void _move(int i, double delta) {
    final double total = _fractions[i] + _fractions[i + 1];
    final double a = (_fractions[i] + delta).clamp(
      widget.minFraction,
      total - widget.minFraction,
    );
    setState(() {
      _fractions = List<double>.of(_fractions)
        ..[i] = a
        ..[i + 1] = total - a;
    });
    widget.onChanged?.call(List<double>.unmodifiable(_fractions));
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool horizontal = widget.axis == Axis.horizontal;
    final double handle = metrics.resizeHandleThickness;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double extent =
            (horizontal ? constraints.maxWidth : constraints.maxHeight) -
            handle * (widget.children.length - 1);
        final List<Widget> children = <Widget>[];
        for (int i = 0; i < widget.children.length; i++) {
          if (i > 0) {
            children.add(
              _ResizeHandle(
                axis: widget.axis,
                withHandle: widget.withHandle,
                onDrag: (double px) => _move(i - 1, px / extent),
                onStep: (double step) => _move(i - 1, step),
              ),
            );
          }
          children.add(
            SizedBox(
              width: horizontal ? extent * _fractions[i] : null,
              height: horizontal ? null : extent * _fractions[i],
              child: widget.children[i],
            ),
          );
        }
        return Flex(
          direction: widget.axis,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      },
    );
  }
}

class _ResizeHandle extends StatefulWidget {
  const _ResizeHandle({
    required this.axis,
    required this.withHandle,
    required this.onDrag,
    required this.onStep,
  });

  final Axis axis;
  final bool withHandle;
  final ValueChanged<double> onDrag;
  final ValueChanged<double> onStep;

  @override
  State<_ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<_ResizeHandle> {
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool horizontal = widget.axis == Axis.horizontal;
    final LogicalKeyboardKey less = horizontal
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowUp;
    final LogicalKeyboardKey more = horizontal
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowDown;
    return Semantics(
      label: 'Resize',
      hint: horizontal ? 'Use left and right arrows' : 'Use up and down arrows',
      child: FocusableActionDetector(
        mouseCursor: horizontal
            ? SystemMouseCursors.resizeColumn
            : SystemMouseCursors.resizeRow,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        shortcuts: <ShortcutActivator, Intent>{
          SingleActivator(less): const _ResizeIntent(-0.02),
          SingleActivator(more): const _ResizeIntent(0.02),
        },
        actions: <Type, Action<Intent>>{
          _ResizeIntent: CallbackAction<_ResizeIntent>(
            onInvoke: (_ResizeIntent i) => widget.onStep(i.delta),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: horizontal
              ? (_) => setState(() => _dragging = true)
              : null,
          onHorizontalDragUpdate: horizontal
              ? (DragUpdateDetails d) => widget.onDrag(
                  Directionality.of(context) == TextDirection.rtl
                      ? -d.delta.dx
                      : d.delta.dx,
                )
              : null,
          onHorizontalDragEnd: horizontal
              ? (_) => setState(() => _dragging = false)
              : null,
          onVerticalDragStart: horizontal
              ? null
              : (_) => setState(() => _dragging = true),
          onVerticalDragUpdate: horizontal
              ? null
              : (DragUpdateDetails d) => widget.onDrag(d.delta.dy),
          onVerticalDragEnd: horizontal
              ? null
              : (_) => setState(() => _dragging = false),
          child: SizedBox(
            width: horizontal ? metrics.resizeHandleThickness : null,
            height: horizontal ? null : metrics.resizeHandleThickness,
            child: KitSurface(
              part: KitPart.resizeHandle,
              states: <WidgetState>{
                if (_hovered) WidgetState.hovered,
                if (_dragging) WidgetState.pressed,
                if (_focused) WidgetState.focused,
              },
              child: widget.withHandle
                  ? Center(
                      child: RotatedBox(
                        quarterTurns: horizontal ? 0 : 1,
                        child: KitIcon(
                          KitGlyph.grip,
                          size: metrics.iconSize(KitControlSize.sm),
                        ),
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

// ------------------------------------------------------------- scroll area

/// A scrolling region with a scrollbar painted by the kit.
///
/// The scrollbar always reserves [KitMetrics.scrollbarThickness] of space,
/// whether or not the content overflows, so the content's width (or height)
/// never changes as it grows.
class KitScrollArea extends StatefulWidget {
  /// Creates a scroll area.
  const KitScrollArea({
    super.key,
    required this.child,
    this.axis = Axis.vertical,
    this.controller,
    this.padding,
  });

  /// The content.
  final Widget child;

  /// The scroll direction.
  final Axis axis;

  /// An optional controller. One is created if null.
  final ScrollController? controller;

  /// Padding around [child], inside the scrolling region.
  final EdgeInsetsGeometry? padding;

  @override
  State<KitScrollArea> createState() => _KitScrollAreaState();
}

class _KitScrollAreaState extends State<KitScrollArea> {
  ScrollController? _owned;
  bool _hovered = false;
  bool _dragging = false;

  ScrollController get _controller =>
      widget.controller ?? (_owned ??= ScrollController());

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool vertical = widget.axis == Axis.vertical;
    final double thickness = metrics.scrollbarThickness;
    final Widget scroller = NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        setState(() {});
        return false;
      },
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: widget.axis,
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
    final Widget bar = SizedBox(
      width: vertical ? thickness : null,
      height: vertical ? null : thickness,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double track = vertical
              ? constraints.maxHeight
              : constraints.maxWidth;
          return ListenableBuilder(
            listenable: _controller,
            builder: (BuildContext context, _) {
              final ScrollPosition? p = _controller.hasClients
                  ? _controller.position
                  : null;
              final bool scrollable =
                  p != null && p.hasContentDimensions && p.maxScrollExtent > 0;
              double thumb = track;
              double offset = 0;
              if (scrollable) {
                final double content = p.maxScrollExtent + p.viewportDimension;
                thumb = math.max(
                  metrics.scrollbarMinThumb,
                  track * p.viewportDimension / content,
                );
                offset =
                    (track - thumb) *
                    (p.pixels / p.maxScrollExtent).clamp(0.0, 1.0);
              }
              return MouseRegion(
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: scrollable
                      ? (TapDownDetails d) {
                          final double at = vertical
                              ? d.localPosition.dy
                              : d.localPosition.dx;
                          final double page = p.viewportDimension * 0.9;
                          _controller.jumpTo(
                            (p.pixels + (at < offset ? -page : page)).clamp(
                              0.0,
                              p.maxScrollExtent,
                            ),
                          );
                        }
                      : null,
                  child: Stack(
                    children: <Widget>[
                      const Positioned.fill(
                        child: KitSurface(part: KitPart.scrollbarTrack),
                      ),
                      if (scrollable)
                        Positioned(
                          top: vertical ? offset : 0,
                          left: vertical ? 0 : offset,
                          width: vertical ? thickness : thumb,
                          height: vertical ? thumb : thickness,
                          child: GestureDetector(
                            onVerticalDragStart: vertical
                                ? (_) => setState(() => _dragging = true)
                                : null,
                            onVerticalDragUpdate: vertical
                                ? (DragUpdateDetails d) =>
                                      _drag(d.delta.dy, track, thumb)
                                : null,
                            onVerticalDragEnd: vertical
                                ? (_) => setState(() => _dragging = false)
                                : null,
                            onHorizontalDragStart: vertical
                                ? null
                                : (_) => setState(() => _dragging = true),
                            onHorizontalDragUpdate: vertical
                                ? null
                                : (DragUpdateDetails d) =>
                                      _drag(d.delta.dx, track, thumb),
                            onHorizontalDragEnd: vertical
                                ? null
                                : (_) => setState(() => _dragging = false),
                            child: KitSurface(
                              part: KitPart.scrollbarThumb,
                              states: <WidgetState>{
                                if (_hovered) WidgetState.hovered,
                                if (_dragging) WidgetState.pressed,
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
    return Flex(
      direction: vertical ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: scroller),
        ExcludeSemantics(child: bar),
      ],
    );
  }

  void _drag(double delta, double track, double thumb) {
    final ScrollPosition p = _controller.position;
    final double travel = track - thumb;
    if (travel <= 0) {
      return;
    }
    _controller.jumpTo(
      (p.pixels + delta * p.maxScrollExtent / travel).clamp(
        0.0,
        p.maxScrollExtent,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', widget.axis));
  }
}
