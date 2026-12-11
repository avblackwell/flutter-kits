import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';

/// Wraps [child] in the minimum app scaffolding the kit needs: a
/// [WidgetsApp] (for Directionality, MediaQuery, Navigator and Overlay) and
/// a [GlossyTheme].
Widget harness(Widget child, {GlossyThemeData? theme}) {
  return GlossyTheme(
    data: theme ?? GlossyThemeData.light(),
    child: WidgetsApp(
      color: const Color(0xFF1766C8),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Center(child: child),
      ),
    ),
  );
}
