import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';

/// Wraps [child] in a minimal app with a navigator, overlay and theme.
Widget harness(
  Widget child, {
  SkeuoThemeData theme = const SkeuoThemeData.saddle(),
}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) => builder(context),
        ),
    builder: (BuildContext context, Widget? navigator) =>
        SkeuoTheme(data: theme, child: navigator!),
    home: Center(child: child),
  );
}
