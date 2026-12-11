import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';

/// Wraps [child] in a minimal widgets-only app with a [GlassTheme], the same
/// way a real app would.
Widget glassApp(Widget child, {GlassThemeData? theme}) {
  final GlassThemeData data = theme ?? GlassThemeData.light();
  return WidgetsApp(
    color: data.accentColor,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
    builder: (BuildContext context, Widget? navigator) =>
        GlassTheme(data: data, child: navigator!),
    home: Center(child: child),
  );
}
