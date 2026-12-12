import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/anchored.dart';
import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'display.dart';
import 'input.dart';
import 'overlays.dart';

/// One action in a [KitCommand] list.
@immutable
class KitCommandItem {
  /// Creates a command.
  const KitCommandItem({
    required this.label,
    required this.onSelected,
    this.leading,
    this.shortcut,
    this.keywords = const <String>[],
  });

  /// The command's text, also what the search matches.
  final String label;

  /// Called when the command is chosen.
  final VoidCallback onSelected;

  /// An optional icon before the label.
  final Widget? leading;

  /// An optional shortcut hint, shown as [KitKbd] keys.
  final String? shortcut;

  /// Extra words the search also matches.
  final List<String> keywords;

  bool _matches(String query) {
    if (query.isEmpty) {
      return true;
    }
    final String q = query.toLowerCase();
    return label.toLowerCase().contains(q) ||
        keywords.any((String k) => k.toLowerCase().contains(q));
  }
}

/// A titled group of commands in a [KitCommand] list.
@immutable
class KitCommandGroup {
  /// Creates a group.
  const KitCommandGroup({this.heading, required this.items});

  /// An optional heading.
  final String? heading;

  /// The commands.
  final List<KitCommandItem> items;
}

/// A searchable list of commands, driven from the keyboard.
///
/// Type to filter; the up and down arrows move the highlight and Enter runs
/// the highlighted command. Put it in a [KitPanel], a card, or open it as a
/// palette with [showKitCommandPalette].
class KitCommand extends StatefulWidget {
  /// Creates a command list.
  const KitCommand({
    super.key,
    required this.groups,
    this.placeholder = 'Type a command or search…',
    this.emptyText = 'No results found.',
    this.maxVisibleRows = 8,
    this.autofocus = true,
  });

  /// The commands, in groups.
  final List<KitCommandGroup> groups;

  /// Hint in the search field.
  final String placeholder;

  /// Text shown when nothing matches.
  final String emptyText;

  /// How many rows show before the list scrolls.
  final int maxVisibleRows;

  /// Whether the search field takes focus when shown.
  final bool autofocus;

  @override
  State<KitCommand> createState() => _KitCommandState();
}

class _KitCommandState extends State<KitCommand> {
  final TextEditingController _query = TextEditingController();
  int _highlight = 0;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    // The controller also notifies on selection and composing changes; only
    // a new query moves the highlight back to the top.
    _query.addListener(() {
      if (_query.text != _lastQuery) {
        _lastQuery = _query.text;
        setState(() => _highlight = 0);
      }
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<(String?, List<KitCommandItem>)> get _visible =>
      <(String?, List<KitCommandItem>)>[
        for (final KitCommandGroup g in widget.groups)
          if (g.items.any((KitCommandItem i) => i._matches(_query.text)))
            (
              g.heading,
              g.items
                  .where((KitCommandItem i) => i._matches(_query.text))
                  .toList(),
            ),
      ];

  // Reads the state at call time, so a key press that lands before the
  // next frame still runs the item it highlighted.
  void _runHighlighted() {
    final List<KitCommandItem> flat = <KitCommandItem>[
      for (final (_, List<KitCommandItem> items) in _visible) ...items,
    ];
    if (flat.isNotEmpty) {
      flat[_highlight.clamp(0, flat.length - 1)].onSelected();
    }
  }

  void _move(int delta, int count) {
    if (count == 0) {
      return;
    }
    setState(() => _highlight = (_highlight + delta) % count);
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final List<(String?, List<KitCommandItem>)> groups = _visible;
    final List<KitCommandItem> flat = <KitCommandItem>[
      for (final (_, List<KitCommandItem> items) in groups) ...items,
    ];
    final int highlight = flat.isEmpty
        ? -1
        : _highlight.clamp(0, flat.length - 1);
    int index = 0;
    final List<Widget> rows = <Widget>[];
    for (final (String? heading, List<KitCommandItem> items) in groups) {
      if (rows.isNotEmpty) {
        rows.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: metrics.spaceXs),
            child: const KitSeparator(),
          ),
        );
      }
      if (heading != null) {
        rows.add(
          SizedBox(
            height: metrics.menuItemHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: KitText(
                  heading,
                  size: KitTextSize.xs,
                  weight: KitFontWeight.medium,
                  muted: true,
                ),
              ),
            ),
          ),
        );
      }
      for (final KitCommandItem item in items) {
        final int i = index++;
        rows.add(
          _CommandRow(
            item: item,
            highlighted: i == highlight,
            onHover: () => setState(() => _highlight = i),
          ),
        );
      }
    }

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowDown): _MoveIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _MoveIntent(-1),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _MoveIntent: CallbackAction<_MoveIntent>(
            onInvoke: (_MoveIntent intent) => _move(intent.delta, flat.length),
          ),
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spaceSm,
          children: <Widget>[
            KitInput(
              controller: _query,
              placeholder: widget.placeholder,
              autofocus: widget.autofocus,
              semanticLabel: widget.placeholder,
              leading: const KitIcon(KitGlyph.search),
              onSubmitted: (_) => _runHighlighted(),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: metrics.menuItemHeight * widget.maxVisibleRows,
              ),
              child: flat.isEmpty
                  ? SizedBox(
                      height: metrics.menuItemHeight * 2,
                      child: Center(
                        child: KitText(widget.emptyText, muted: true),
                      ),
                    )
                  : SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: rows,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.delta);
  final int delta;
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({
    required this.item,
    required this.highlighted,
    required this.onHover,
  });

  final KitCommandItem item;
  final bool highlighted;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: Semantics(
        button: true,
        selected: highlighted,
        child: KitPressable(
          onPressed: item.onSelected,
          canRequestFocus: false,
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: KitPart.menuItem,
                states: <WidgetState>{
                  if (highlighted) WidgetState.hovered,
                  if (states.contains(WidgetState.pressed)) WidgetState.pressed,
                },
                iconSize: metrics.iconSize(KitControlSize.sm),
                child: SizedBox(
                  height: metrics.menuItemHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
                    child: Row(
                      spacing: metrics.spaceSm,
                      children: <Widget>[
                        if (item.leading != null)
                          SizedBox.square(
                            dimension: metrics.iconSize(KitControlSize.sm),
                            child: Center(child: item.leading),
                          ),
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.shortcut != null) KitKbd(item.shortcut!),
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

/// Opens a [KitCommand] palette in a dialog. Choosing a command closes the
/// palette first, then runs it.
Future<void> showKitCommandPalette({
  required BuildContext context,
  required List<KitCommandGroup> groups,
  String placeholder = 'Type a command or search…',
  String emptyText = 'No results found.',
}) {
  return showKitDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      final KitMetrics metrics = KitMetricsScope.of(dialogContext);
      List<KitCommandItem> wrap(List<KitCommandItem> items) => <KitCommandItem>[
        for (final KitCommandItem item in items)
          KitCommandItem(
            label: item.label,
            leading: item.leading,
            shortcut: item.shortcut,
            keywords: item.keywords,
            onSelected: () {
              Navigator.of(dialogContext).pop();
              item.onSelected();
            },
          ),
      ];
      return Align(
        alignment: const Alignment(0, -0.5),
        child: Padding(
          padding: EdgeInsets.all(metrics.spaceLg),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: metrics.dialogWidth + 80),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              label: placeholder,
              explicitChildNodes: true,
              child: KitSurface(
                part: KitPart.dialog,
                child: Padding(
                  padding: EdgeInsets.all(metrics.spaceSm),
                  child: KitCommand(
                    placeholder: placeholder,
                    emptyText: emptyText,
                    groups: <KitCommandGroup>[
                      for (final KitCommandGroup g in groups)
                        KitCommandGroup(
                          heading: g.heading,
                          items: wrap(g.items),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A select with a search field: type to filter the options.
///
/// The trigger looks and sizes like a [KitSelect]; the list opens below it
/// at the same width.
class KitCombobox<T> extends StatefulWidget {
  /// Creates a combobox.
  const KitCombobox({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = 'Select…',
    this.searchPlaceholder = 'Search…',
    this.emptyText = 'No results found.',
    this.semanticLabel,
  });

  /// The chosen value, or null for none.
  final T? value;

  /// The choices.
  final List<KitOption<T>> options;

  /// Called with the chosen value. Null disables the combobox.
  final ValueChanged<T>? onChanged;

  /// Text shown when nothing is chosen.
  final String placeholder;

  /// Hint in the search field.
  final String searchPlaceholder;

  /// Text shown when nothing matches.
  final String emptyText;

  /// What the combobox picks, for screen readers.
  final String? semanticLabel;

  @override
  State<KitCombobox<T>> createState() => _KitComboboxState<T>();
}

class _KitComboboxState<T> extends State<KitCombobox<T>> {
  final MenuController _controller = MenuController();
  final FocusNode _triggerFocus = FocusNode(debugLabel: 'KitCombobox');

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    KitOption<T>? chosen;
    for (final KitOption<T> option in widget.options) {
      if (option.value == widget.value) {
        chosen = option;
      }
    }
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _triggerFocus,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          KitAnchoredLayout(
            anchor: info.anchorRect,
            matchAnchorWidth: true,
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: KitPanel(
                padding: EdgeInsets.all(metrics.menuPadding),
                child: KitCommand(
                  placeholder: widget.searchPlaceholder,
                  emptyText: widget.emptyText,
                  maxVisibleRows: 6,
                  groups: <KitCommandGroup>[
                    KitCommandGroup(
                      items: <KitCommandItem>[
                        for (final KitOption<T> option in widget.options)
                          KitCommandItem(
                            label: option.label,
                            leading: option.value == widget.value
                                ? const KitIcon(KitGlyph.check)
                                : const SizedBox(),
                            onSelected: () {
                              _controller.close();
                              _triggerFocus.requestFocus();
                              widget.onChanged?.call(option.value);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      builder: (BuildContext context, MenuController controller, _) =>
          Semantics(
            button: true,
            label: widget.semanticLabel,
            value: chosen?.label,
            expanded: controller.isOpen,
            enabled: widget.onChanged != null,
            child: KitPressable(
              focusNode: _triggerFocus,
              onPressed: widget.onChanged == null
                  ? null
                  : () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
              builder: (BuildContext context, Set<WidgetState> states) =>
                  KitSurface(
                    part: KitPart.input,
                    states: states,
                    child: SizedBox(
                      height: metrics.controlHeight(KitControlSize.md),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.spaceMd,
                        ),
                        child: Row(
                          spacing: metrics.spaceSm,
                          children: <Widget>[
                            Expanded(
                              child: KitText(
                                chosen?.label ?? widget.placeholder,
                                muted: chosen == null,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            KitIcon(
                              KitGlyph.sort,
                              size: metrics.iconSize(KitControlSize.md),
                              color: theme.colors.mutedForeground,
                            ),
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
