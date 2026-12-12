import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import 'panels.dart';

/// A [WidgetsApp] for the shared widgets.
///
/// Installs [theme] and the global [density], paints the kit's page
/// background, and sets the default text and selection styles. Switching
/// kits is a matter of passing a different [theme]; the app rebuilds in
/// place, keeping all of its state.
class KitApp extends StatelessWidget {
  /// Creates an app.
  const KitApp({
    super.key,
    required this.theme,
    this.density = KitDensity.standard,
    this.title = '',
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.navigatorKey,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
  });

  /// The kit to paint with.
  final KitThemeData theme;

  /// The global density. The same for every kit.
  final KitDensity density;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String title;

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
    final KitMetrics metrics = KitMetrics(density: density);
    return KitMetricsScope(
      metrics: metrics,
      child: KitTheme(
        data: theme,
        child: WidgetsApp(
          title: title,
          color: theme.colors.primary,
          home: home,
          routes: routes,
          navigatorKey: navigatorKey,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          supportedLocales: supportedLocales,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          textStyle: theme.typography.style(
            metrics,
            KitTextSize.sm,
            color: theme.colors.foreground,
          ),
          pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
            return PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext context, _, _) => builder(context),
              transitionDuration: theme.motion.normal,
              reverseTransitionDuration: theme.motion.normal,
              transitionsBuilder:
                  (
                    BuildContext context,
                    Animation<double> animation,
                    _,
                    Widget child,
                  ) => FadeTransition(opacity: animation, child: child),
            );
          },
          builder: (BuildContext context, Widget? child) {
            final KitThemeData t = KitTheme.of(context);
            return DefaultSelectionStyle(
              cursorColor: t.colors.ring,
              selectionColor: t.colors.selection,
              child: KitSurface(
                part: KitPart.page,
                child: KitToaster(child: child ?? const SizedBox.expand()),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<KitThemeData>('theme', theme))
      ..add(EnumProperty<KitDensity>('density', density));
  }
}
