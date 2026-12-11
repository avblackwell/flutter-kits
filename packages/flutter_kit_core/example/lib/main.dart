import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import 'gallery.dart';
import 'kits.dart';

void main() => runApp(const GalleryApp());

/// The gallery app: every shared widget, with a live kit switcher.
class GalleryApp extends StatefulWidget {
  /// Creates the gallery app.
  const GalleryApp({super.key, this.initialKit = GalleryKit.retro95});

  /// The kit shown first.
  final GalleryKit initialKit;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late GalleryKit _kit = widget.initialKit;
  KitDensity _density = KitDensity.standard;

  @override
  Widget build(BuildContext context) {
    // The only thing that changes when you switch kits is this one argument.
    return KitApp(
      title: 'Flutter kits gallery',
      theme: _kit.theme,
      density: _density,
      home: GalleryPage(
        kit: _kit,
        onKitChanged: (GalleryKit kit) => setState(() => _kit = kit),
        density: _density,
        onDensityChanged: (KitDensity d) => setState(() => _density = d),
      ),
    );
  }
}
