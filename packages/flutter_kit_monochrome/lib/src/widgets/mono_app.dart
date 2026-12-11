import 'package:flutter/widgets.dart';

import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';

/// A minimal app shell for monochrome UIs, built on [WidgetsApp] so no
/// Material or Cupertino dependency is needed.
///
/// Applies [theme] above the navigator (so dialogs and menus inherit it),
/// paints the paper background, and uses instant page transitions.
class MonoApp extends StatelessWidget {
  /// Creates an app.
  const MonoApp({
    super.key,
    this.title = '',
    this.theme = const MonoThemeData(),
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.navigatorKey,
    this.debugShowCheckedModeBanner = true,
    this.locale,
  });

  /// Window / task-switcher title.
  final String title;

  /// Theme for the whole app.
  final MonoThemeData theme;

  /// The first screen.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// Initial named route.
  final String? initialRoute;

  /// Key for the root navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Shows the debug banner in debug builds.
  final bool debugShowCheckedModeBanner;

  /// Forced locale, if any.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MonoTheme(
      data: theme,
      child: WidgetsApp(
        title: title,
        color: theme.ink,
        textStyle: theme.bodyStyle,
        home: home,
        routes: routes,
        initialRoute: initialRoute,
        navigatorKey: navigatorKey,
        locale: locale,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (
                BuildContext context,
                Animation<double> _,
                Animation<double> _,
              ) => builder(context),
            ),
        builder: (BuildContext context, Widget? child) => ColoredBox(
          color: theme.paper,
          child: DefaultTextStyle(
            style: theme.bodyStyle,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
