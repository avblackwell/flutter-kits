import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';

/// A recessed paper slot for typing text, with an optional engraved label.
///
/// Built directly on [EditableText], so it needs no Material ancestor. It
/// supports tap-to-place, double-tap and drag selection, and keyboard
/// selection. It does not draw mobile selection handles or a copy/paste
/// toolbar; add a `contextMenuBuilder` if your app needs one.
class SkeuoTextField extends StatefulWidget {
  /// Creates a text field.
  const SkeuoTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.leading,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.contextMenuBuilder,
  });

  /// Controls the text. One is created internally when null.
  final TextEditingController? controller;

  /// Controls focus. One is created internally when null.
  final FocusNode? focusNode;

  /// Engraved label above the slot, also read by screen readers.
  final String? label;

  /// Faint text shown while the field is empty.
  final String? placeholder;

  /// Optional widget before the text, such as a `SkeuoIcon`.
  final Widget? leading;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits, for example by pressing Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field accepts input.
  final bool enabled;

  /// Hides the text, for passwords.
  final bool obscureText;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Maximum number of lines; null for unlimited.
  final int? maxLines;

  /// Minimum number of lines.
  final int? minLines;

  /// Optional input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Optional builder for a selection context menu.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  @override
  State<SkeuoTextField> createState() => _SkeuoTextFieldState();
}

class _SkeuoTextFieldState extends State<SkeuoTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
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
      widget.controller ?? (_internalController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(debugLabel: 'SkeuoTextField'));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SkeuoTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (!widget.enabled && _focusNode.hasFocus) {
      _focusNode.unfocus();
    }
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final bool focused = _focusNode.hasFocus;
    final TextStyle style = theme.bodyStyle.copyWith(
      color: widget.enabled ? theme.ink : theme.inkMuted,
    );
    final String? placeholder = widget.placeholder;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      style: style,
      cursorColor: theme.ink,
      backgroundCursorColor: theme.inkMuted,
      selectionColor: theme.highlighter,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      rendererIgnoresPointer: true,
      selectionControls: emptyTextSelectionControls,
      contextMenuBuilder: widget.contextMenuBuilder,
      mouseCursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
    );

    final Widget slot = SkeuoFocusRing(
      visible: focused,
      borderRadius: BorderRadius.circular(theme.radius * 0.6 + 3),
      child: CustomPaint(
        painter: _SlotPainter(
          theme: theme,
          radius: theme.radius * 0.6,
          enabled: widget.enabled,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.leading != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(color: theme.inkMuted, size: 18),
                  child: widget.leading!,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Stack(
                  children: <Widget>[
                    if (placeholder != null && _controller.text.isEmpty)
                      ExcludeSemantics(
                        child: Text(
                          placeholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(
                            color: theme.inkMuted.withValues(alpha: 0.75),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    _gestures.buildGestureDetector(
                      behavior: HitTestBehavior.translucent,
                      child: editable,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      label: widget.label ?? placeholder,
      child: widget.label == null
          ? slot
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(
                      widget.label!.toUpperCase(),
                      style: theme.labelStyle.copyWith(
                        color: theme.engraving,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                slot,
              ],
            ),
    );
  }
}

class _SlotPainter extends CustomPainter {
  const _SlotPainter({
    required this.theme,
    required this.radius,
    required this.enabled,
  });

  final SkeuoThemeData theme;
  final double radius;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    // A light lip below the slot, as if cut into the surface.
    canvas
      ..drawRRect(
        rrect.shift(const Offset(0, 1)),
        Paint()..color = theme.sheen.withValues(alpha: 0.25),
      )
      ..drawRRect(
        rrect,
        Paint()
          ..color = enabled
              ? theme.paper
              : Color.lerp(theme.paper, theme.paperShade, 0.7)!,
      );
    paintInnerShadow(
      canvas,
      rrect,
      color: theme.shadow.withValues(alpha: 0.55),
      blurRadius: 4,
      offset: const Offset(0, 2.5),
    );
  }

  @override
  bool shouldRepaint(_SlotPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.radius != radius ||
      oldDelegate.enabled != enabled;
}
