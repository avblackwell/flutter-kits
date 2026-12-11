import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] inside a minimal [WidgetsApp] with a [CyberTheme].
Future<void> pumpCyber(
  WidgetTester tester,
  Widget child, {
  CyberThemeData theme = CyberThemeData.neon,
  bool disableAnimations = false,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return tester.pumpWidget(
    CyberTheme(
      data: theme,
      child: WidgetsApp(
        color: theme.primary,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            ),
        builder: (BuildContext context, Widget? navigator) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: Directionality(
            textDirection: textDirection,
            child: navigator!,
          ),
        ),
        home: Center(child: child),
      ),
    ),
  );
}
