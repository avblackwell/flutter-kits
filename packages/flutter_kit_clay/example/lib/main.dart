import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';

import 'gallery_page.dart';

void main() => runApp(const ClayGalleryApp());

/// The pastel palettes offered in the gallery header.
enum GalleryPalette {
  peach('Peach', null),
  mint('Mint', Color(0xFF7FD6B0)),
  sky('Sky', Color(0xFF8EC5F2)),
  lilac('Lilac', Color(0xFFC3A6F0));

  const GalleryPalette(this.label, this.seed);

  final String label;
  final Color? seed;

  ClayThemeData theme(Brightness brightness) {
    final Color? s = seed;
    final ClayThemeData base = s != null
        ? ClayThemeData.fromSeed(s, brightness: brightness)
        : brightness == Brightness.light
        ? ClayThemeData.light()
        : ClayThemeData.dark();
    return base.copyWith(fontFamily: 'Roboto');
  }
}

/// Gallery-wide settings, provided above the navigator so every route sees
/// changes.
class GallerySettings extends InheritedWidget {
  const GallerySettings({
    super.key,
    required this.brightness,
    required this.palette,
    required this.onBrightnessChanged,
    required this.onPaletteChanged,
    required super.child,
  });

  final Brightness brightness;
  final GalleryPalette palette;
  final ValueChanged<Brightness> onBrightnessChanged;
  final ValueChanged<GalleryPalette> onPaletteChanged;

  static GallerySettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GallerySettings>()!;

  @override
  bool updateShouldNotify(GallerySettings old) =>
      brightness != old.brightness || palette != old.palette;
}

class ClayGalleryApp extends StatefulWidget {
  const ClayGalleryApp({super.key});

  @override
  State<ClayGalleryApp> createState() => _ClayGalleryAppState();
}

class _ClayGalleryAppState extends State<ClayGalleryApp> {
  Brightness _brightness = Brightness.light;
  GalleryPalette _palette = GalleryPalette.peach;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = _palette.theme(_brightness);
    return WidgetsApp(
      title: 'Soft Clay Kit',
      color: theme.primary,
      debugShowCheckedModeBanner: false,
      // A plain widgets-layer app: no Material or Cupertino anywhere.
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      // Theme and settings live in `builder`, above the Navigator, so that
      // every route (including dialogs) rebuilds when they change.
      builder: (BuildContext context, Widget? child) => GallerySettings(
        brightness: _brightness,
        palette: _palette,
        onBrightnessChanged: (Brightness b) => setState(() => _brightness = b),
        onPaletteChanged: (GalleryPalette p) => setState(() => _palette = p),
        child: AnimatedClayTheme(
          data: theme,
          child: ClayBackground(child: child!),
        ),
      ),
      home: const GalleryPage(),
    );
  }
}
