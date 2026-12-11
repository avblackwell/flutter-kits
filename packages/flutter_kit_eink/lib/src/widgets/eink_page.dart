import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/eink_glyph.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_button.dart';
import 'eink_progress.dart';

/// A page header: title and optional subtitle between actions, over a
/// double rule.
class EinkMasthead extends StatelessWidget {
  /// Creates a masthead.
  const EinkMasthead({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
  });

  /// The page title.
  final String title;

  /// Small italic line under the title.
  final String? subtitle;

  /// Widget before the title, such as a back button.
  final Widget? leading;

  /// Widgets after the title.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.unit * 2,
            vertical: theme.unit,
          ),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                SizedBox(width: theme.unit),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.typography.headline.copyWith(
                          color: theme.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.typography.caption.copyWith(
                            color: theme.faintInk,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
        Container(height: theme.ruleWidth, color: theme.ink),
        const SizedBox(height: 2),
        Container(height: theme.hairlineWidth, color: theme.ink),
      ],
    );
  }
}

/// The basic page layout: paper background, optional masthead, a body and an
/// optional footer, inside the safe area.
class EinkPage extends StatelessWidget {
  /// Creates a page.
  const EinkPage({super.key, required this.body, this.masthead, this.footer});

  /// Header, usually an [EinkMasthead].
  final Widget? masthead;

  /// Page content.
  final Widget body;

  /// Footer, such as a [EinkPageIndicator] or a toolbar.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return ColoredBox(
      color: theme.paper,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ?masthead,
            Expanded(child: body),
            if (footer != null) ...<Widget>[
              Container(height: theme.hairlineWidth, color: theme.ink),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Paged content, turned a whole page at a time like a book.
///
/// Swiping, the previous and next buttons, and the arrow and Page Up/Down
/// keys turn pages instantly: no slide, which would ghost on an e-ink panel.
class EinkPager extends StatefulWidget {
  /// Creates a pager over [pageCount] pages built by [itemBuilder].
  const EinkPager({
    super.key,
    required this.pageCount,
    required this.itemBuilder,
    this.initialPage = 0,
    this.onPageChanged,
    this.previousLabel = 'Previous page',
    this.nextLabel = 'Next page',
  }) : assert(pageCount > 0);

  /// Number of pages.
  final int pageCount;

  /// Builds page `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// The first page shown.
  final int initialPage;

  /// Called after the page changes.
  final ValueChanged<int>? onPageChanged;

  /// Accessible label for the previous button.
  final String previousLabel;

  /// Accessible label for the next button.
  final String nextLabel;

  @override
  State<EinkPager> createState() => _EinkPagerState();
}

class _EinkPagerState extends State<EinkPager> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage,
  );
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    final int p = page.clamp(0, widget.pageCount - 1);
    if (p == _page) {
      return;
    }
    _controller.jumpToPage(p);
  }

  void _onSettled(int p) {
    setState(() => _page = p);
    widget.onPageChanged?.call(p);
  }

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _goTo(_page + 1),
        const SingleActivator(LogicalKeyboardKey.pageDown): () =>
            _goTo(_page + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _goTo(_page - 1),
        const SingleActivator(LogicalKeyboardKey.pageUp): () =>
            _goTo(_page - 1),
      },
      child: Focus(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: NotificationListener<ScrollEndNotification>(
                onNotification: (_) {
                  final int p = (_controller.page ?? _page.toDouble()).round();
                  if (p != _page) {
                    _onSettled(p);
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.pageCount,
                  physics: const _InstantPagePhysics(),
                  onPageChanged: (int p) {
                    if (p != _page) {
                      _onSettled(p);
                    }
                  },
                  itemBuilder: widget.itemBuilder,
                ),
              ),
            ),
            Container(height: theme.hairlineWidth, color: theme.ink),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.unit,
                vertical: theme.unit / 2,
              ),
              child: Row(
                children: <Widget>[
                  EinkIconButton(
                    glyph: EinkGlyphs.chevronLeft,
                    semanticLabel: widget.previousLabel,
                    onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
                  ),
                  Expanded(
                    child: Center(
                      child: EinkPageIndicator(
                        current: _page,
                        count: widget.pageCount,
                      ),
                    ),
                  ),
                  EinkIconButton(
                    glyph: EinkGlyphs.chevronRight,
                    semanticLabel: widget.nextLabel,
                    onPressed: _page < widget.pageCount - 1
                        ? () => _goTo(_page + 1)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page physics that settle a swipe immediately instead of animating the
/// remaining distance.
class _InstantPagePhysics extends PageScrollPhysics {
  const _InstantPagePhysics({super.parent});

  @override
  _InstantPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _InstantPagePhysics(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final Simulation? sim = super.createBallisticSimulation(position, velocity);
    if (sim == null) {
      return null;
    }
    final double target = sim.x(double.infinity);
    return _JumpSimulation(target);
  }
}

class _JumpSimulation extends Simulation {
  _JumpSimulation(this.target);

  final double target;

  @override
  double x(double time) => target;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => true;
}
