import 'package:flutter/widgets.dart';

import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A slim, rounded glass scrollbar for any scrollable [child].
///
/// Wraps the framework's [RawScrollbar], so the thumb can be dragged and the
/// track tapped. The thumb thickens while hovered or dragged.
class GlassScrollbar extends StatelessWidget {
  /// Creates a glass scrollbar.
  const GlassScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility,
    this.trackVisibility,
    this.notificationPredicate = defaultScrollNotificationPredicate,
  });

  /// The scrollable widget the scrollbar is attached to.
  final Widget child;

  /// The scroll controller of [child], if it has one.
  final ScrollController? controller;

  /// Whether the thumb stays visible while not scrolling.
  final bool? thumbVisibility;

  /// Whether the glass track is drawn behind the thumb.
  final bool? trackVisibility;

  /// Which scroll notifications this scrollbar listens to.
  final ScrollNotificationPredicate notificationPredicate;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: trackVisibility,
      notificationPredicate: notificationPredicate,
      thickness: 7,
      radius: const Radius.circular(4),
      trackRadius: const Radius.circular(5),
      crossAxisMargin: 3,
      mainAxisMargin: 6,
      minThumbLength: 36,
      thumbColor: theme.foregroundColor.withValues(alpha: 0.38),
      trackColor: theme.surfaceColor,
      trackBorderColor: theme.borderColor,
      fadeDuration: GlassTheme.motionOf(context),
      child: child,
    );
  }
}

/// A [ScrollBehavior] that uses [GlassScrollbar] on desktop and web, where
/// scrollbars are expected, and none on touch platforms.
///
/// Pass it to `WidgetsApp.scrollBehavior` or a [ScrollConfiguration].
class GlassScrollBehavior extends ScrollBehavior {
  /// Creates a glass scroll behavior.
  const GlassScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (getPlatform(context)) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return GlassScrollbar(controller: details.controller, child: child);
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
        return child;
    }
  }
}
