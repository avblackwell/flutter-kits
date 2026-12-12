import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/anchored.dart';
import '../foundation/metrics.dart';

/// Builds the widget that opens a floating panel, given its [controller].
typedef KitAnchorBuilder =
    Widget Function(BuildContext context, MenuController controller);

/// A floating panel opened by a trigger, such as a button.
///
/// [builder] builds the trigger and receives the [MenuController] to open
/// or close the panel with. Tapping outside the panel or pressing Escape
/// closes it.
///
/// ```dart
/// KitPopover(
///   builder: (context, controller) => KitButton(
///     label: 'Open',
///     onPressed: controller.open,
///   ),
///   contentBuilder: (context) => const KitText('Hello'),
/// )
/// ```
class KitPopover extends StatefulWidget {
  /// Creates a popover.
  const KitPopover({
    super.key,
    required this.builder,
    required this.contentBuilder,
    this.width,
    this.controller,
    this.onOpen,
    this.onClose,
  });

  /// Builds the trigger.
  final KitAnchorBuilder builder;

  /// Builds the panel's content.
  final WidgetBuilder contentBuilder;

  /// The panel's width. Defaults to [KitMetrics.popoverWidth].
  final double? width;

  /// An optional controller. One is created if null.
  final MenuController? controller;

  /// Called when the panel opens.
  final VoidCallback? onOpen;

  /// Called when the panel closes.
  final VoidCallback? onClose;

  @override
  State<KitPopover> createState() => _KitPopoverState();
}

class _KitPopoverState extends State<KitPopover> {
  MenuController? _owned;

  MenuController get _controller =>
      widget.controller ?? (_owned ??= MenuController());

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return RawMenuAnchor(
      controller: _controller,
      onOpen: widget.onOpen,
      onClose: widget.onClose,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          KitAnchoredLayout(
            anchor: info.anchorRect,
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: FocusScope(
                child: KitPanel(
                  width: widget.width ?? metrics.popoverWidth,
                  child: Builder(builder: widget.contentBuilder),
                ),
              ),
            ),
          ),
      builder: (BuildContext context, MenuController controller, _) =>
          widget.builder(context, controller),
    );
  }
}

/// A preview card that appears while the pointer rests on [child] (or while
/// [child] has keyboard focus).
class KitHoverCard extends StatefulWidget {
  /// Creates a hover card.
  const KitHoverCard({
    super.key,
    required this.child,
    required this.contentBuilder,
    this.width,
    this.openDelay = const Duration(milliseconds: 500),
    this.closeDelay = const Duration(milliseconds: 200),
  });

  /// The widget that shows the card when hovered.
  final Widget child;

  /// Builds the card's content.
  final WidgetBuilder contentBuilder;

  /// The card's width. Defaults to [KitMetrics.popoverWidth].
  final double? width;

  /// How long the pointer must rest before the card opens.
  final Duration openDelay;

  /// How long the card stays after the pointer leaves.
  final Duration closeDelay;

  @override
  State<KitHoverCard> createState() => _KitHoverCardState();
}

class _KitHoverCardState extends State<KitHoverCard> {
  final MenuController _controller = MenuController();
  Timer? _timer;

  void _schedule(bool open) {
    _timer?.cancel();
    _timer = Timer(open ? widget.openDelay : widget.closeDelay, () {
      if (!mounted) {
        return;
      }
      if (open) {
        _controller.open();
      } else {
        _controller.close();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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
              child: MouseRegion(
                onEnter: (_) => _timer?.cancel(),
                onExit: (_) => _schedule(false),
                child: KitPanel(
                  width: widget.width ?? metrics.popoverWidth,
                  child: Builder(builder: widget.contentBuilder),
                ),
              ),
            ),
          ),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (bool focused) =>
            focused ? _controller.open() : _controller.close(),
        child: MouseRegion(
          onEnter: (_) => _schedule(true),
          onExit: (_) => _schedule(false),
          child: GestureDetector(
            onLongPress: _controller.open,
            child: widget.child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Duration>('openDelay', widget.openDelay),
    );
  }
}

/// Builds a panel's content, given the [MenuController] that can close it.
typedef KitPanelContentBuilder =
    Widget Function(BuildContext context, MenuController controller);

/// A trigger that opens a floating panel sized to its content.
///
/// Like [KitPopover], but [contentBuilder] receives the controller (so the
/// content can close the panel) and the panel hugs its content's width.
class KitPopoverAnchor extends StatefulWidget {
  /// Creates a popover anchor.
  const KitPopoverAnchor({
    super.key,
    required this.builder,
    required this.contentBuilder,
  });

  /// Builds the trigger.
  final KitAnchorBuilder builder;

  /// Builds the panel's content.
  final KitPanelContentBuilder contentBuilder;

  @override
  State<KitPopoverAnchor> createState() => _KitPopoverAnchorState();
}

class _KitPopoverAnchorState extends State<KitPopoverAnchor> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) =>
          KitAnchoredLayout(
            anchor: info.anchorRect,
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: FocusScope(
                child: IntrinsicWidth(
                  child: KitPanel(
                    child: widget.contentBuilder(context, _controller),
                  ),
                ),
              ),
            ),
          ),
      builder: (BuildContext context, MenuController controller, _) =>
          widget.builder(context, controller),
    );
  }
}
