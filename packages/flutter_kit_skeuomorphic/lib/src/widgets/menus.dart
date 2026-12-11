import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'glyphs.dart';
import 'pressable.dart';

/// Shows a paper pop-up menu anchored to the widget returned by [builder].
///
/// ```dart
/// SkeuoMenuAnchor(
///   menuChildren: <Widget>[
///     SkeuoMenuItem(onPressed: open, child: const Text('Open')),
///     const SkeuoMenuDivider(),
///     SkeuoMenuItem(onPressed: quit, child: const Text('Quit')),
///   ],
///   builder: (context, controller, child) => SkeuoButton(
///     onPressed: () =>
///         controller.isOpen ? controller.close() : controller.open(),
///     child: const Text('File'),
///   ),
/// )
/// ```
///
/// Built on [RawMenuAnchor], so taps outside and the Escape key close the
/// menu, and the arrow keys move between items.
class SkeuoMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const SkeuoMenuAnchor({
    super.key,
    required this.menuChildren,
    required this.builder,
    this.controller,
    this.minWidth = 180,
    this.semanticLabel,
    this.child,
  });

  /// Items shown in the menu, usually [SkeuoMenuItem]s and
  /// [SkeuoMenuDivider]s.
  final List<Widget> menuChildren;

  /// Builds the anchor; call `controller.open()` to show the menu.
  final RawMenuAnchorChildBuilder builder;

  /// An optional controller; one is created internally when null.
  final MenuController? controller;

  /// Minimum menu width.
  final double minWidth;

  /// Read by screen readers when the menu opens.
  final String? semanticLabel;

  /// Passed through to [builder].
  final Widget? child;

  @override
  State<SkeuoMenuAnchor> createState() => _SkeuoMenuAnchorState();
}

class _SkeuoMenuAnchorState extends State<SkeuoMenuAnchor> {
  MenuController? _internal;

  MenuController get _controller =>
      widget.controller ?? (_internal ??= MenuController());

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      builder: widget.builder,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        return Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _MenuLayout(info.anchorRect, info.position),
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: SkeuoMenuPanel(
                minWidth: widget.minWidth,
                semanticLabel: widget.semanticLabel,
                children: widget.menuChildren,
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchor, this.position);

  final Rect anchor;
  final Offset? position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(const EdgeInsets.all(8));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Offset? p = position;
    double x = p == null ? anchor.left : anchor.left + p.dx;
    double y = p == null ? anchor.bottom + 6 : anchor.top + p.dy;
    if (y + childSize.height > size.height - 8) {
      y = math.max(8, anchor.top - childSize.height - 6);
    }
    x = x.clamp(8, math.max(8, size.width - childSize.width - 8)).toDouble();
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.position != position;
}

/// The paper card that holds menu items. Used by [SkeuoMenuAnchor]; also
/// usable on its own, for example as a static context menu.
class SkeuoMenuPanel extends StatelessWidget {
  /// Creates a menu panel.
  const SkeuoMenuPanel({
    super.key,
    required this.children,
    this.minWidth = 180,
    this.semanticLabel,
  });

  /// The items.
  final List<Widget> children;

  /// Minimum width.
  final double minWidth;

  /// Read by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    const BorderRadius radius = BorderRadius.all(Radius.circular(4));
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.9, end: 1),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: ((t - 0.9) * 10).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: t,
          alignment: Alignment.topLeft,
          child: child,
        ),
      ),
      child: Semantics(
        container: true,
        role: SemanticsRole.menu,
        label: semanticLabel,
        explicitChildNodes: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: raisedShadows(theme, elevation: 1.4),
            ),
            child: CustomPaint(
              painter: PaperPainter(theme: theme, borderRadius: radius),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: IntrinsicWidth(
                  child: FocusTraversalGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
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
}

/// A row in a [SkeuoMenuPanel]. Selecting it closes the enclosing menu.
class SkeuoMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const SkeuoMenuItem({
    super.key,
    required this.onPressed,
    required this.child,
    this.leading,
    this.trailing,
    this.closeOnActivate = true,
    this.autofocus = false,
  });

  /// Called when the item is chosen. When null the item is disabled.
  final VoidCallback? onPressed;

  /// The caption.
  final Widget child;

  /// Optional widget before the caption, such as a `SkeuoIcon`.
  final Widget? leading;

  /// Optional widget after the caption, such as a shortcut hint.
  final Widget? trailing;

  /// Whether choosing the item closes the menu.
  final bool closeOnActivate;

  /// Whether to request focus when the menu opens.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final VoidCallback? pressed = onPressed;
    final bool enabled = pressed != null;
    return Semantics(
      container: true,
      role: SemanticsRole.menuItem,
      enabled: enabled,
      child: SkeuoPressable(
        autofocus: autofocus,
        onPressed: pressed == null
            ? null
            : () {
                if (closeOnActivate) {
                  MenuController.maybeOf(context)?.close();
                }
                pressed();
              },
        builder: (BuildContext context, Set<WidgetState> states, Widget? _) {
          final bool lit =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          final Color ink = enabled ? theme.ink : theme.inkMuted;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: lit
                  ? theme.highlighter
                  : theme.highlighter.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(3),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: ink, size: 16),
              child: DefaultTextStyle.merge(
                style: theme.bodyStyle.copyWith(color: ink),
                child: Row(
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: child),
                    if (trailing != null) ...<Widget>[
                      const SizedBox(width: 16),
                      DefaultTextStyle.merge(
                        style: theme.captionStyle.copyWith(
                          color: theme.inkMuted,
                        ),
                        child: trailing!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A hand-ruled line separating groups of menu items.
class SkeuoMenuDivider extends StatelessWidget {
  /// Creates a divider.
  const SkeuoMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        child: SizedBox(
          height: 1,
          child: ColoredBox(color: theme.paperRule.withValues(alpha: 0.8)),
        ),
      ),
    );
  }
}

/// One choice in a [SkeuoDropdown].
@immutable
class SkeuoDropdownItem<T> {
  /// Creates a choice.
  const SkeuoDropdownItem({required this.value, required this.label});

  /// The value selected by this choice.
  final T value;

  /// The caption.
  final String label;
}

/// A select field: a recessed slot showing the current choice that opens a
/// paper menu of [items].
class SkeuoDropdown<T> extends StatelessWidget {
  /// Creates a dropdown.
  const SkeuoDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.placeholder = 'Choose…',
    this.semanticLabel,
    this.width = 220,
  });

  /// The selected value, or null for none.
  final T? value;

  /// The choices.
  final List<SkeuoDropdownItem<T>> items;

  /// Called with the chosen value. When null the dropdown is disabled.
  final ValueChanged<T>? onChanged;

  /// Shown when [value] is null.
  final String placeholder;

  /// Read by screen readers.
  final String? semanticLabel;

  /// Width of the field.
  final double width;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final ValueChanged<T>? changed = onChanged;
    SkeuoDropdownItem<T>? selected;
    for (final SkeuoDropdownItem<T> item in items) {
      if (item.value == value) {
        selected = item;
      }
    }
    return SkeuoMenuAnchor(
      minWidth: width,
      semanticLabel: semanticLabel,
      menuChildren: <Widget>[
        for (final SkeuoDropdownItem<T> item in items)
          SkeuoMenuItem(
            autofocus: item.value == value,
            onPressed: changed == null ? null : () => changed(item.value),
            leading: SizedBox.square(
              dimension: 16,
              child: item.value == value
                  ? const SkeuoIcon(SkeuoGlyph.check)
                  : null,
            ),
            child: Text(item.label),
          ),
      ],
      builder: (BuildContext context, MenuController controller, Widget? _) {
        return Semantics(
          container: true,
          button: true,
          expanded: controller.isOpen,
          enabled: changed != null,
          label: semanticLabel,
          value: selected?.label,
          excludeSemantics: true,
          onTap: changed == null
              ? null
              : () =>
                    controller.isOpen ? controller.close() : controller.open(),
          child: SkeuoPressable(
            onPressed: changed == null
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
            builder:
                (
                  BuildContext context,
                  Set<WidgetState> states,
                  Widget? _,
                ) => SkeuoFocusRing(
                  visible: states.contains(WidgetState.focused),
                  borderRadius: BorderRadius.circular(theme.radius * 0.6 + 3),
                  child: SizedBox(
                    width: width,
                    child: CustomPaint(
                      painter: BrushedMetalPainter(
                        theme: theme,
                        borderRadius: BorderRadius.circular(theme.radius * 0.6),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                selected?.label ?? placeholder,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.bodyStyle.copyWith(
                                  color: selected == null
                                      ? theme.inkMuted
                                      : theme.ink,
                                ),
                              ),
                            ),
                            AnimatedRotation(
                              turns: controller.isOpen ? 0.5 : 0,
                              duration: const Duration(milliseconds: 150),
                              child: SkeuoIcon(
                                SkeuoGlyph.chevronDown,
                                color: theme.ink,
                                size: 18,
                              ),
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
}
