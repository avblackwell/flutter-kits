import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';

import 'gallery_page.dart';

/// Root of the gallery. Uses a plain [WidgetsApp] to show that the kit needs
/// no Material or Cupertino dependency.
class SkeuoGalleryApp extends StatefulWidget {
  const SkeuoGalleryApp({super.key});

  @override
  State<SkeuoGalleryApp> createState() => _SkeuoGalleryAppState();
}

class _SkeuoGalleryAppState extends State<SkeuoGalleryApp> {
  // On the web, `?theme=ebony` opens the gallery in the dark preset.
  bool _ebony = Uri.base.queryParameters['theme'] == 'ebony';

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = _ebony
        ? const SkeuoThemeData.ebony()
        : const SkeuoThemeData.saddle();
    return WidgetsApp(
      title: 'Skeuomorphic Kit Gallery',
      color: theme.leather,
      debugShowCheckedModeBanner: false,
      textStyle: theme.bodyStyle.copyWith(color: theme.engraving),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      // The theme sits above the Navigator so dialogs and menus inherit it.
      builder: (BuildContext context, Widget? child) =>
          AnimatedSkeuoTheme(data: theme, child: child!),
      home: GalleryPage(
        ebony: _ebony,
        onEbonyChanged: (bool value) => setState(() => _ebony = value),
      ),
    );
  }
}
