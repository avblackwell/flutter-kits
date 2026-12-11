import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';

/// Wraps [child] in the minimum an app needs: directionality, media query,
/// a navigator and overlay (via [WidgetsApp]) and a brutalist theme.
Widget harness(Widget child, {BrutalistThemeData? theme}) {
  return BrutalistTheme(
    data: theme ?? BrutalistThemeData.light(),
    child: WidgetsApp(
      color: const Color(0xFFFFD23F),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    ),
  );
}
