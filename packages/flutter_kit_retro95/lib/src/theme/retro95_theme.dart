/// @docImport '../widgets/app.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Fixed pixel metrics shared by every Retro95 widget.
///
/// These describe the *shape* of the kit (bevel widths, control sizes) and are
/// intentionally not themeable: changing them would break the pixel grid the
/// widgets are drawn on. Colors and typography live in [Retro95ThemeData].
abstract final class Retro95Metrics {
  /// Height of a window title bar.
  static const double titleBarHeight = 18;

  /// Size of the minimize / maximize / close caption buttons.
  static const Size captionButtonSize = Size(16, 14);

  /// Minimum size of a push button.
  static const Size buttonMinSize = Size(75, 23);

  /// Size of a checkbox square.
  static const double checkboxSize = 13;

  /// Diameter of a radio button.
  static const double radioSize = 12;

  /// Width of a vertical scrollbar (or height of a horizontal one).
  static const double scrollbarThickness = 16;

  /// Minimum length of a scrollbar thumb.
  static const double scrollbarMinThumb = 8;

  /// Height of a taskbar.
  static const double taskbarHeight = 28;
}

/// The colors and typography of the Retro95 kit.
///
/// Provide it to a subtree with [Retro95Theme] (or [Retro95App], which does
/// that for you) and read it from widgets with [Retro95Theme.of].
@immutable
class Retro95ThemeData with Diagnosticable {
  /// Creates a theme from explicit values. Prefer one of the named presets and
  /// [copyWith] unless you are defining a complete new palette.
  const Retro95ThemeData({
    required this.face,
    required this.highlight,
    required this.light,
    required this.shadow,
    required this.darkShadow,
    required this.fieldBackground,
    required this.text,
    required this.disabledText,
    required this.selection,
    required this.selectionText,
    required this.activeTitleStart,
    required this.activeTitleEnd,
    required this.inactiveTitleStart,
    required this.inactiveTitleEnd,
    required this.titleText,
    required this.inactiveTitleText,
    required this.desktop,
    required this.tooltip,
    required this.textStyle,
  });

  /// The classic grey-and-navy desktop palette.
  factory Retro95ThemeData.classic({String? fontFamily}) => Retro95ThemeData(
    face: const Color(0xFFC0C0C0),
    highlight: const Color(0xFFFFFFFF),
    light: const Color(0xFFDFDFDF),
    shadow: const Color(0xFF808080),
    darkShadow: const Color(0xFF000000),
    fieldBackground: const Color(0xFFFFFFFF),
    text: const Color(0xFF000000),
    disabledText: const Color(0xFF808080),
    selection: const Color(0xFF000080),
    selectionText: const Color(0xFFFFFFFF),
    activeTitleStart: const Color(0xFF000080),
    activeTitleEnd: const Color(0xFF1084D0),
    inactiveTitleStart: const Color(0xFF808080),
    inactiveTitleEnd: const Color(0xFFB5B5B5),
    titleText: const Color(0xFFFFFFFF),
    inactiveTitleText: const Color(0xFFC0C0C0),
    desktop: const Color(0xFF008080),
    tooltip: const Color(0xFFFFFFE1),
    textStyle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      height: 1.25,
      color: const Color(0xFF000000),
    ),
  );

  /// A high-contrast palette (black faces, white text, yellow selection) for
  /// users who need stronger contrast.
  factory Retro95ThemeData.highContrast({String? fontFamily}) =>
      Retro95ThemeData(
        face: const Color(0xFF000000),
        highlight: const Color(0xFFFFFFFF),
        light: const Color(0xFFC0C0C0),
        shadow: const Color(0xFF808080),
        darkShadow: const Color(0xFFFFFFFF),
        fieldBackground: const Color(0xFF000000),
        text: const Color(0xFFFFFFFF),
        disabledText: const Color(0xFF00FF00),
        selection: const Color(0xFF800080),
        selectionText: const Color(0xFFFFFFFF),
        activeTitleStart: const Color(0xFF800080),
        activeTitleEnd: const Color(0xFF800080),
        inactiveTitleStart: const Color(0xFF008000),
        inactiveTitleEnd: const Color(0xFF008000),
        titleText: const Color(0xFFFFFFFF),
        inactiveTitleText: const Color(0xFFFFFFFF),
        desktop: const Color(0xFF000000),
        tooltip: const Color(0xFF000000),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          height: 1.25,
          color: const Color(0xFFFFFFFF),
        ),
      );

  /// Surface color of buttons, windows and dialogs ("3D face").
  final Color face;

  /// Brightest bevel edge (outer top-left of raised controls).
  final Color highlight;

  /// Soft bevel edge (inner top-left of raised controls).
  final Color light;

  /// Mid bevel shadow (inner bottom-right of raised controls).
  final Color shadow;

  /// Darkest bevel shadow (outer bottom-right of raised controls).
  final Color darkShadow;

  /// Background of text fields, list boxes and check boxes.
  final Color fieldBackground;

  /// Default foreground color.
  final Color text;

  /// Foreground for disabled controls. Drawn with a [highlight] emboss.
  final Color disabledText;

  /// Background of selected items and hovered menu items.
  final Color selection;

  /// Foreground of selected items.
  final Color selectionText;

  /// Left color of the active title bar gradient.
  final Color activeTitleStart;

  /// Right color of the active title bar gradient.
  final Color activeTitleEnd;

  /// Left color of an inactive title bar gradient.
  final Color inactiveTitleStart;

  /// Right color of an inactive title bar gradient.
  final Color inactiveTitleEnd;

  /// Title text on an active title bar.
  final Color titleText;

  /// Title text on an inactive title bar.
  final Color inactiveTitleText;

  /// Desktop / app background.
  final Color desktop;

  /// Tooltip background.
  final Color tooltip;

  /// Base text style for every control. Bold variants are derived from it.
  final TextStyle textStyle;

  /// Returns a copy with the given fields replaced.
  Retro95ThemeData copyWith({
    Color? face,
    Color? highlight,
    Color? light,
    Color? shadow,
    Color? darkShadow,
    Color? fieldBackground,
    Color? text,
    Color? disabledText,
    Color? selection,
    Color? selectionText,
    Color? activeTitleStart,
    Color? activeTitleEnd,
    Color? inactiveTitleStart,
    Color? inactiveTitleEnd,
    Color? titleText,
    Color? inactiveTitleText,
    Color? desktop,
    Color? tooltip,
    TextStyle? textStyle,
  }) {
    return Retro95ThemeData(
      face: face ?? this.face,
      highlight: highlight ?? this.highlight,
      light: light ?? this.light,
      shadow: shadow ?? this.shadow,
      darkShadow: darkShadow ?? this.darkShadow,
      fieldBackground: fieldBackground ?? this.fieldBackground,
      text: text ?? this.text,
      disabledText: disabledText ?? this.disabledText,
      selection: selection ?? this.selection,
      selectionText: selectionText ?? this.selectionText,
      activeTitleStart: activeTitleStart ?? this.activeTitleStart,
      activeTitleEnd: activeTitleEnd ?? this.activeTitleEnd,
      inactiveTitleStart: inactiveTitleStart ?? this.inactiveTitleStart,
      inactiveTitleEnd: inactiveTitleEnd ?? this.inactiveTitleEnd,
      titleText: titleText ?? this.titleText,
      inactiveTitleText: inactiveTitleText ?? this.inactiveTitleText,
      desktop: desktop ?? this.desktop,
      tooltip: tooltip ?? this.tooltip,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Linearly interpolates towards [other], for animated theme changes.
  Retro95ThemeData lerp(Retro95ThemeData other, double t) {
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Retro95ThemeData(
      face: c(face, other.face),
      highlight: c(highlight, other.highlight),
      light: c(light, other.light),
      shadow: c(shadow, other.shadow),
      darkShadow: c(darkShadow, other.darkShadow),
      fieldBackground: c(fieldBackground, other.fieldBackground),
      text: c(text, other.text),
      disabledText: c(disabledText, other.disabledText),
      selection: c(selection, other.selection),
      selectionText: c(selectionText, other.selectionText),
      activeTitleStart: c(activeTitleStart, other.activeTitleStart),
      activeTitleEnd: c(activeTitleEnd, other.activeTitleEnd),
      inactiveTitleStart: c(inactiveTitleStart, other.inactiveTitleStart),
      inactiveTitleEnd: c(inactiveTitleEnd, other.inactiveTitleEnd),
      titleText: c(titleText, other.titleText),
      inactiveTitleText: c(inactiveTitleText, other.inactiveTitleText),
      desktop: c(desktop, other.desktop),
      tooltip: c(tooltip, other.tooltip),
      textStyle: TextStyle.lerp(textStyle, other.textStyle, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Retro95ThemeData &&
        other.face == face &&
        other.highlight == highlight &&
        other.light == light &&
        other.shadow == shadow &&
        other.darkShadow == darkShadow &&
        other.fieldBackground == fieldBackground &&
        other.text == text &&
        other.disabledText == disabledText &&
        other.selection == selection &&
        other.selectionText == selectionText &&
        other.activeTitleStart == activeTitleStart &&
        other.activeTitleEnd == activeTitleEnd &&
        other.inactiveTitleStart == inactiveTitleStart &&
        other.inactiveTitleEnd == inactiveTitleEnd &&
        other.titleText == titleText &&
        other.inactiveTitleText == inactiveTitleText &&
        other.desktop == desktop &&
        other.tooltip == tooltip &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    face,
    highlight,
    light,
    shadow,
    darkShadow,
    fieldBackground,
    text,
    disabledText,
    selection,
    selectionText,
    activeTitleStart,
    activeTitleEnd,
    inactiveTitleStart,
    inactiveTitleEnd,
    titleText,
    inactiveTitleText,
    desktop,
    tooltip,
    textStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('face', face))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('selection', selection))
      ..add(ColorProperty('desktop', desktop))
      ..add(DiagnosticsProperty<TextStyle>('textStyle', textStyle));
  }
}

/// Makes a [Retro95ThemeData] available to every Retro95 widget below it.
class Retro95Theme extends InheritedTheme {
  /// Provides [data] to [child].
  const Retro95Theme({super.key, required this.data, required super.child});

  /// The theme for this subtree.
  final Retro95ThemeData data;

  /// The theme used when no [Retro95Theme] is above a widget.
  static final Retro95ThemeData fallback = Retro95ThemeData.classic();

  /// The nearest theme above [context], or [fallback].
  static Retro95ThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Retro95Theme>()?.data ??
      fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      Retro95Theme(data: data, child: child);

  @override
  bool updateShouldNotify(Retro95Theme oldWidget) => data != oldWidget.data;
}

/// Animates between [Retro95ThemeData]s when [data] changes.
class AnimatedRetro95Theme extends ImplicitlyAnimatedWidget {
  /// Creates an animated theme.
  const AnimatedRetro95Theme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The target theme.
  final Retro95ThemeData data;

  /// The content.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedRetro95Theme> createState() =>
      _AnimatedRetro95ThemeState();
}

class _Retro95ThemeDataTween extends Tween<Retro95ThemeData> {
  _Retro95ThemeDataTween({super.begin});

  @override
  Retro95ThemeData lerp(double t) => begin!.lerp(end!, t);
}

class _AnimatedRetro95ThemeState
    extends AnimatedWidgetBaseState<AnimatedRetro95Theme> {
  _Retro95ThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (dynamic value) =>
                  _Retro95ThemeDataTween(begin: value as Retro95ThemeData),
            )
            as _Retro95ThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      Retro95Theme(data: _data!.evaluate(animation), child: widget.child);
}
