import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';

/// Wraps [child] in a minimal app with a terminal theme.
Widget harness(Widget child, {TerminalThemeData? theme}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
        PageRouteBuilder<T>(
          settings: s,
          pageBuilder: (BuildContext c, _, _) => b(c),
        ),
    builder: (BuildContext context, Widget? nav) =>
        TerminalTheme(data: theme ?? TerminalThemeData.fallback(), child: nav!),
    home: Align(alignment: Alignment.topLeft, child: child),
  );
}
