import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A single-line entry field styled as a recessed LCD window, with an
/// engraved caption above, an optional engineering unit and an error line.
///
/// Built on [EditableText] so it needs no Material ancestor.
class IndustrialTextField extends StatefulWidget {
  /// Creates a text field.
  const IndustrialTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.unit,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
  });

  /// Holds the text. Created internally when null.
  final TextEditingController? controller;

  /// Focus node. Created internally when null.
  final FocusNode? focusNode;

  /// Caption above the field; also the accessible label.
  final String? label;

  /// Placeholder shown while the field is empty.
  final String? hint;

  /// Engineering unit shown at the end of the field, for example "bar".
  final String? unit;

  /// Validation message. When set, the field is outlined in the alarm color.
  final String? errorText;

  /// Keyboard type, for example [TextInputType.number].
  final TextInputType? keyboardType;

  /// The keyboard action button.
  final TextInputAction? textInputAction;

  /// Input formatters, for example to allow digits only.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (for example presses Enter).
  final ValueChanged<String>? onSubmitted;

  /// Whether the field accepts input and focus.
  final bool enabled;

  /// Whether the text can be selected but not edited.
  final bool readOnly;

  /// Whether to hide the text (for passwords and PINs).
  final bool obscureText;

  /// Whether to focus on first build.
  final bool autofocus;

  /// Horizontal alignment; numeric entry often uses [TextAlign.end].
  final TextAlign textAlign;

  @override
  State<IndustrialTextField> createState() => _IndustrialTextFieldState();
}

class _IndustrialTextFieldState extends State<IndustrialTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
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
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(IndustrialTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
    }
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final bool hasError = widget.errorText != null;
    final bool focused = _focusNode.hasFocus;
    final TextStyle style = t.valueStyle.copyWith(
      fontSize: 16,
      color: t.screenInk,
    );
    final Color outline = hasError ? t.alarm : (focused ? t.focus : t.edgeDark);

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      style: style,
      textAlign: widget.textAlign,
      cursorColor: t.screenInk,
      backgroundCursorColor: t.inkMuted,
      selectionColor: t.accent.withValues(alpha: 0.45),
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      rendererIgnoresPointer: true,
      cursorWidth: 8,
      onTapOutside: (_) => _focusNode.unfocus(),
    );

    return Semantics(
      label: widget.label,
      hint: widget.hint,
      enabled: widget.enabled,
      textField: true,
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ExcludeSemantics(
                  child: Text(widget.label!.toUpperCase(), style: t.labelStyle),
                ),
              ),
            MouseRegion(
              cursor: widget.enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic,
              child: DecoratedBox(
                decoration: bevelDecoration(
                  t,
                  raised: false,
                  color: t.screen,
                  shadows: focused || hasError
                      ? <BoxShadow>[
                          BoxShadow(color: outline, spreadRadius: t.focusWidth),
                        ]
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Stack(
                          children: <Widget>[
                            if (widget.hint != null)
                              ListenableBuilder(
                                listenable: _controller,
                                builder: (BuildContext context, _) =>
                                    _controller.text.isEmpty
                                    ? ExcludeSemantics(
                                        child: Text(
                                          widget.hint!,
                                          textAlign: widget.textAlign,
                                          overflow: TextOverflow.ellipsis,
                                          style: style.copyWith(
                                            color: t.screenInk.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            _gestures.buildGestureDetector(
                              behavior: HitTestBehavior.translucent,
                              child: editable,
                            ),
                          ],
                        ),
                      ),
                      if (widget.unit != null) ...<Widget>[
                        const SizedBox(width: 8),
                        ExcludeSemantics(
                          child: Text(
                            widget.unit!,
                            style: t.labelStyle.copyWith(
                              color: t.screenInk.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.errorText!,
                    style: t.labelStyle.copyWith(
                      color: t.alarm,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
