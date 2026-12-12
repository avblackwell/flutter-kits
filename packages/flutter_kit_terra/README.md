# flutter_kit_terra

A calm desktop kit for the shared [`flutter_kit_core`](../flutter_kit_core)
widgets, in the spirit of Apache Pivot's Terra theme (which the
[Chicago](https://github.com/zanderso/chicago) widget set for Flutter
carried over): warm off-white panels, white content areas, 1 px grey
hairlines, top-lit gradients on buttons and headers, deep blue selection and
Pivot's dotted focus rectangle.

```dart
KitApp(
  theme: TerraKit.light(), // or TerraKit.dark()
  density: KitDensity.compact,
  home: const MyHome(),
);
```

Terra is a theme only, like every kit: it paints the shared widgets and
never changes their size, so it can be swapped for any other kit at runtime.
It is made for dense desktop tools, so it pairs well with
`KitDensity.compact` and the desktop views (`KitTableView`, `KitListView`,
`KitTreeView`). Density stays the app's choice.

Text uses a Verdana-style humanist sans where one is installed (Verdana,
DejaVu Sans, Bitstream Vera Sans or Tahoma), else the platform default; pass
`fontFamily` to use your own.

No code is copied from Chicago or Pivot; only the look is borrowed.

Run it in the shared gallery: `cd ../flutter_kit_core/example && flutter run`
and pick Terra.
