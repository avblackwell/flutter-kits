import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

/// Hosts [child] in a minimal widgets-only app with a Navigator and Overlay,
/// so dialogs and menus work in tests.
Widget host(
  Widget child, {
  IndustrialThemeData? theme,
  bool disableAnimations = false,
}) {
  final IndustrialThemeData data = theme ?? IndustrialThemeData.dark();
  return MediaQuery(
    data: MediaQueryData(
      disableAnimations: disableAnimations,
      size: const Size(1200, 900),
    ),
    child: WidgetsApp(
      color: data.accent,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      builder: (BuildContext context, Widget? nav) => IndustrialThemeScope(
        data: data,
        duration: Duration.zero,
        child: nav!,
      ),
      home: ColoredBox(
        color: data.panel,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(padding: const EdgeInsets.all(24), child: child),
        ),
      ),
    ),
  );
}
