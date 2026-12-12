import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';

import 'gallery.dart';

void main() {
  runApp(const SketchGalleryApp());
}

/// Root of the gallery. Uses [WidgetsApp] so the kit has no dependency on
/// Material or Cupertino.
class SketchGalleryApp extends StatefulWidget {
  const SketchGalleryApp({
    super.key,
    this.fontFamily = SketchThemeData.bundledFontFamily,
  });

  /// The font for all kit text. The default is the bundled Architects
  /// Daughter; pass null to use the platform font.
  final String? fontFamily;

  @override
  State<SketchGalleryApp> createState() => _SketchGalleryAppState();
}

class _SketchGalleryAppState extends State<SketchGalleryApp> {
  bool _chalkboard = false;
  double _roughness = 1;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData base = _chalkboard
        ? SketchThemeData.chalkboard(fontFamily: widget.fontFamily)
        : SketchThemeData.paper(fontFamily: widget.fontFamily);
    final SketchThemeData theme = base.copyWith(roughness: _roughness);
    return WidgetsApp(
      title: 'Sketch Kit Gallery',
      color: theme.accentColor,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      builder: (BuildContext context, Widget? child) =>
          AnimatedSketchTheme(data: theme, child: child!),
      home: GalleryPage(
        chalkboard: _chalkboard,
        onChalkboardChanged: (bool v) => setState(() => _chalkboard = v),
        roughness: _roughness,
        onRoughnessChanged: (double v) => setState(() => _roughness = v),
      ),
    );
  }
}
