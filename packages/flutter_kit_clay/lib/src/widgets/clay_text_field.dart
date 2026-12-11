import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// A text input pressed softly into the clay.
///
/// Built directly on [EditableText], so it needs no Material ancestor. It
/// supports tap, double-tap and drag selection, keyboard editing, autofill,
/// and an optional visible [label], [placeholder], [prefix] and [errorText].
///
/// On touch platforms, selection handles and a copy/paste menu appear only
/// if you pass [selectionControls] and [contextMenuBuilder] (for example
/// from your own design system); by default the field stays minimal.
class ClayTextField extends StatefulWidget {
  /// Creates a text field.
  const ClayTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.prefix,
    this.suffix,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.selectionControls,
    this.contextMenuBuilder,
  });

  /// Controls the text. If null, the field creates and disposes its own.
  final TextEditingController? controller;

  /// Controls focus. If null, the field creates and disposes its own.
  final FocusNode? focusNode;

  /// A visible label above the field, also read by screen readers.
  final String? label;

  /// Faint text shown while the field is empty.
  final String? placeholder;

  /// A glyph or widget before the text.
  final Widget? prefix;

  /// A glyph or widget after the text.
  final Widget? suffix;

  /// An error shown below the field. Also tints the outline.
  final String? errorText;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Maximum number of lines; use null for unlimited.
  final int? maxLines;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard action button.
  final TextInputAction? textInputAction;

  /// Autofill hints, such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Formatters applied to input.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Optional selection handle controls for touch platforms.
  final TextSelectionControls? selectionControls;

  /// Optional builder for the copy/paste context menu.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  @override
  State<ClayTextField> createState() => _ClayTextFieldState();
}

class _ClayTextFieldState extends State<ClayTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  bool _hovered = false;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'ClayTextField'));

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
  void didUpdateWidget(ClayTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final bool focused = _focusNode.hasFocus;
    final bool hasError = widget.errorText != null;
    final bool empty = _controller.text.isEmpty;
    final TextStyle style = theme.bodyStyle.copyWith(
      color: widget.enabled ? theme.onSurface : theme.onSurfaceMuted,
    );
    final bool singleLine = widget.maxLines == 1;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: style,
      cursorColor: theme.focusRing,
      cursorWidth: 2.5,
      cursorRadius: const Radius.circular(2),
      backgroundCursorColor: theme.shade,
      selectionColor: theme.focusRing.withValues(alpha: 0.28),
      selectionControls: widget.selectionControls,
      contextMenuBuilder: widget.contextMenuBuilder,
      rendererIgnoresPointer: true,
      enableInteractiveSelection: widget.enabled,
      mouseCursor: SystemMouseCursors.text,
    );

    final Widget field = Stack(
      alignment: singleLine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.topStart,
      children: <Widget>[
        if (empty && widget.placeholder != null)
          ExcludeSemantics(
            child: Text(
              widget.placeholder!,
              style: style.copyWith(color: theme.onSurfaceMuted),
              maxLines: widget.maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        editable,
      ],
    );

    final Widget well = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: ClaySurface(
          depth: focused ? -1 : (_hovered && widget.enabled ? -0.85 : -0.7),
          outline: hasError
              ? theme.danger
              : focused
              ? theme.focusRing
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.minTapTarget - 28),
            child: IconTheme(
              data: IconThemeData(color: theme.onSurfaceMuted, size: 20),
              child: Row(
                crossAxisAlignment: singleLine
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: <Widget>[
                  if (widget.prefix != null) ...<Widget>[
                    widget.prefix!,
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: field),
                  if (widget.suffix != null) ...<Widget>[
                    const SizedBox(width: 10),
                    widget.suffix!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: widget.label ?? widget.placeholder,
      hint: widget.label != null ? widget.placeholder : null,
      enabled: widget.enabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.label != null)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
                child: Text(widget.label!, style: theme.labelStyle),
              ),
            ),
          well,
          if (hasError)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, top: 8),
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  widget.errorText!,
                  style: theme.captionStyle.copyWith(
                    color: HSLColor.fromColor(theme.danger)
                        .withLightness(
                          theme.brightness == Brightness.light ? 0.42 : 0.78,
                        )
                        .toColor(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
