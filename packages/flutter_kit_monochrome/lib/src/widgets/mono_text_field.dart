import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A framed, single- or multi-line text field built directly on
/// [EditableText], with mouse selection, a block of [placeholder] text and a
/// thicker frame while focused.
class MonoTextField extends StatefulWidget {
  /// Creates a text field.
  const MonoTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.width,
  });

  /// Controls the text. One is created internally if null.
  final TextEditingController? controller;

  /// Controls focus. One is created internally if null.
  final FocusNode? focusNode;

  /// Hint shown while the field is empty.
  final String? placeholder;

  /// Label read by screen readers. Defaults to [placeholder].
  final String? semanticLabel;

  /// Whether the field accepts input and focus.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Hides the text, for passwords.
  final bool obscureText;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Maximum visible lines. Null grows without limit.
  final int? maxLines;

  /// Minimum visible lines.
  final int? minLines;

  /// Keyboard type hint for soft keyboards.
  final TextInputType? keyboardType;

  /// Action button hint for soft keyboards.
  final TextInputAction? textInputAction;

  /// Formatters applied as the user types.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (Enter on single-line fields).
  final ValueChanged<String>? onSubmitted;

  /// Fixed width. Fills available width when null.
  final double? width;

  @override
  State<MonoTextField> createState() => _MonoTextFieldState();
}

class _MonoTextFieldState extends State<MonoTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestureBuilder =
      TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'MonoTextField'));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(MonoTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChanged);
      _focusNode.addListener(_onFocusChanged);
    }
    _focusNode.canRequestFocus = widget.enabled;
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    _focusNode.canRequestFocus = widget.enabled;
    final bool focused = _focusNode.hasFocus;
    final TextStyle style = theme.bodyStyle;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: style,
      cursorColor: theme.ink,
      cursorWidth: theme.pixel,
      cursorOpacityAnimates: false,
      backgroundCursorColor: theme.ink,
      selectionColor: theme.selectionColor,
      selectionControls: emptyTextSelectionControls,
      rendererIgnoresPointer: true,
      enableInteractiveSelection: widget.enabled,
    );

    Widget field = Stack(
      children: <Widget>[
        if (widget.placeholder != null)
          Positioned.fill(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder:
                  (BuildContext context, TextEditingValue value, Widget? _) =>
                      value.text.isEmpty
                      ? ExcludeSemantics(
                          child: MonoDisabledMask(
                            enabled: false,
                            child: Text(
                              widget.placeholder!,
                              style: style,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          ),
        editable,
      ],
    );

    field = _gestureBuilder.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: field,
    );

    return Semantics(
      label: widget.semanticLabel ?? widget.placeholder,
      enabled: widget.enabled,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: SizedBox(
          width: widget.width,
          child: MonoDisabledMask(
            enabled: widget.enabled,
            child: CustomPaint(
              painter: _FieldPainter(
                theme,
                focused ? 2 * theme.stroke : theme.stroke,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 5 + theme.stroke,
                  vertical: 3 + theme.stroke,
                ),
                child: field,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  const _FieldPainter(this.theme, this.stroke);

  final MonoThemeData theme;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    MonoPainting.fill(canvas, r, theme.paper);
    MonoPainting.frame(canvas, r, theme.ink, stroke);
  }

  @override
  bool shouldRepaint(_FieldPainter old) =>
      old.theme != theme || old.stroke != stroke;
}
