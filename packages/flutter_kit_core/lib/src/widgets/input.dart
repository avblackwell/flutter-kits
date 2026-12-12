import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';

/// A text field. Use [KitInput.multiline] for a text area.
///
/// A single-line input is exactly one medium control tall. A multi-line
/// input is [lines] lines of body text tall plus the same vertical padding,
/// and scrolls beyond that.
class KitInput extends StatefulWidget {
  /// Creates a single-line input.
  const KitInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.error = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.size = KitControlSize.md,
    this.attachment,
  }) : lines = 1;

  /// Creates a multi-line text area showing [lines] lines.
  const KitInput.multiline({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.enabled = true,
    this.error = false,
    this.autofocus = false,
    this.semanticLabel,
    this.lines = 4,
  }) : assert(lines > 1),
       onSubmitted = null,
       obscureText = false,
       leading = null,
       trailing = null,
       size = KitControlSize.md,
       attachment = null,
       keyboardType = TextInputType.multiline,
       textInputAction = TextInputAction.newline;

  /// The text controller. One is created if null.
  final TextEditingController? controller;

  /// The focus node. One is created if null.
  final FocusNode? focusNode;

  /// Hint shown while the field is empty.
  final String? placeholder;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits a single-line field.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether to show the error state.
  final bool error;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// The kind of keyboard to show.
  final TextInputType? keyboardType;

  /// The action button on the keyboard.
  final TextInputAction? textInputAction;

  /// A label for screen readers when the field has no visible label.
  final String? semanticLabel;

  /// How many lines tall the field is.
  final int lines;

  /// An optional icon before the text, such as a search glyph.
  final Widget? leading;

  /// An optional widget after the text, such as a clear button.
  final Widget? trailing;

  /// The height of a single-line field. Small fields fit dense rows, such as
  /// a cell being edited in a table view.
  final KitControlSize size;

  /// A widget attached flush to the field's trailing edge, outside its
  /// padding and as tall as the field, such as a number field's stepper.
  final Widget? attachment;

  @override
  State<KitInput> createState() => _KitInputState();
}

class _KitInputState extends State<KitInput>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _hovered = false;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode
      ..canRequestFocus = widget.enabled
      ..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(KitInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChanged);
      _focusNode.addListener(_onFocusChanged);
    }
    _focusNode.canRequestFocus = widget.enabled;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final KitThemeData theme = KitTheme.of(context);
    final KitMetrics metrics = KitMetricsScope.of(context);
    final Set<WidgetState> states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (widget.enabled && _hovered) WidgetState.hovered,
      if (_focusNode.hasFocus) WidgetState.focused,
      if (widget.error) WidgetState.error,
    };
    final Color foreground = theme.skin.foreground(
      theme,
      KitSurfaceSpec(KitPart.input, states: states),
    );
    final TextStyle style = theme.typography.style(
      metrics,
      KitTextSize.sm,
      color: foreground,
    );
    final double lineHeight = metrics.lineHeight(KitTextSize.sm);
    final double controlHeight = metrics.controlHeight(widget.size);
    final double padY = (controlHeight - lineHeight) / 2;
    final double height = lineHeight * widget.lines + padY * 2;
    final bool multiline = widget.lines > 1;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
      cursorColor: theme.colors.ring,
      backgroundCursorColor: theme.colors.mutedForeground,
      selectionColor: theme.colors.selection,
      selectionControls: emptyTextSelectionControls,
      rendererIgnoresPointer: true,
      cursorWidth: 2,
      maxLines: multiline ? null : 1,
      minLines: multiline ? widget.lines : null,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardAppearance: theme.brightness,
    );

    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: KitSurface(
          part: KitPart.input,
          states: states,
          child: SizedBox(
            height: height,
            child: _withAttachment(
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.spaceMd,
                  vertical: padY,
                ),
                child: _withAffixes(
                  metrics,
                  theme,
                  _gestures.buildGestureDetector(
                    behavior: HitTestBehavior.translucent,
                    child: Stack(
                      children: <Widget>[
                        if (widget.placeholder != null)
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _controller,
                            builder:
                                (
                                  BuildContext context,
                                  TextEditingValue value,
                                  _,
                                ) => value.text.isEmpty
                                ? ExcludeSemantics(
                                    child: Text(
                                      widget.placeholder!,
                                      style: style.copyWith(
                                        color: theme.colors.mutedForeground,
                                      ),
                                      maxLines: widget.lines,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        editable,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _withAttachment(Widget field) => widget.attachment == null
      ? field
      : Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(child: field),
            widget.attachment!,
          ],
        );

  Widget _withAffixes(KitMetrics metrics, KitThemeData theme, Widget field) {
    if (widget.leading == null && widget.trailing == null) {
      return field;
    }
    return IconTheme.merge(
      data: IconThemeData(
        color: theme.colors.mutedForeground,
        size: metrics.iconSize(KitControlSize.md),
      ),
      child: Row(
        spacing: metrics.spaceSm,
        children: <Widget>[
          ?widget.leading,
          Expanded(child: field),
          ?widget.trailing,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('lines', widget.lines));
  }
}
