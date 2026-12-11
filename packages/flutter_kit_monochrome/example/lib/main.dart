import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';

import 'src/gallery_page.dart';

void main() => runApp(const GalleryApp());

/// Root of the gallery. Holds the theme so the View menu can change it.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  MonoThemeData _theme = const MonoThemeData();

  @override
  Widget build(BuildContext context) {
    return MonoApp(
      title: 'Monochrome Kit Gallery',
      theme: _theme,
      debugShowCheckedModeBanner: false,
      home: GalleryPage(
        theme: _theme,
        onThemeChanged: (MonoThemeData t) => setState(() => _theme = t),
      ),
    );
  }
}
