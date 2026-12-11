import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';

import 'src/gallery_page.dart';

void main() {
  runApp(const CyberGalleryApp());
}

/// Root of the gallery. Uses [WidgetsApp] directly because the kit has no
/// Material dependency.
class CyberGalleryApp extends StatefulWidget {
  const CyberGalleryApp({super.key});

  @override
  State<CyberGalleryApp> createState() => _CyberGalleryAppState();
}

class _CyberGalleryAppState extends State<CyberGalleryApp> {
  bool _acid = false;
  bool _forceReducedMotion = false;

  @override
  Widget build(BuildContext context) {
    // The kit ships no fonts. The gallery bundles Space Mono (SIL OFL) and
    // plugs it in through the theme, which is how an app supplies its own.
    final CyberThemeData theme =
        (_acid ? CyberThemeData.acid : CyberThemeData.neon).copyWith(
          fontFamily: 'SpaceMono',
        );
    return CyberTheme(
      data: theme,
      child: WidgetsApp(
        title: 'Cyberpunk HUD Kit',
        color: theme.primary,
        debugShowCheckedModeBanner: false,
        textStyle: theme.labelStyle(weight: FontWeight.w400),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            ),
        builder: (BuildContext context, Widget? child) {
          final MediaQueryData mq = MediaQuery.of(context);
          return MediaQuery(
            data: _forceReducedMotion
                ? mq.copyWith(disableAnimations: true)
                : mq,
            child: child!,
          );
        },
        home: GalleryPage(
          acid: _acid,
          onAcidChanged: (bool v) => setState(() => _acid = v),
          reducedMotion: _forceReducedMotion,
          onReducedMotionChanged: (bool v) =>
              setState(() => _forceReducedMotion = v),
        ),
      ),
    );
  }
}
