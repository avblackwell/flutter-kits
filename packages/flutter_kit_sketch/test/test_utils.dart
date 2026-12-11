import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';

/// Wraps [child] in the minimum app scaffolding the kit needs.
Widget harness(Widget child, {SketchThemeData? theme}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
    home: SketchScope(
      data: theme ?? const SketchThemeData.paper(),
      child: Center(child: child),
    ),
  );
}
