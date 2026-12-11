import 'package:flutter/widgets.dart';

import '../theme/retro95_theme.dart';

/// A [WidgetsApp] preconfigured for the Retro95 kit.
///
/// It needs no Material or Cupertino dependency: it installs a
/// [Retro95Theme], the kit's default text style, and instant (unanimated)
/// page transitions, as a 1990s desktop would.
class Retro95App extends StatelessWidget {
  /// Creates a Retro95 application.
  const Retro95App({
    super.key,
    this.title = '',
    this.theme,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.navigatorKey,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
  });

  /// Window / task switcher title.
  final String title;

  /// The theme. Defaults to [Retro95ThemeData.classic].
  final Retro95ThemeData? theme;

  /// The first screen.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// {@macro flutter.widgets.widgetsApp.navigatorKey}
  final GlobalKey<NavigatorState>? navigatorKey;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData data = theme ?? Retro95Theme.fallback;
    return AnimatedRetro95Theme(
      data: data,
      child: WidgetsApp(
        title: title,
        color: data.activeTitleStart,
        home: home,
        routes: routes,
        navigatorKey: navigatorKey,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: supportedLocales,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        textStyle: data.textStyle,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            ),
        builder: (BuildContext context, Widget? child) {
          // Re-read the (possibly animating) theme below WidgetsApp.
          final Retro95ThemeData t = Retro95Theme.of(context);
          return DefaultTextStyle(
            style: t.textStyle,
            child: DefaultSelectionStyle(
              cursorColor: t.text,
              selectionColor: t.selection,
              child: ColoredBox(color: t.desktop, child: child),
            ),
          );
        },
      ),
    );
  }
}
