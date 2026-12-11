import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A square, always-visible scrollbar: an ink thumb in a hairline gutter.
///
/// It never fades in or out. Wrap any scrollable with it, passing the same
/// [controller] to both.
class EinkScrollbar extends StatelessWidget {
  /// Creates a scrollbar for [child].
  const EinkScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thickness = 8,
  });

  /// The scrollable.
  final Widget child;

  /// The scrollable's controller.
  final ScrollController? controller;

  /// Thumb thickness.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      thickness: thickness,
      radius: Radius.zero,
      thumbColor: theme.ink,
      trackColor: theme.paper,
      trackBorderColor: theme.ink,
      crossAxisMargin: 2,
      mainAxisMargin: 2,
      minThumbLength: 32,
      fadeDuration: Duration.zero,
      timeToFade: Duration.zero,
      pressDuration: Duration.zero,
      child: child,
    );
  }
}

/// Scroll behaviour for e-ink: no overscroll glow or stretch, clamping
/// physics, mouse and trackpad drag enabled, and no automatic scrollbars
/// (use [EinkScrollbar] explicitly).
class EinkScrollBehavior extends ScrollBehavior {
  /// Creates the behaviour.
  const EinkScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}
