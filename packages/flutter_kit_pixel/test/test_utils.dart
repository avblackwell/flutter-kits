import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';

/// Wraps [child] in a minimal app with a [PixelTheme].
///
/// Animations are disabled by default so that blinking cursors and loading
/// bars settle, which lets tests use `pumpAndSettle`.
Widget pixelApp(
  Widget child, {
  PixelThemeData? theme,
  bool disableAnimations = true,
}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PixelPageRoute<T>(settings: settings, builder: builder),
    builder: (BuildContext context, Widget? navigator) {
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: PixelTheme(
          data: theme ?? PixelThemeData.dusk(),
          child: navigator!,
        ),
      );
    },
    home: Center(child: SizedBox(width: 400, child: child)),
  );
}
