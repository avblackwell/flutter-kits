import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';

import 'src/gallery_page.dart';

void main() {
  runApp(const BrutalistGalleryApp());
}

/// The gallery app. It uses [WidgetsApp] rather than a Material app, since
/// the kit is built on the widgets layer alone.
class BrutalistGalleryApp extends StatefulWidget {
  /// Creates the app.
  const BrutalistGalleryApp({
    super.key,
    this.fontFamily = BrutalistThemeData.bundledFontFamily,
  });

  /// The font family for the whole kit. The default is the bundled Space
  /// Grotesk; pass null to use the platform font.
  final String? fontFamily;

  @override
  State<BrutalistGalleryApp> createState() => _BrutalistGalleryAppState();
}

class _BrutalistGalleryAppState extends State<BrutalistGalleryApp> {
  bool _dark = false;
  bool _soft = false;

  BrutalistThemeData get _theme {
    final double radius = _soft ? 10 : 0;
    return _dark
        ? BrutalistThemeData.dark(radius: radius, fontFamily: widget.fontFamily)
        : BrutalistThemeData.light(
            radius: radius,
            fontFamily: widget.fontFamily,
          );
  }

  @override
  Widget build(BuildContext context) {
    final BrutalistThemeData theme = _theme;
    return AnimatedBrutalistTheme(
      data: theme,
      child: WidgetsApp(
        title: 'Brutalist Kit Gallery',
        color: theme.colors.primary,
        debugShowCheckedModeBanner: false,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext context, _, _) => builder(context),
            ),
        home: GalleryPage(
          dark: _dark,
          soft: _soft,
          onDarkChanged: (bool v) => setState(() => _dark = v),
          onSoftChanged: (bool v) => setState(() => _soft = v),
        ),
      ),
    );
  }
}
