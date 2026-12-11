# flutter_kit_industrial

An industrial control panel UI kit for Flutter: dial and bar gauges, pilot lamps,
stack lights, rocker and rotary selector switches, an emergency-stop button,
annunciator windows, alarm banners, seven-segment displays, process value
readouts and trend charts, plus a full set of themed core controls.

Everything is drawn in code (no image or font assets) and the package depends only on
`package:flutter/widgets.dart`. There is no Material or Cupertino dependency, so it
drops into any app, including one that uses the new `material_ui` package.

![Dashboard, dark](doc/screenshots/dashboard_dark.png)

## Requirements

* Flutter 3.47 or newer, Dart 3.13 or newer.
* Built and tested on Flutter 3.50.3 (stable) / Dart 3.14.3.

## Install

The package is not on pub.dev. Add it by path (or git) to your app's `pubspec.yaml`:

```yaml
dependencies:
  flutter_kit_industrial:
    path: ../flutter_kit_industrial
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF5AA6DE),
    pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
        PageRouteBuilder<T>(settings: s, pageBuilder: (c, _, _) => b(c)),
    // Put the scope above the Navigator so dialogs and menus inherit it.
    builder: (context, child) =>
        IndustrialThemeScope(data: IndustrialThemeData.dark(), child: child!),
    home: const ColoredBox(
      color: Color(0xFF2A2E33),
      child: Center(
        child: RadialGauge(
          value: 8.4,
          max: 16,
          label: 'PT-101',
          unit: 'bar',
          limits: ProcessLimits(low: 3, high: 11, highHigh: 13.5),
        ),
      ),
    ),
  ),
);
```

Using it inside a `material_ui` app works the same way: wrap the subtree in an
`IndustrialThemeScope`.

## Theming

`IndustrialThemeData` holds every token: panel, bevel and screen colours, the
indication colours (running, advisory, warning, alarm), hazard colours, focus ring,
four text styles, radius, bevel width and flash timings. No widget hard-codes a
colour or size.

* `IndustrialThemeData.dark()` is a control-room palette and `IndustrialThemeData.light()` is a light grey cabinet.
* `copyWith` and `lerp` are supported, and `IndustrialThemeScope` animates between themes.
* Read it with `IndustrialTheme.of(context)`. With no scope above, it falls back to the dark theme.
* Built as an `InheritedTheme`, so `showIndustrialDialog` and other routes carry it across.

The palettes follow the high-performance HMI idea: normal states are grey and
colour is kept for abnormal conditions, so an alarm stands out.

## Widgets

| Area | Widgets |
| --- | --- |
| Panels | `IndustrialPanel` (screwed plate or recessed well), `PanelSection`, `Nameplate`, `HazardStripe`, `BevelBorder` |
| Indicators | `IndicatorLamp`, `StackLight`, `SevenSegmentDisplay`, `AnnunciatorPanel` |
| Buttons | `IndustrialButton` (standard / primary / start / stop), `PilotButton` (illuminated), `EmergencyStopButton` (latching) |
| Switches | `RockerSwitch`, `SelectorSwitch<T>` (rotary, 2 to 5 positions), `IndustrialCheckbox` (tristate), `IndustrialRadioGroup<T>` |
| Entry | `IndustrialTextField` (LCD style, unit suffix, error line), `IndustrialSlider` (fader with scale) |
| Gauges | `RadialGauge`, `LinearGauge` (vertical or horizontal), `SegmentedProgressBar` (determinate, indeterminate, load meter zones) |
| Process data | `ProcessValueReadout`, `ProcessVariableTile`, `TrendChart` (multi-series, limit lines, gaps, sparkline mode) |
| Alarms | `AlarmBanner`, `AnnunciatorPanel` with ring-back states |
| Navigation and windows | `IndustrialTabBar`, `IndustrialMenuButton`, `IndustrialWindow`, `showIndustrialDialog`, `showIndustrialConfirm`, `IndustrialListTile`, `IndustrialScrollbar` |

Models: `ProcessLimits` (LL / L / H / HH) with `evaluate()`, `LimitState`,
`AlarmSeverity`, `AnnunciatorState`.

### Live data

Gauges, readouts and trends are plain stateless widgets. Rebuild them with new
values from whatever source you have (a `ValueListenable`, stream or state manager),
and the needles and bars animate to the new value. A `null` value means bad quality
or no data: readouts show dashes and screen readers hear "no data". `TrendChart`
takes evenly spaced samples, oldest first, and breaks the line at `null` or `NaN`.

## Accessibility

* Every control has semantics: role, label, value and state (toggled, checked, mixed, selected, expanded), plus tap or increase/decrease actions.
* Keyboard: Tab to focus with a visible focus ring, Enter or Space to activate, arrow keys for the selector, slider (with Page Up/Down, Home and End) and tabs, and Escape to close menus and dialogs.
* Limit states are shown with a text tag (LO, HI, LL, HH) as well as colour.
* Flashing and other motion stop (and stay steady and visible) when the platform asks for reduced motion.
* Interactive controls are at least 48 by 48 logical pixels. The tests check tap target size, labels and text contrast in both themes.

## Example gallery

`example/` is a gallery app with seven pages (Dashboard, Indicators, Controls,
Data entry, Gauges and trends, Alarms, Windows and lists), driven by a small
simulated pump station so values cross their limits and raise alarms.

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, android, ios
```

## Development

```sh
flutter analyze          # strict analyzer + flutter_lints + extra rules, all public API documented
flutter test             # 40 widget and unit tests
cd example && flutter test
```

Deprecated API use is treated as an error in `analysis_options.yaml`.

## License

No license has been chosen yet. Add one before publishing or sharing.
