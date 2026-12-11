import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';

/// Hosts [child] in a widgets-only app with a clay theme, the way a real app
/// would, so focus, overlays and navigation all work.
Widget clayHost(Widget child, {ClayThemeData? theme}) {
  return WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
    home: ClayTheme(
      data: theme ?? ClayThemeData.light(),
      child: ClayBackground(
        child: Center(
          child: Padding(padding: const EdgeInsets.all(24), child: child),
        ),
      ),
    ),
  );
}
