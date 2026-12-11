import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import 'gallery.dart';
import 'simulation.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.simulate = true});

  /// Tests turn the live timer off for deterministic frames.
  final bool simulate;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  final PlantSimulation _plant = PlantSimulation();
  bool _light = false;

  @override
  void initState() {
    super.initState();
    if (widget.simulate) {
      _plant.start();
    } else {
      for (int i = 0; i < PlantSimulation.historyLength; i++) {
        _plant.step(notify: false);
      }
    }
  }

  @override
  void dispose() {
    _plant.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData theme = _light
        ? IndustrialThemeData.light()
        : IndustrialThemeData.dark();
    return WidgetsApp(
      title: 'Industrial Kit Gallery',
      color: theme.accent,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      builder: (BuildContext context, Widget? child) =>
          IndustrialThemeScope(data: theme, child: child!),
      home: Gallery(
        plant: _plant,
        lightPanel: _light,
        onLightPanelChanged: (bool v) => setState(() => _light = v),
      ),
    );
  }
}
