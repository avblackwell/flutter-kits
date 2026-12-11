import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_scrollbar.dart';

/// A [WidgetsApp] configured for the e-ink kit: an [EinkTheme] above every
/// route, page changes with no transition, and [EinkScrollBehavior].
///
/// Using it is optional. Any app can instead place an [EinkTheme] high in its
/// tree.
class EinkApp extends StatelessWidget {
  /// Creates an app.
  const EinkApp({
    super.key,
    this.title = '',
    required this.theme,
    this.nightTheme,
    this.useNight = false,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.navigatorKey,
    this.locale,
    this.debugShowCheckedModeBanner = true,
  });

  /// App title for the OS task switcher.
  final String title;

  /// The day theme.
  final EinkThemeData theme;

  /// The night theme, used when [useNight] is true.
  final EinkThemeData? nightTheme;

  /// Whether to use [nightTheme].
  final bool useNight;

  /// The first screen.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// The initial route name.
  final String? initialRoute;

  /// Route factory for unnamed routes.
  final RouteFactory? onGenerateRoute;

  /// Navigator key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Locale override.
  final Locale? locale;

  /// Shows the debug banner.
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData active = useNight
        ? (nightTheme ?? EinkThemeData.night())
        : theme;
    return ScrollConfiguration(
      behavior: const EinkScrollBehavior(),
      child: WidgetsApp(
        title: title,
        color: active.ink,
        home: home,
        routes: routes,
        initialRoute: initialRoute,
        onGenerateRoute: onGenerateRoute,
        navigatorKey: navigatorKey,
        locale: locale,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        textStyle: active.typography.body.copyWith(color: active.ink),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            ),
        builder: (BuildContext context, Widget? child) => EinkTheme(
          data: active,
          child: ColoredBox(
            color: active.paper,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
