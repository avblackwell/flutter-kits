import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';

/// A text input in an outlined box, with an optional label above it and
/// helper or error text below.
///
/// Built directly on [EditableText] so it needs no Material ancestor. It
/// supports the platform's selection gestures, a brutalist context menu
/// (cut, copy, paste, select all) and square selection handles on touch
/// devices.
class BrutalTextField extends StatefulWidget {
  /// Creates a text field.
  const BrutalTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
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

  /// The label shown above the box, also used as the semantic label.
  final String? label;

  /// Placeholder text shown while the field is empty.
  final String? hintText;

  /// Help shown below the box when there is no error.
  final String? helperText;

  /// An error message. When set, the box turns the danger color and the
  /// message replaces [helperText].
  final String? errorText;

  /// An icon inside the box before the text.
  final BrutalIcons? prefixIcon;

  /// A widget inside the box after the text, such as a clear button.
  final Widget? suffix;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// The maximum number of lines. Null means unlimited.
  final int? maxLines;

  /// The minimum number of lines.
  final int? minLines;

  /// The maximum number of characters. Enforced and shown as a counter.
  final int? maxLength;

  /// The kind of keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// How to capitalize text on software keyboards.
  final TextCapitalization textCapitalization;

  /// Formatters that run on every edit.
  final List<TextInputFormatter>? inputFormatters;

  /// Hints for the platform's autofill service.
  final Iterable<String>? autofillHints;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user finishes editing.
  final VoidCallback? onEditingComplete;

  @override
  State<BrutalTextField> createState() => _BrutalTextFieldState();
}

class _BrutalTextFieldState extends State<BrutalTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'BrutalTextField'));

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get selectionEnabled => widget.enabled && !widget.obscureText;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(BrutalTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (!widget.enabled && _focusNode.hasFocus) {
      _focusNode.unfocus();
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
    final theme = BrutalistTheme.of(context);
    final colors = theme.colors;
    final bool focused = _focusNode.hasFocus;
    final bool hasError = widget.errorText != null;
    final TextStyle style = theme.textStyles.body.copyWith(
      color: widget.enabled ? colors.ink : colors.ink.withValues(alpha: 0.5),
    );
    final String? below = widget.errorText ?? widget.helperText;
    final bool platformIsApple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style),
      cursorColor: colors.ink,
      cursorWidth: 3,
      cursorOpacityAnimates: platformIsApple,
      backgroundCursorColor: colors.muted,
      selectionColor: colors.accent.withValues(alpha: 0.45),
      selectionControls: selectionEnabled ? brutalTextSelectionControls : null,
      contextMenuBuilder: selectionEnabled
          ? (BuildContext context, EditableTextState state) =>
                BrutalTextSelectionToolbar(
                  anchors: state.contextMenuAnchors,
                  buttonItems: state.contextMenuButtonItems,
                )
          : null,
      enableInteractiveSelection: selectionEnabled,
      rendererIgnoresPointer: true,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: <TextInputFormatter>[
        ...?widget.inputFormatters,
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      mouseCursor: MouseCursor.defer,
    );

    final Widget field = Semantics(
      label: widget.label ?? widget.hintText,
      hint: widget.label != null ? widget.hintText : null,
      enabled: widget.enabled,
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: <Widget>[
            if (_controller.text.isEmpty && widget.hintText != null)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Text(
                    widget.hintText!,
                    maxLines: widget.maxLines,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(
                      color: colors.ink.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            editable,
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          ExcludeSemantics(
            child: Text(widget.label!, style: theme.textStyles.label),
          ),
          SizedBox(height: theme.spacing * 0.75),
        ],
        MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.forbidden,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: BrutalFocusRing(
            visible: focused,
            child: BrutalBox(
              color: !widget.enabled
                  ? colors.muted
                  : hasError
                  ? Color.alphaBlend(
                      colors.danger.withValues(alpha: 0.12),
                      colors.surface,
                    )
                  : colors.surface,
              depth: !widget.enabled
                  ? BrutalDepth.flat
                  : focused || _hovered
                  ? BrutalDepth.lifted
                  : BrutalDepth.raised,
              constraints: BoxConstraints(minHeight: theme.controlHeight),
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing * 1.5,
                vertical: theme.spacing,
              ),
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                children: <Widget>[
                  if (widget.prefixIcon != null) ...<Widget>[
                    BrutalIcon(widget.prefixIcon!, size: 20),
                    SizedBox(width: theme.spacing),
                  ],
                  Expanded(child: field),
                  if (widget.suffix != null) ...<Widget>[
                    SizedBox(width: theme.spacing),
                    widget.suffix!,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (below != null || widget.maxLength != null) ...<Widget>[
          SizedBox(height: theme.spacing * 0.75),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (hasError) ...<Widget>[
                BrutalIcon(BrutalIcons.warning, size: 16, color: colors.ink),
                SizedBox(width: theme.spacing * 0.5),
              ],
              Expanded(
                child: below == null
                    ? const SizedBox.shrink()
                    : Semantics(
                        liveRegion: hasError,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: hasError ? colors.danger : null,
                            ),
                            child: Padding(
                              padding: hasError
                                  ? const EdgeInsets.symmetric(horizontal: 4)
                                  : EdgeInsets.zero,
                              child: Text(
                                below,
                                style: theme.textStyles.caption.copyWith(
                                  color: hasError ? colors.onTone : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              if (widget.maxLength != null)
                Text(
                  '${_controller.text.characters.length}/${widget.maxLength}',
                  style: theme.textStyles.caption,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Square selection handles for [BrutalTextField] on touch devices.
final TextSelectionControls brutalTextSelectionControls =
    _BrutalSelectionControls();

class _BrutalSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  static const double _size = 18;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final theme = BrutalistTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.square(
        dimension: _size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.accent,
            border: Border.all(color: theme.colors.ink, width: 3),
          ),
        ),
      ),
    );
  }

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    return switch (type) {
      TextSelectionHandleType.left => const Offset(_size, 0),
      TextSelectionHandleType.right => Offset.zero,
      TextSelectionHandleType.collapsed => const Offset(_size / 2, 0),
    };
  }

  @override
  Size getHandleSize(double textLineHeight) => const Size.square(_size);
}

/// The context menu shown for text selection in brutalist text fields: a
/// row of outlined buttons floating above (or below) the selection.
///
/// Use it from any [EditableText.contextMenuBuilder] or
/// `SelectionArea.contextMenuBuilder`.
class BrutalTextSelectionToolbar extends StatelessWidget {
  /// Creates a toolbar at [anchors] with [buttonItems].
  const BrutalTextSelectionToolbar({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where to place the toolbar.
  final TextSelectionToolbarAnchors anchors;

  /// The actions to show.
  final List<ContextMenuButtonItem> buttonItems;

  static String _labelFor(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) {
      return item.label!;
    }
    final WidgetsLocalizations l = WidgetsLocalizations.of(context);
    return switch (item.type) {
      ContextMenuButtonType.cut => l.cutButtonLabel,
      ContextMenuButtonType.copy => l.copyButtonLabel,
      ContextMenuButtonType.paste => l.pasteButtonLabel,
      ContextMenuButtonType.selectAll => l.selectAllButtonLabel,
      ContextMenuButtonType.lookUp => l.lookUpButtonLabel,
      ContextMenuButtonType.searchWeb => l.searchWebButtonLabel,
      ContextMenuButtonType.share => l.shareButtonLabel,
      ContextMenuButtonType.delete => 'Delete',
      ContextMenuButtonType.liveTextInput => 'Scan text',
      ContextMenuButtonType.custom => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (buttonItems.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = BrutalistTheme.of(context);
    final double top = MediaQuery.paddingOf(context).top + theme.spacing;
    const double gap = 10;
    final Offset above = anchors.primaryAnchor - const Offset(0, gap);
    final Offset below =
        (anchors.secondaryAnchor ?? anchors.primaryAnchor) +
        const Offset(0, gap);
    return Padding(
      padding: EdgeInsets.fromLTRB(theme.spacing, top, theme.spacing, 0),
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: above - Offset(theme.spacing, top),
          anchorBelow: below - Offset(theme.spacing, top),
          fitsAbove: above.dy - top >= theme.controlHeight,
        ),
        child: BrutalBox(
          color: theme.colors.surface,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < buttonItems.length; i++)
                _ToolbarButton(
                  label: _labelFor(context, buttonItems[i]),
                  onPressed: buttonItems[i].onPressed,
                  divider: i > 0,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.label,
    required this.onPressed,
    required this.divider,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Semantics(
      button: true,
      child: BrutalPressable(
        onPressed: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed);
          return Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(horizontal: theme.spacing * 1.5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? theme.colors.primary : null,
              border: divider ? BorderDirectional(start: theme.border) : null,
            ),
            child: Text(
              label,
              style: theme.textStyles.label.copyWith(
                fontSize: 14,
                color: active ? theme.colors.onTone : theme.colors.ink,
              ),
            ),
          );
        },
      ),
    );
  }
}
