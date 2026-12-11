import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';

/// Hosts [child] in a [Retro95App], centred, like a real app would.
Widget host(Widget child, {Retro95ThemeData? theme}) => Retro95App(
  theme: theme,
  home: Center(child: child),
);
