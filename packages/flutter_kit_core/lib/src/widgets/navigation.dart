import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/anchored.dart';
import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';
import 'display.dart';

/// One step in a [KitBreadcrumb] trail.
@immutable
class KitBreadcrumbItem {
  /// Creates a breadcrumb step.
  const KitBreadcrumbItem({required this.label, this.onPressed});

  /// The step's text.
  final String label;

  /// Called to navigate to this step. Null for the current page.
  final VoidCallback? onPressed;
}

/// A trail of links showing where the current page sits.
///
/// The last item is the current page and is not a link.
class KitBreadcrumb extends StatelessWidget {
  /// Creates a breadcrumb trail.
  const KitBreadcrumb({super.key, required this.items});

  /// The steps, from the top level down to the current page.
  final List<KitBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      role: SemanticsRole.navigation,
      label: 'Breadcrumb',
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: metrics.spaceXs,
        runSpacing: metrics.spaceXs,
        children: <Widget>[
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0)
              KitIcon(
                rtl ? KitGlyph.chevronLeft : KitGlyph.chevronRight,
                size: metrics.iconSize(KitControlSize.sm),
                color: KitText.mutedColor(context),
              ),
            if (i == items.length - 1 || items[i].onPressed == null)
              KitText(
                items[i].label,
                muted: i != items.length - 1,
                weight: i == items.length - 1
                    ? KitFontWeight.medium
                    : KitFontWeight.regular,
              )
            else
              KitLink(label: items[i].label, onPressed: items[i].onPressed),
          ],
        ],
      ),
    );
  }
}

/// Page buttons with previous and next, collapsing long runs into "…".
class KitPagination extends StatelessWidget {
  /// Creates a pagination control for pages 1 to [pageCount].
  const KitPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.siblings = 1,
    this.semanticLabel = 'Pagination',
  }) : assert(page >= 1 && page <= pageCount);

  /// The current page, starting at 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page the user picks.
  final ValueChanged<int> onChanged;

  /// How many pages to show on each side of the current one.
  final int siblings;

  /// The name of this navigation landmark. Give each pagination on a
  /// screen its own name.
  final String semanticLabel;

  /// The page numbers to show, with null for a gap.
  @visibleForTesting
  List<int?> get visiblePages {
    final Set<int> shown = <int>{
      1,
      pageCount,
      for (int p = page - siblings; p <= page + siblings; p++)
        if (p >= 1 && p <= pageCount) p,
    };
    final List<int> sorted = shown.toList()..sort();
    final List<int?> out = <int?>[];
    for (int i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) {
        out.add(sorted[i] - sorted[i - 1] == 2 ? sorted[i] - 1 : null);
      }
      out.add(sorted[i]);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double side = metrics.controlHeight(KitControlSize.md);
    return Semantics(
      role: SemanticsRole.navigation,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spaceXs,
        children: <Widget>[
          KitIconButton(
            onPressed: page > 1 ? () => onChanged(page - 1) : null,
            icon: KitIcon(rtl ? KitGlyph.chevronRight : KitGlyph.chevronLeft),
            semanticLabel: 'Previous page',
          ),
          for (final int? p in visiblePages)
            if (p == null)
              SizedBox.square(
                dimension: side,
                child: const Center(child: KitIcon(KitGlyph.ellipsis)),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: side),
                child: Semantics(
                  selected: p == page,
                  child: KitButton(
                    onPressed: () => onChanged(p),
                    label: '$p',
                    variant: p == page
                        ? KitButtonVariant.outline
                        : KitButtonVariant.ghost,
                  ),
                ),
              ),
          KitIconButton(
            onPressed: page < pageCount ? () => onChanged(page + 1) : null,
            icon: KitIcon(rtl ? KitGlyph.chevronLeft : KitGlyph.chevronRight),
            semanticLabel: 'Next page',
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount));
  }
}

/// One entry of a [KitNavigationMenu]: either a link or a panel.
@immutable
class KitNavigationEntry {
  /// An entry that navigates when pressed.
  const KitNavigationEntry.link({required this.label, required this.onPressed})
    : contentBuilder = null,
      width = null;

  /// An entry that opens a panel built by [contentBuilder].
  const KitNavigationEntry.panel({
    required this.label,
    required this.contentBuilder,
    this.width,
  }) : onPressed = null;

  /// The entry's text.
  final String label;

  /// For a link, what to do when pressed.
  final VoidCallback? onPressed;

  /// For a panel, builds its content.
  final WidgetBuilder? contentBuilder;

  /// For a panel, its width. Defaults to [KitMetrics.popoverWidth].
  final double? width;
}

/// A site navigation bar: links, and entries that open a panel of links.
class KitNavigationMenu extends StatelessWidget {
  /// Creates a navigation menu.
  const KitNavigationMenu({
    super.key,
    required this.entries,
    this.semanticLabel = 'Main',
  });

  /// The entries, in order.
  final List<KitNavigationEntry> entries;

  /// The name of this navigation landmark.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      role: SemanticsRole.navigation,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spaceXs,
        children: <Widget>[
          for (final KitNavigationEntry e in entries)
            if (e.contentBuilder == null)
              KitButton(
                onPressed: e.onPressed,
                label: e.label,
                variant: KitButtonVariant.ghost,
              )
            else
              _NavigationPanelButton(entry: e),
        ],
      ),
    );
  }
}

class _NavigationPanelButton extends StatefulWidget {
  const _NavigationPanelButton({required this.entry});

  final KitNavigationEntry entry;

  @override
  State<_NavigationPanelButton> createState() => _NavigationPanelButtonState();
}

class _NavigationPanelButtonState extends State<_NavigationPanelButton> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          KitAnchoredLayout(
            anchor: info.anchorRect,
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: FocusScope(
                child: KitPanel(
                  width: widget.entry.width ?? metrics.popoverWidth,
                  child: Builder(builder: widget.entry.contentBuilder!),
                ),
              ),
            ),
          ),
      builder: (BuildContext context, MenuController controller, _) =>
          Semantics(
            expanded: controller.isOpen,
            child: KitButton(
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              label: widget.entry.label,
              variant: KitButtonVariant.ghost,
              trailing: KitIcon(
                controller.isOpen ? KitGlyph.chevronUp : KitGlyph.chevronDown,
              ),
            ),
          ),
    );
  }
}

/// One entry in a [KitSidebar] group.
@immutable
class KitSidebarItem {
  /// Creates a sidebar entry.
  const KitSidebarItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.selected = false,
    this.badge,
  });

  /// The entry's text.
  final String label;

  /// Called when the entry is chosen.
  final VoidCallback? onPressed;

  /// An optional leading icon.
  final Widget? icon;

  /// Whether this is the current page.
  final bool selected;

  /// An optional count or tag at the end.
  final String? badge;
}

/// A titled group of entries in a [KitSidebar].
@immutable
class KitSidebarGroup {
  /// Creates a sidebar group.
  const KitSidebarGroup({this.label, required this.items});

  /// An optional heading.
  final String? label;

  /// The entries.
  final List<KitSidebarItem> items;
}

/// A vertical navigation panel, [KitMetrics.sidebarWidth] wide.
///
/// Give it a height (for example by placing it in a `Row` that fills the
/// screen). [header] and [footer] stay put while the groups scroll.
class KitSidebar extends StatelessWidget {
  /// Creates a sidebar.
  const KitSidebar({
    super.key,
    required this.groups,
    this.header,
    this.footer,
    this.semanticLabel = 'Sidebar',
  });

  /// The groups of entries.
  final List<KitSidebarGroup> groups;

  /// An optional widget at the top, such as the app's name.
  final Widget? header;

  /// An optional widget at the bottom, such as the signed-in user.
  final Widget? footer;

  /// The name of this navigation landmark.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      role: SemanticsRole.navigation,
      label: semanticLabel,
      explicitChildNodes: true,
      child: SizedBox(
        width: metrics.sidebarWidth,
        child: KitSurface(
          part: KitPart.sidebar,
          child: Padding(
            padding: EdgeInsets.all(metrics.spaceSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spaceSm,
              children: <Widget>[
                if (header != null)
                  Padding(
                    padding: EdgeInsets.all(metrics.spaceSm),
                    child: header,
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spaceLg,
                      children: <Widget>[
                        for (final KitSidebarGroup g in groups)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 2,
                            children: <Widget>[
                              if (g.label != null)
                                SizedBox(
                                  height: metrics.navItemHeight,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: metrics.spaceSm,
                                    ),
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: KitText(
                                        g.label!,
                                        size: KitTextSize.xs,
                                        weight: KitFontWeight.medium,
                                        muted: true,
                                      ),
                                    ),
                                  ),
                                ),
                              for (final KitSidebarItem item in g.items)
                                _SidebarEntry(item: item),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                if (footer != null)
                  Padding(
                    padding: EdgeInsets.all(metrics.spaceSm),
                    child: footer,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarEntry extends StatelessWidget {
  const _SidebarEntry({required this.item});

  final KitSidebarItem item;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      button: true,
      selected: item.selected,
      child: KitPressable(
        onPressed: item.onPressed,
        selected: item.selected,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.navItem,
          states: states,
          weight: item.selected ? KitFontWeight.medium : KitFontWeight.regular,
          iconSize: metrics.iconSize(KitControlSize.sm),
          child: SizedBox(
            height: metrics.navItemHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
              child: Row(
                spacing: metrics.spaceSm,
                children: <Widget>[
                  ?item.icon,
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (item.badge != null)
                    KitText(item.badge!, size: KitTextSize.xs, muted: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
