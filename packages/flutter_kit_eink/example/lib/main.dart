import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

import 'gallery.dart';

void main() => runApp(const EinkGalleryApp());

class EinkGalleryApp extends StatefulWidget {
  const EinkGalleryApp({super.key});

  @override
  State<EinkGalleryApp> createState() => _EinkGalleryAppState();
}

class _EinkGalleryAppState extends State<EinkGalleryApp> {
  bool _night = false;
  final EinkThemeData _day = EinkThemeData.day();
  final EinkThemeData _nightTheme = EinkThemeData.night();

  @override
  Widget build(BuildContext context) {
    return EinkApp(
      title: 'E-ink Kit Gallery',
      theme: _day,
      nightTheme: _nightTheme,
      useNight: _night,
      debugShowCheckedModeBanner: false,
      home: GalleryHome(
        night: _night,
        onToggleNight: () => setState(() => _night = !_night),
      ),
    );
  }
}
