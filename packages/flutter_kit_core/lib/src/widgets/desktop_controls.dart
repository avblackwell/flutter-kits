import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/commands.dart';
import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/repeat.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';
import 'input.dart';
import 'menu.dart';
import 'overlays.dart';

// ----------------------------------------------------------------- stepper

/// The up and down buttons on the trailing edge of a spinner or number
/// field, each half the field's height.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.onUp, required this.onDown});

  final VoidCallback? onUp;
  final VoidCallback? onDown;

  Widget _button(BuildContext context, KitGlyph glyph, VoidCallback? onStep) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Expanded(
      child: KitRepeatPressable(
        onStep: onStep,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.spinnerButton,
          states: states,
          child: Center(
            child: KitIcon(
              glyph,
              size: metrics.iconSize(KitControlSize.sm) - 4,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: KitMetricsScope.of(context).spinnerButtonWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _button(context, KitGlyph.chevronUp, onUp),
            _button(context, KitGlyph.chevronDown, onDown),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- spinner

/// A field that steps through [items] with its up and down buttons or the
/// arrow keys, such as months, sizes or any fixed list.
///
/// Up arrow (or the up button) moves to the next item, Down arrow to the
/// previous one; Page Up and Page Down move ten; Home and End jump to the
/// ends. Holding a button repeats. With [wrap], stepping past an end
/// continues from the other.
class KitSpinner<T> extends StatefulWidget {
  /// Creates a spinner showing [value].
  const KitSpinner({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.wrap = false,
    this.size = KitControlSize.md,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// The items to step through, in order.
  final List<T> items;

  /// The current item.
  final T value;

  /// Called with the new item. Null disables the spinner.
  final ValueChanged<T>? onChanged;

  /// The item's text. Defaults to `toString`.
  final String Function(T item)? label;

  /// Whether stepping past an end continues from the other.
  final bool wrap;

  /// The height.
  final KitControlSize size;

  /// What the spinner sets, for screen readers.
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<KitSpinner<T>> createState() => _KitSpinnerState<T>();
}

class _KitSpinnerState<T> extends State<KitSpinner<T>> {
  FocusNode? _owned;
  bool _focused = false;
  bool _hovered = false;

  FocusNode get _focus => widget.focusNode ?? (_owned ??= FocusNode());

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  String _text(T item) => widget.label?.call(item) ?? '$item';

  int get _index => math.max(0, widget.items.indexOf(widget.value));

  /// The index [delta] steps away, or null when that is past an end and the
  /// spinner does not wrap.
  int? _target(int delta) {
    final int n = widget.items.length;
    if (n == 0 || widget.onChanged == null) {
      return null;
    }
    final int to = _index + delta;
    if (widget.wrap) {
      return to % n;
    }
    final int clamped = to.clamp(0, n - 1);
    return clamped == _index ? null : clamped;
  }

  VoidCallback? _stepper(int delta) {
    final int? to = _target(delta);
    return to == null ? null : () => _go(delta);
  }

  void _go(int delta) {
    final int? to = _target(delta);
    if (to != null) {
      widget.onChanged!(widget.items[to]);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final int n = widget.items.length;
    final int? delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      LogicalKeyboardKey.pageUp => 10,
      LogicalKeyboardKey.pageDown => -10,
      LogicalKeyboardKey.home => -_index,
      LogicalKeyboardKey.end => n - 1 - _index,
      _ => null,
    };
    if (delta == null) {
      return KeyEventResult.ignored;
    }
    final bool wrap = widget.wrap;
    final bool jump =
        event.logicalKey == LogicalKeyboardKey.home ||
        event.logicalKey == LogicalKeyboardKey.end;
    if (jump || !wrap) {
      final int to = (_index + delta).clamp(0, math.max(0, n - 1));
      if (n > 0 && to != _index && widget.onChanged != null) {
        widget.onChanged!(widget.items[to]);
      }
    } else {
      _go(delta);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool enabled = widget.onChanged != null;
    final int? up = _target(1);
    final int? down = _target(-1);
    final Set<WidgetState> states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (enabled && _hovered) WidgetState.hovered,
      if (enabled && _focused) WidgetState.focused,
    };
    return Semantics(
      label: widget.semanticLabel,
      value: widget.items.isEmpty ? null : _text(widget.value),
      increasedValue: up == null ? null : _text(widget.items[up]),
      decreasedValue: down == null ? null : _text(widget.items[down]),
      onIncrease: up == null ? null : () => _go(1),
      onDecrease: down == null ? null : () => _go(-1),
      enabled: enabled,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: _focus,
          autofocus: widget.autofocus,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
          child: GestureDetector(
            onTap: enabled ? _focus.requestFocus : null,
            child: KitSurface(
              part: KitPart.input,
              states: states,
              child: SizedBox(
                height: metrics.controlHeight(widget.size),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.spaceMd,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            widget.items.isEmpty ? '' : _text(widget.value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    _Stepper(onUp: _stepper(1), onDown: _stepper(-1)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ number field

/// A text field for a number, with up and down buttons.
///
/// Type a number and press Enter or leave the field to commit it; it is
/// clamped to [min] and [max] and rounded to [decimals] places, and text
/// that is not a number puts the last value back. Up and Down arrows (or
/// the buttons, which repeat while held) add or subtract [step]; Page Up
/// and Page Down move ten steps. With [wrap], stepping past one end
/// continues from the other.
class KitNumberField extends StatefulWidget {
  /// Creates a number field showing [value].
  const KitNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.decimals = 0,
    this.wrap = false,
    this.size = KitControlSize.md,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(step > 0),
       assert(decimals >= 0),
       assert(!wrap || (min != null && max != null), 'Wrapping needs a range.');

  /// The current value.
  final double value;

  /// Called with the new value. Null makes the field read-only.
  final ValueChanged<double>? onChanged;

  /// The smallest value allowed.
  final double? min;

  /// The largest value allowed.
  final double? max;

  /// How much one step adds or subtracts.
  final double step;

  /// Places after the decimal point.
  final int decimals;

  /// Whether stepping past an end continues from the other.
  final bool wrap;

  /// The height.
  final KitControlSize size;

  /// What the field sets, for screen readers.
  final String? semanticLabel;

  /// An optional focus node for the text.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<KitNumberField> createState() => _KitNumberFieldState();
}

class _KitNumberFieldState extends State<KitNumberField> {
  late final TextEditingController _text = TextEditingController(
    text: _format(widget.value),
  );
  FocusNode? _owned;

  FocusNode get _focus => widget.focusNode ?? (_owned ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(KitNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _owned)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
    if (oldWidget.value != widget.value ||
        oldWidget.decimals != widget.decimals) {
      final String text = _format(widget.value);
      if (_text.text != text) {
        _text.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _text.dispose();
    _owned?.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!_focus.hasFocus) {
      _commit();
    }
  }

  String _format(double v) => v.toStringAsFixed(widget.decimals);

  double _clean(double v) {
    double out = v;
    if (widget.min != null) {
      out = math.max(out, widget.min!);
    }
    if (widget.max != null) {
      out = math.min(out, widget.max!);
    }
    return double.parse(out.toStringAsFixed(widget.decimals));
  }

  void _set(double v) {
    final double next = _clean(v);
    final String text = _format(next);
    if (_text.text != text) {
      _text.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
  }

  void _commit() {
    final double? parsed = double.tryParse(_text.text.trim());
    _set(parsed ?? widget.value);
  }

  bool _canStep(int direction) {
    if (widget.onChanged == null) {
      return false;
    }
    if (widget.wrap) {
      return true;
    }
    final double? bound = direction > 0 ? widget.max : widget.min;
    return bound == null ||
        (direction > 0 ? widget.value < bound : widget.value > bound);
  }

  void _step(int steps) {
    final double? parsed = double.tryParse(_text.text.trim());
    _set(_stepped(steps, from: parsed));
  }

  /// The clamped value [steps] steps from [from] (the current value when
  /// null), wrapping when the field wraps.
  double _stepped(int steps, {double? from}) {
    double to = (from ?? widget.value) + steps * widget.step;
    if (widget.wrap) {
      final double lo = widget.min!;
      final double hi = widget.max!;
      if (to > hi + 1e-9) {
        to = lo;
      } else if (to < lo - 1e-9) {
        to = hi;
      }
    }
    return _clean(to);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final int? steps = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      LogicalKeyboardKey.pageUp => 10,
      LogicalKeyboardKey.pageDown => -10,
      _ => null,
    };
    if (steps == null || widget.onChanged == null) {
      return KeyEventResult.ignored;
    }
    _step(steps);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onChanged != null;
    final bool up = _canStep(1);
    final bool down = _canStep(-1);
    return Semantics(
      value: _format(widget.value),
      increasedValue: up ? _format(_stepped(1)) : null,
      decreasedValue: down ? _format(_stepped(-1)) : null,
      onIncrease: up ? () => _step(1) : null,
      onDecrease: down ? () => _step(-1) : null,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: KitInput(
          controller: _text,
          focusNode: _focus,
          autofocus: widget.autofocus,
          enabled: enabled,
          size: widget.size,
          semanticLabel: widget.semanticLabel,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.decimals > 0,
            signed: widget.min == null || widget.min! < 0,
          ),
          onSubmitted: (_) => _commit(),
          attachment: _Stepper(
            onUp: _canStep(1) ? () => _step(1) : null,
            onDown: _canStep(-1) ? () => _step(-1) : null,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- toolbar

/// Where a toolbar button shows its label.
enum KitToolbarLabels {
  /// Icons only; the label becomes a tooltip.
  none,

  /// The label beside the icon.
  beside,

  /// The label below the icon, in a taller toolbar.
  below,
}

class _ToolbarScope extends InheritedWidget {
  const _ToolbarScope({required this.labels, required super.child});

  final KitToolbarLabels labels;

  static KitToolbarLabels of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ToolbarScope>()?.labels ??
      KitToolbarLabels.none;

  @override
  bool updateShouldNotify(_ToolbarScope old) => old.labels != labels;
}

/// A bar of tool buttons, such as the one under a window's menubar.
///
/// Its height comes from [KitMetrics] and [labels]. Children are usually
/// [KitToolbarButton], [KitToolbarSeparator] and [KitMenuButton]; put a
/// [Spacer] between groups to push the rest to the far end.
class KitToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const KitToolbar({
    super.key,
    required this.children,
    this.labels = KitToolbarLabels.none,
    this.semanticLabel,
  });

  /// The buttons.
  final List<Widget> children;

  /// Where the buttons show their labels.
  final KitToolbarLabels labels;

  /// What the toolbar is for, for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final double button = labels == KitToolbarLabels.below
        ? metrics.toolbarTallButtonHeight
        : metrics.toolbarButtonHeight;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: KitSurface(
        part: KitPart.toolbar,
        child: SizedBox(
          height: button + 2 * metrics.toolbarPadding,
          child: Padding(
            padding: EdgeInsets.all(metrics.toolbarPadding),
            child: _ToolbarScope(
              labels: labels,
              child: Row(spacing: metrics.spaceXs, children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button in a [KitToolbar]: an icon, and a label beside or below it as
/// the toolbar says.
///
/// Give it [onPressed] or an [intent]. With [selected] it is a toggle,
/// shown pressed in while on.
class KitToolbarButton extends StatelessWidget {
  /// Creates a toolbar button.
  const KitToolbarButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.intent,
    this.selected,
    this.tooltip,
  });

  /// The icon, usually a [KitIcon].
  final Widget icon;

  /// The label, shown as the toolbar says and read by screen readers.
  final String label;

  /// Called when pressed. Null disables the button, unless [intent] is
  /// given.
  final VoidCallback? onPressed;

  /// An intent to invoke instead of [onPressed].
  final Intent? intent;

  /// Whether a toggle button is on. Null for an ordinary button.
  final bool? selected;

  /// The tooltip. Defaults to [label] when the toolbar hides labels.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitToolbarLabels labels = _ToolbarScope.of(context);
    final double height = labels == KitToolbarLabels.below
        ? metrics.toolbarTallButtonHeight
        : metrics.toolbarButtonHeight;
    final double iconSize = labels == KitToolbarLabels.below
        ? metrics.iconSize(KitControlSize.lg)
        : metrics.iconSize(KitControlSize.sm);
    final Widget button = kitBindPress(
      onPressed: onPressed,
      intent: intent,
      builder: (BuildContext context, VoidCallback? onPressed) => Semantics(
        container: true,
        button: true,
        toggled: selected,
        enabled: onPressed != null,
        label: label,
        child: KitPressable(
          onPressed: onPressed,
          selected: selected ?? false,
          builder: (BuildContext context, Set<WidgetState> states) =>
              ExcludeSemantics(
                child: KitSurface(
                  part: KitPart.toolbarButton,
                  states: states,
                  iconSize: iconSize,
                  textSize: labels == KitToolbarLabels.below
                      ? KitTextSize.xs
                      : KitTextSize.sm,
                  child: SizedBox(
                    height: height,
                    child: switch (labels) {
                      KitToolbarLabels.none => SizedBox(
                        width: height,
                        child: Center(child: icon),
                      ),
                      KitToolbarLabels.beside => Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.spaceSm,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: metrics.spaceXs + 2,
                          children: <Widget>[icon, Text(label, maxLines: 1)],
                        ),
                      ),
                      KitToolbarLabels.below => ConstrainedBox(
                        constraints: BoxConstraints(minWidth: height),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: metrics.spaceSm,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: metrics.spaceXs,
                            children: <Widget>[icon, Text(label, maxLines: 1)],
                          ),
                        ),
                      ),
                    },
                  ),
                ),
              ),
        ),
      ),
    );
    final String? tip =
        tooltip ?? (labels == KitToolbarLabels.none ? label : null);
    return tip == null ? button : KitTooltip(message: tip, child: button);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}

/// A thin vertical line between groups of toolbar buttons.
class KitToolbarSeparator extends StatelessWidget {
  /// Creates a toolbar separator.
  const KitToolbarSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.spaceXs,
        vertical: metrics.spaceXs,
      ),
      child: SizedBox(
        width: metrics.separatorThickness,
        child: const KitSurface(part: KitPart.separator),
      ),
    );
  }
}

// ------------------------------------------------------------- menu button

/// A button that opens a menu, marked with a down arrow.
///
/// With [onPressed] it is a split button: the main part runs [onPressed]
/// and only the arrow opens the menu, as in "Save" with "Save as…" under
/// it. Inside a [KitToolbar] it takes the toolbar's look and height;
/// elsewhere it looks like a [KitButton] of [variant].
class KitMenuButton extends StatefulWidget {
  /// Creates a menu button.
  const KitMenuButton({
    super.key,
    required this.label,
    required this.children,
    this.icon,
    this.onPressed,
    this.variant = KitButtonVariant.secondary,
    this.size = KitControlSize.md,
  });

  /// The button's text.
  final String label;

  /// The menu's entries, such as [KitMenuItem] and [KitMenuSeparator].
  final List<Widget> children;

  /// An optional icon before the label.
  final Widget? icon;

  /// Makes it a split button that runs this from its main part.
  final VoidCallback? onPressed;

  /// The look outside a toolbar.
  final KitButtonVariant variant;

  /// The height outside a toolbar.
  final KitControlSize size;

  @override
  State<KitMenuButton> createState() => _KitMenuButtonState();
}

class _KitMenuButtonState extends State<KitMenuButton> {
  final MenuController _menu = MenuController();

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool inToolbar =
        context.dependOnInheritedWidgetOfExactType<_ToolbarScope>() != null;
    final KitPart part = inToolbar
        ? KitPart.toolbarButton
        : widget.variant.part;
    final double height = inToolbar
        ? metrics.toolbarButtonHeight
        : metrics.controlHeight(widget.size);
    final double iconSize = inToolbar
        ? metrics.iconSize(KitControlSize.sm)
        : metrics.iconSize(widget.size);
    final double padX = inToolbar
        ? metrics.spaceSm
        : metrics.controlPaddingX(widget.size);
    final bool split = widget.onPressed != null;

    Widget face({
      required VoidCallback onPressed,
      required Widget child,
      required String semantic,
      bool expanded = false,
    }) => Semantics(
      button: true,
      label: semantic,
      expanded: expanded ? _menu.isOpen : null,
      excludeSemantics: true,
      child: KitPressable(
        onPressed: onPressed,
        selected: expanded && _menu.isOpen,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: part,
          states: states,
          weight: inToolbar ? KitFontWeight.regular : KitFontWeight.medium,
          iconSize: iconSize,
          child: SizedBox(height: height, child: child),
        ),
      ),
    );

    void toggle() => _menu.isOpen ? _menu.close() : _menu.open();

    final Widget arrow = KitIcon(KitGlyph.chevronDown, size: iconSize);
    final Widget main = Padding(
      padding: EdgeInsets.symmetric(horizontal: padX),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spaceSm,
        children: <Widget>[
          ?widget.icon,
          Text(widget.label, maxLines: 1),
          if (!split) arrow,
        ],
      ),
    );
    return KitDropdownMenu(
      controller: _menu,
      children: widget.children,
      builder: (BuildContext context, MenuController controller) => split
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.separatorThickness,
              children: <Widget>[
                face(
                  onPressed: widget.onPressed!,
                  semantic: widget.label,
                  child: main,
                ),
                face(
                  onPressed: toggle,
                  semantic: '${widget.label} options',
                  expanded: true,
                  child: SizedBox(
                    width: height * 0.75,
                    child: Center(child: arrow),
                  ),
                ),
              ],
            )
          : face(
              onPressed: toggle,
              semantic: widget.label,
              expanded: true,
              child: main,
            ),
    );
  }
}

// -------------------------------------------------------------- status bar

/// The bar along the bottom of a window, holding [KitStatusField]s.
///
/// Give fields a width, or wrap one in [Expanded] to take the rest.
class KitStatusBar extends StatelessWidget {
  /// Creates a status bar.
  const KitStatusBar({super.key, required this.children});

  /// The fields.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: KitSurface(
        part: KitPart.statusBar,
        textSize: KitTextSize.xs,
        child: SizedBox(
          height: metrics.statusBarHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.spaceXs,
              vertical: 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spaceXs,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// One field of a [KitStatusBar]: text, or any small widget.
class KitStatusField extends StatelessWidget {
  /// Creates a status field showing [text], or [child] when given.
  const KitStatusField({super.key, this.text, this.child, this.width})
    : assert(text != null || child != null, 'Give the field text or child.');

  /// The text.
  final String? text;

  /// Content instead of [text].
  final Widget? child;

  /// A fixed width. Wrap the field in [Expanded] instead to fill the rest.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return SizedBox(
      width: width,
      child: KitSurface(
        part: KitPart.statusField,
        textSize: KitTextSize.xs,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child:
                child ??
                Text(text!, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- busy indicator

/// A spinning ring of dots that says work is going on, for when there is no
/// progress to show.
///
/// It uses the surrounding text color and the kit's motion: under a kit
/// with [KitMotion.none], or when the platform asks for less motion, it
/// stands still.
class KitBusyIndicator extends StatefulWidget {
  /// Creates a busy indicator.
  const KitBusyIndicator({
    super.key,
    this.size = KitControlSize.md,
    this.semanticLabel = 'Busy',
    this.color,
  });

  /// The size.
  final KitControlSize size;

  /// What is going on, for screen readers.
  final String semanticLabel;

  /// The color. Defaults to the surrounding text color.
  final Color? color;

  @override
  State<KitBusyIndicator> createState() => _KitBusyIndicatorState();
}

class _KitBusyIndicatorState extends State<KitBusyIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 960),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    if (motion.normal == Duration.zero) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double side = KitMetricsScope.of(
      context,
    ).busyIndicatorSize(widget.size);
    final Color color =
        widget.color ??
        DefaultTextStyle.of(context).style.color ??
        KitTheme.of(context).colors.foreground;
    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: side,
        child: RepaintBoundary(
          child: CustomPaint(painter: _BusyPainter(_spin, color)),
        ),
      ),
    );
  }
}

class _BusyPainter extends CustomPainter {
  _BusyPainter(this.spin, this.color) : super(repaint: spin);

  final Animation<double> spin;
  final Color color;

  static const int _dots = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide / 2;
    final double dot = math.max(1.5, r * 0.18);
    final int lead = (spin.value * _dots).floor() % _dots;
    final Offset c = size.center(Offset.zero);
    for (int i = 0; i < _dots; i++) {
      final int age = (lead - i) % _dots;
      final double angle = -math.pi / 2 + i * 2 * math.pi / _dots;
      canvas.drawCircle(
        c + Offset(math.cos(angle), math.sin(angle)) * (r - dot),
        dot,
        Paint()
          ..color = color.withValues(alpha: color.a * (1 - age / _dots * 0.8)),
      );
    }
  }

  @override
  bool shouldRepaint(_BusyPainter old) => old.color != color;
}
