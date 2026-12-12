/// @docImport 'industrial_theme.dart';
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/alarm.dart';
import '../foundation/process_limits.dart';

/// Every visual token used by the industrial kit.
///
/// Widgets never hard-code colors, radii or text styles; they read them from
/// the nearest [IndustrialTheme]. Follows the high-performance HMI idea that
/// normal states are drawn in greys and saturated color is reserved for
/// abnormal conditions, so alarms stand out.
@immutable
class IndustrialThemeData with Diagnosticable {
  /// Creates theme data. Prefer [IndustrialThemeData.dark] or
  /// [IndustrialThemeData.light] and [copyWith].
  const IndustrialThemeData({
    required this.brightness,
    required this.panel,
    required this.panelRaised,
    required this.panelSunken,
    required this.edgeLight,
    required this.edgeDark,
    required this.fastener,
    required this.ink,
    required this.inkMuted,
    required this.screen,
    required this.screenInk,
    required this.accent,
    required this.running,
    required this.advisory,
    required this.warning,
    required this.alarm,
    required this.lampOff,
    required this.hazardLight,
    required this.hazardDark,
    required this.focus,
    required this.labelStyle,
    required this.bodyStyle,
    required this.valueStyle,
    required this.titleStyle,
    this.radius = 3,
    this.bevel = 2,
    this.focusWidth = 2,
    this.fastFlash = const Duration(milliseconds: 500),
    this.slowFlash = const Duration(milliseconds: 1200),
  });

  /// A dark control-room palette.
  factory IndustrialThemeData.dark() => IndustrialThemeData(
    brightness: Brightness.dark,
    panel: const Color(0xFF2A2E33),
    panelRaised: const Color(0xFF383D44),
    panelSunken: const Color(0xFF1C1F23),
    edgeLight: const Color(0xFF545B63),
    edgeDark: const Color(0xFF0E1012),
    fastener: const Color(0xFF8A9098),
    ink: const Color(0xFFDDE0DA),
    inkMuted: const Color(0xFF9AA0A7),
    screen: const Color(0xFF0C110F),
    screenInk: const Color(0xFF8DF0B4),
    accent: const Color(0xFF5AA6DE),
    running: const Color(0xFF3FBF5F),
    advisory: const Color(0xFF39B0E0),
    warning: const Color(0xFFF2B33D),
    alarm: const Color(0xFFEF4A3E),
    lampOff: const Color(0xFF3A3F46),
    hazardLight: const Color(0xFFF2C230),
    hazardDark: const Color(0xFF17181A),
    focus: const Color(0xFF8FCBFF),
    labelStyle: _label(const Color(0xFF9AA0A7)),
    bodyStyle: _body(const Color(0xFFDDE0DA)),
    valueStyle: _value(const Color(0xFFDDE0DA)),
    titleStyle: _title(const Color(0xFFDDE0DA)),
  );

  /// A light grey cabinet palette.
  factory IndustrialThemeData.light() => IndustrialThemeData(
    brightness: Brightness.light,
    panel: const Color(0xFFC7CAC3),
    panelRaised: const Color(0xFFD8DAD4),
    panelSunken: const Color(0xFFADB0A9),
    edgeLight: const Color(0xFFF1F2EE),
    edgeDark: const Color(0xFF777B74),
    fastener: const Color(0xFF6E726C),
    ink: const Color(0xFF1C1F22),
    inkMuted: const Color(0xFF474C51),
    screen: const Color(0xFF18201D),
    screenInk: const Color(0xFF8DF0B4),
    accent: const Color(0xFF1B65A3),
    running: const Color(0xFF1C9A43),
    advisory: const Color(0xFF1A80B6),
    warning: const Color(0xFFE09A00),
    alarm: const Color(0xFFCC261C),
    lampOff: const Color(0xFF5C615A),
    hazardLight: const Color(0xFFF2C230),
    hazardDark: const Color(0xFF17181A),
    focus: const Color(0xFF1B65A3),
    labelStyle: _label(const Color(0xFF474C51)),
    bodyStyle: _body(const Color(0xFF1C1F22)),
    valueStyle: _value(const Color(0xFF1C1F22)),
    titleStyle: _title(const Color(0xFF1C1F22)),
  );

  /// The bundled condensed sans (Barlow Semi Condensed, SIL Open Font
  /// License) used for labels, body text and titles.
  static const String bundledFontFamily =
      'packages/flutter_kit_industrial/BarlowSemiCondensed';

  /// The bundled monospace family (Share Tech Mono, SIL Open Font License)
  /// used for readouts.
  static const String bundledMonoFontFamily =
      'packages/flutter_kit_industrial/ShareTechMono';

  static const List<String> _monoFallback = <String>[
    'Roboto Mono',
    'SF Mono',
    'Menlo',
    'Consolas',
    'DejaVu Sans Mono',
    'monospace',
  ];

  static TextStyle _label(Color c) => TextStyle(
    color: c,
    fontFamily: bundledFontFamily,
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
  );

  static TextStyle _body(Color c) => TextStyle(
    color: c,
    fontFamily: bundledFontFamily,
    fontSize: 14,
    height: 1.35,
  );

  static TextStyle _value(Color c) => TextStyle(
    color: c,
    fontSize: 20,
    height: 1.1,
    fontWeight: FontWeight.w600,
    fontFamily: bundledMonoFontFamily,
    fontFamilyFallback: _monoFallback,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  static TextStyle _title(Color c) => TextStyle(
    color: c,
    fontFamily: bundledFontFamily,
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.6,
  );

  /// Whether this is a light or dark palette.
  final Brightness brightness;

  /// Base color of panel plates and backgrounds.
  final Color panel;

  /// Raised surfaces such as button caps and title bars.
  final Color panelRaised;

  /// Recessed surfaces such as wells, tracks and gauge faces.
  final Color panelSunken;

  /// Highlight edge of bevels.
  final Color edgeLight;

  /// Shadow edge of bevels.
  final Color edgeDark;

  /// Screws, rivets and other fasteners.
  final Color fastener;

  /// Primary text and engraving color.
  final Color ink;

  /// Secondary text, legends and tick labels.
  final Color inkMuted;

  /// Background of LCD-style displays and entry fields.
  final Color screen;

  /// Text and segments drawn on [screen].
  final Color screenInk;

  /// Selection, active and setpoint color.
  final Color accent;

  /// Running / energised / OK indication.
  final Color running;

  /// Advisory (informational) indication.
  final Color advisory;

  /// Warning indication; also used for low and high limits.
  final Color warning;

  /// Alarm indication; also used for trip limits and stop controls.
  final Color alarm;

  /// Lens color of an unlit lamp.
  final Color lampOff;

  /// Light stripe of hazard markings.
  final Color hazardLight;

  /// Dark stripe of hazard markings.
  final Color hazardDark;

  /// Keyboard focus ring color.
  final Color focus;

  /// Small upper-case legends on plates and controls.
  final TextStyle labelStyle;

  /// Body text in lists, dialogs and fields.
  final TextStyle bodyStyle;

  /// Numeric readouts. Uses tabular figures so digits do not jitter.
  final TextStyle valueStyle;

  /// Window and section titles.
  final TextStyle titleStyle;

  /// Corner radius for plates and controls.
  final double radius;

  /// Width of bevel edges.
  final double bevel;

  /// Width of the keyboard focus ring.
  final double focusWidth;

  /// Half-period of a fast flash (new, unacknowledged alarms).
  final Duration fastFlash;

  /// Half-period of a slow flash (cleared but unacknowledged alarms).
  final Duration slowFlash;

  /// The indication color for [severity].
  Color severityColor(AlarmSeverity severity) => switch (severity) {
    AlarmSeverity.advisory => advisory,
    AlarmSeverity.warning => warning,
    AlarmSeverity.alarm || AlarmSeverity.critical => alarm,
  };

  /// The indication color for [state], or null when the state is normal.
  Color? limitColor(LimitState state) => switch (state) {
    LimitState.normal => null,
    LimitState.low || LimitState.high => warning,
    LimitState.lowLow || LimitState.highHigh => alarm,
  };

  /// A readable text color to draw on top of [background].
  Color onColor(Color background) => background.computeLuminance() > 0.35
      ? hazardDark
      : const Color(0xFFFFFFFF);

  /// Returns a copy with the given fields replaced.
  IndustrialThemeData copyWith({
    Brightness? brightness,
    Color? panel,
    Color? panelRaised,
    Color? panelSunken,
    Color? edgeLight,
    Color? edgeDark,
    Color? fastener,
    Color? ink,
    Color? inkMuted,
    Color? screen,
    Color? screenInk,
    Color? accent,
    Color? running,
    Color? advisory,
    Color? warning,
    Color? alarm,
    Color? lampOff,
    Color? hazardLight,
    Color? hazardDark,
    Color? focus,
    TextStyle? labelStyle,
    TextStyle? bodyStyle,
    TextStyle? valueStyle,
    TextStyle? titleStyle,
    double? radius,
    double? bevel,
    double? focusWidth,
    Duration? fastFlash,
    Duration? slowFlash,
  }) => IndustrialThemeData(
    brightness: brightness ?? this.brightness,
    panel: panel ?? this.panel,
    panelRaised: panelRaised ?? this.panelRaised,
    panelSunken: panelSunken ?? this.panelSunken,
    edgeLight: edgeLight ?? this.edgeLight,
    edgeDark: edgeDark ?? this.edgeDark,
    fastener: fastener ?? this.fastener,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    screen: screen ?? this.screen,
    screenInk: screenInk ?? this.screenInk,
    accent: accent ?? this.accent,
    running: running ?? this.running,
    advisory: advisory ?? this.advisory,
    warning: warning ?? this.warning,
    alarm: alarm ?? this.alarm,
    lampOff: lampOff ?? this.lampOff,
    hazardLight: hazardLight ?? this.hazardLight,
    hazardDark: hazardDark ?? this.hazardDark,
    focus: focus ?? this.focus,
    labelStyle: labelStyle ?? this.labelStyle,
    bodyStyle: bodyStyle ?? this.bodyStyle,
    valueStyle: valueStyle ?? this.valueStyle,
    titleStyle: titleStyle ?? this.titleStyle,
    radius: radius ?? this.radius,
    bevel: bevel ?? this.bevel,
    focusWidth: focusWidth ?? this.focusWidth,
    fastFlash: fastFlash ?? this.fastFlash,
    slowFlash: slowFlash ?? this.slowFlash,
  );

  /// Linearly interpolates between two themes, for animated theme changes.
  static IndustrialThemeData lerp(
    IndustrialThemeData a,
    IndustrialThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return IndustrialThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      panel: c(a.panel, b.panel),
      panelRaised: c(a.panelRaised, b.panelRaised),
      panelSunken: c(a.panelSunken, b.panelSunken),
      edgeLight: c(a.edgeLight, b.edgeLight),
      edgeDark: c(a.edgeDark, b.edgeDark),
      fastener: c(a.fastener, b.fastener),
      ink: c(a.ink, b.ink),
      inkMuted: c(a.inkMuted, b.inkMuted),
      screen: c(a.screen, b.screen),
      screenInk: c(a.screenInk, b.screenInk),
      accent: c(a.accent, b.accent),
      running: c(a.running, b.running),
      advisory: c(a.advisory, b.advisory),
      warning: c(a.warning, b.warning),
      alarm: c(a.alarm, b.alarm),
      lampOff: c(a.lampOff, b.lampOff),
      hazardLight: c(a.hazardLight, b.hazardLight),
      hazardDark: c(a.hazardDark, b.hazardDark),
      focus: c(a.focus, b.focus),
      labelStyle: s(a.labelStyle, b.labelStyle),
      bodyStyle: s(a.bodyStyle, b.bodyStyle),
      valueStyle: s(a.valueStyle, b.valueStyle),
      titleStyle: s(a.titleStyle, b.titleStyle),
      radius: lerpDouble(a.radius, b.radius, t)!,
      bevel: lerpDouble(a.bevel, b.bevel, t)!,
      focusWidth: lerpDouble(a.focusWidth, b.focusWidth, t)!,
      fastFlash: t < 0.5 ? a.fastFlash : b.fastFlash,
      slowFlash: t < 0.5 ? a.slowFlash : b.slowFlash,
    );
  }

  List<Object?> get _props => <Object?>[
    brightness, panel, panelRaised, panelSunken, edgeLight, edgeDark, //
    fastener, ink, inkMuted, screen, screenInk, accent, running, advisory,
    warning, alarm, lampOff, hazardLight, hazardDark, focus, labelStyle,
    bodyStyle, valueStyle, titleStyle, radius, bevel, focusWidth, fastFlash,
    slowFlash,
  ];

  @override
  bool operator ==(Object other) =>
      other is IndustrialThemeData && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('panel', panel))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('alarm', alarm))
      ..add(DoubleProperty('radius', radius));
  }
}
