import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';

import 'src/gallery_page.dart';

void main() => runApp(const GlassGalleryApp());

/// The gallery app. Built with [WidgetsApp] so it pulls in nothing from
/// Material or Cupertino, the same as the kit itself.
class GlassGalleryApp extends StatefulWidget {
  /// Creates the gallery app.
  const GlassGalleryApp({super.key});

  @override
  State<GlassGalleryApp> createState() => _GlassGalleryAppState();
}

class _GlassGalleryAppState extends State<GlassGalleryApp> {
  bool _dark = false;
  Color _accent = const Color(0xFF3D6BFF);

  GlassThemeData get _theme => _dark
      ? GlassThemeData.dark(
          accentColor: Color.lerp(_accent, const Color(0xFFFFFFFF), 0.35)!,
        )
      : GlassThemeData.light(accentColor: _accent);

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = _theme;
    return WidgetsApp(
      title: 'Glass Kit Gallery',
      color: theme.accentColor,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      // The theme wraps the Navigator so dialogs and menus inherit it.
      builder: (BuildContext context, Widget? child) => AnimatedGlassTheme(
        data: theme,
        child: ScrollConfiguration(
          behavior: const GlassScrollBehavior(),
          child: DefaultTextStyle(
            style: theme.textTheme.body.copyWith(color: theme.foregroundColor),
            child: child!,
          ),
        ),
      ),
      home: GalleryPage(
        dark: _dark,
        accent: _accent,
        onDarkChanged: (bool value) => setState(() => _dark = value),
        onAccentChanged: (Color value) => setState(() => _accent = value),
      ),
    );
  }
}
