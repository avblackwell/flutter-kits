import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every surface a kit has to paint.
///
/// Shared widgets lay themselves out with [KitMetrics] and then ask the
/// active [KitSkin] to paint each of their parts. A skin implements one
/// exhaustive `switch` over this enum, so when a new widget adds a part,
/// every kit fails to compile until it says how to paint it. That is how
/// "every kit covers every widget" is enforced.
enum KitPart {
  /// The app or page background behind everything.
  page,

  /// A card or panel.
  card,

  /// The main call-to-action button.
  buttonPrimary,

  /// A lower-emphasis filled button.
  buttonSecondary,

  /// A button with a visible outline and no fill.
  buttonOutline,

  /// A button with no chrome until it is hovered.
  buttonGhost,

  /// A button for a dangerous action.
  buttonDestructive,

  /// A two-state toggle button. `selected` is in the states when on.
  toggle,

  /// A primary badge.
  badgePrimary,

  /// A secondary badge.
  badgeSecondary,

  /// An outlined badge.
  badgeOutline,

  /// A destructive badge.
  badgeDestructive,

  /// A neutral alert box.
  alert,

  /// An alert box for an error.
  alertDestructive,

  /// A single or multi-line text field.
  input,

  /// A checkbox square. `selected` is in the states when checked.
  checkbox,

  /// A radio circle. `selected` is in the states when chosen.
  radio,

  /// The track of a switch. `selected` is in the states when on.
  switchTrack,

  /// The thumb of a switch.
  switchThumb,

  /// The full track of a slider.
  sliderTrack,

  /// The filled part of a slider track, up to the thumb.
  sliderRange,

  /// The draggable thumb of a slider.
  sliderThumb,

  /// The empty track of a progress bar.
  progressTrack,

  /// The filled part of a progress bar.
  progressIndicator,

  /// A horizontal or vertical divider line.
  separator,

  /// The strip that holds a row of tabs.
  tabList,

  /// One tab. `selected` is in the states for the active tab.
  tab,

  /// A tooltip bubble.
  tooltip,

  /// A floating panel, such as a select's list of options.
  popover,

  /// One row in a menu or select list.
  menuItem,

  /// The body of a dialog.
  dialog,

  /// The title strip at the top of a dialog.
  dialogHeader,

  /// The background of an avatar.
  avatar,

  /// A loading placeholder block.
  skeleton,
}

/// What a skin is asked to paint: a [part] in a set of [states].
@immutable
class KitSurfaceSpec with Diagnosticable {
  /// Creates a paint request.
  const KitSurfaceSpec(
    this.part, {
    this.states = const <WidgetState>{},
    this.animation = 0,
  });

  /// The part to paint.
  final KitPart part;

  /// The interaction states: hovered, pressed, focused, disabled, selected,
  /// error.
  final Set<WidgetState> states;

  /// A 0..1 animation value for parts that animate on their own, such as the
  /// pulse of a [KitPart.skeleton]. Zero for everything else.
  final double animation;

  /// Whether [state] is active.
  bool has(WidgetState state) => states.contains(state);

  @override
  bool operator ==(Object other) =>
      other is KitSurfaceSpec &&
      other.part == part &&
      setEquals(other.states, states) &&
      other.animation == animation;

  @override
  int get hashCode =>
      Object.hash(part, Object.hashAllUnordered(states), animation);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KitPart>('part', part))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('animation', animation, defaultValue: 0));
  }
}
