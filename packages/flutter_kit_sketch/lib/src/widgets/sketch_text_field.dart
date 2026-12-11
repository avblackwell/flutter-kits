import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';

/// A hand-drawn text input built directly on [EditableText].
///
/// Supports labels, hints, error text, obscured input, multiple lines and
/// mouse or touch selection. Pick a [SketchShape.underline] [shape] for a
/// form-style line instead of a box.
class SketchTextField extends StatefulWidget {
  /// Creates a text field.
  const SketchTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.errorText,
    this.helperText,
    this.prefix,
    this.suffix,
    this.shape = SketchShape.roundedRectangle,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
  });

  /// Controls the text. One is created internally if null.
  final TextEditingController? controller;

  /// Controls focus. One is created internally if null.
  final FocusNode? focusNode;

  /// Label above the field, also used as the screen reader label.
  final String? label;

  /// Placeholder shown while empty.
  final String? hintText;

  /// Error shown below the field in red pencil. Also outlines it in red.
  final String? errorText;

  /// Help text shown below the field when there is no error.
  final String? helperText;

  /// Widget before the text, such as a [SketchIcon].
  final Widget? prefix;

  /// Widget after the text.
  final Widget? suffix;

  /// Box or underline.
  final SketchShape shape;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether to focus when first built.
  final bool autofocus;

  /// Maximum visible lines. Null grows without limit.
  final int? maxLines;

  /// Minimum visible lines.
  final int? minLines;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Automatic capitalisation.
  final TextCapitalization textCapitalization;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Autofill hints.
  final Iterable<String>? autofillHints;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing completes.
  final VoidCallback? onEditingComplete;

  @override
  State<SketchTextField> createState() => _SketchTextFieldState();
}

class _SketchTextFieldState extends State<SketchTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestureBuilder =
      TextSelectionGestureDetectorBuilder(delegate: this);
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_internalController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(debugLabel: 'SketchTextField'));

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SketchTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final bool focused = _focusNode.hasFocus;
    final bool hasError = widget.errorText != null;
    final Color outline = !widget.enabled
        ? theme.mutedInkColor
        : hasError
        ? theme.dangerColor
        : focused
        ? theme.focusColor
        : theme.inkColor;
    final TextStyle style = theme.textStyle.copyWith(
      color: widget.enabled ? theme.inkColor : theme.mutedInkColor,
    );

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      style: style,
      cursorColor: theme.inkColor,
      backgroundCursorColor: theme.mutedInkColor,
      selectionColor: theme.highlightColor.withValues(alpha: 0.7),
      selectionControls: emptyTextSelectionControls,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      cursorWidth: 2,
      rendererIgnoresPointer: true,
      enableInteractiveSelection: widget.enabled,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
    );

    final Widget field = Stack(
      children: <Widget>[
        if (_controller.text.isEmpty && widget.hintText != null)
          Positioned.fill(
            child: ExcludeSemantics(
              child: Text(
                widget.hintText!,
                style: style.copyWith(color: theme.mutedInkColor),
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        editable,
      ],
    );

    final Widget box = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: DecoratedBox(
        decoration: SketchDecoration.fromTheme(
          theme,
          shape: widget.shape,
          color: outline,
          strokeWidth: focused || _hovered
              ? theme.strokeWidth + 0.7
              : theme.strokeWidth,
          fill: widget.enabled ? SketchFill.none : SketchFill.hatch,
          fillColor: theme.mutedInkColor.withValues(alpha: 0.2),
          seed: Sketcher.seedFor('field', widget.label, widget.hintText),
        ),
        child: Padding(
          padding: widget.shape == SketchShape.underline
              ? const EdgeInsets.fromLTRB(2, 10, 2, 10)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (widget.prefix != null) ...<Widget>[
                widget.prefix!,
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _gestureBuilder.buildGestureDetector(
                  behavior: HitTestBehavior.translucent,
                  child: field,
                ),
              ),
              if (widget.suffix != null) ...<Widget>[
                const SizedBox(width: 8),
                widget.suffix!,
              ],
            ],
          ),
        ),
      ),
    );

    final String? below = widget.errorText ?? widget.helperText;
    return Semantics(
      label: widget.label ?? widget.hintText,
      hint: widget.label != null ? widget.hintText : null,
      enabled: widget.enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 2),
              child: ExcludeSemantics(
                child: Text(
                  widget.label!,
                  style: style.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          box,
          if (below != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 2),
              child: Semantics(
                liveRegion: hasError,
                child: Text(
                  below,
                  style: theme.captionStyle.copyWith(
                    color: hasError ? theme.dangerColor : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
