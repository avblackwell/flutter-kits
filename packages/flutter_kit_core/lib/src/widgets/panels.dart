/// @docImport 'app.dart';
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';
import 'display.dart';
import 'overlays.dart';

/// The screen edge a sheet slides in from.
enum KitSheetSide {
  /// The leading edge (left in left-to-right text).
  start,

  /// The trailing edge (right in left-to-right text).
  end,

  /// The top edge.
  top,

  /// The bottom edge.
  bottom,
}

class _SheetScope extends InheritedWidget {
  const _SheetScope({required this.side, required super.child});

  final KitSheetSide side;

  static KitSheetSide of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScope>()?.side ??
      KitSheetSide.end;

  @override
  bool updateShouldNotify(_SheetScope oldWidget) => side != oldWidget.side;
}

/// Slides a [KitSheet] (or any widget) in from [side].
///
/// Side sheets are [KitMetrics.sheetWidth] wide and full height; top and
/// bottom sheets are full width and as tall as their content.
Future<T?> showKitSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  KitSheetSide side = KitSheetSide.end,
  bool barrierDismissible = true,
}) {
  final KitThemeData theme = KitTheme.of(context);
  final KitMetrics metrics = KitMetricsScope.of(context);
  final KitMotion motion = theme.motion.resolve(context);
  final bool rtl = Directionality.of(context) == TextDirection.rtl;
  final bool vertical = side == KitSheetSide.top || side == KitSheetSide.bottom;
  final AlignmentGeometry alignment = switch (side) {
    KitSheetSide.start => AlignmentDirectional.centerStart,
    KitSheetSide.end => AlignmentDirectional.centerEnd,
    KitSheetSide.top => Alignment.topCenter,
    KitSheetSide.bottom => Alignment.bottomCenter,
  };
  final Offset from = switch (side) {
    KitSheetSide.start => Offset(rtl ? 1 : -1, 0),
    KitSheetSide.end => Offset(rtl ? -1 : 1, 0),
    KitSheetSide.top => const Offset(0, -1),
    KitSheetSide.bottom => const Offset(0, 1),
  };
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: theme.skin.barrier(theme),
    transitionDuration: motion.slow,
    pageBuilder: (BuildContext context, _, _) => KitTheme(
      data: theme,
      child: KitMetricsScope(
        metrics: metrics,
        child: _SheetScope(
          side: side,
          child: Align(
            alignment: alignment,
            child: SizedBox(
              width: vertical ? double.infinity : metrics.sheetWidth,
              height: vertical ? null : double.infinity,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder:
        (BuildContext context, Animation<double> animation, _, Widget child) =>
            SlideTransition(
              position: Tween<Offset>(begin: from, end: Offset.zero).animate(
                CurvedAnimation(parent: animation, curve: motion.curve),
              ),
              child: child,
            ),
  );
}

/// The content of a sheet: a title, an optional description, a body and
/// actions. Show it with [showKitSheet].
class KitSheet extends StatelessWidget {
  /// Creates a sheet.
  const KitSheet({
    super.key,
    required this.title,
    this.description,
    this.child,
    this.actions = const <Widget>[],
    this.showClose = true,
  });

  /// The title.
  final String title;

  /// Optional text under the title.
  final String? description;

  /// The body. In a side sheet it scrolls if it is too tall.
  final Widget? child;

  /// Buttons at the bottom.
  final List<Widget> actions;

  /// Whether to show a close button.
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitSheetSide side = _SheetScope.of(context);
    final bool vertical =
        side == KitSheetSide.top || side == KitSheetSide.bottom;
    final Widget header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spaceXs,
            children: <Widget>[
              Semantics(
                header: true,
                child: KitText(
                  title,
                  size: KitTextSize.lg,
                  weight: KitFontWeight.strong,
                ),
              ),
              if (description != null) KitText(description!, muted: true),
            ],
          ),
        ),
        if (showClose)
          KitIconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const KitIcon(KitGlyph.close),
            semanticLabel: 'Close',
            size: KitControlSize.sm,
          ),
      ],
    );
    final Widget footer = Wrap(
      alignment: WrapAlignment.end,
      spacing: metrics.spaceSm,
      runSpacing: metrics.spaceSm,
      children: actions,
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: KitSurface(
        part: KitPart.sheet,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(metrics.panelPadding),
            child: Column(
              mainAxisSize: vertical ? MainAxisSize.min : MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spaceLg,
              children: <Widget>[
                header,
                if (child != null)
                  vertical
                      ? child!
                      : Expanded(
                          child: SingleChildScrollView(
                            primary: false,
                            child: child,
                          ),
                        ),
                if (actions.isNotEmpty) footer,
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

/// Opens a [KitDrawer] (or any widget) from the bottom of the screen.
Future<T?> showKitDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showKitSheet<T>(
  context: context,
  builder: builder,
  side: KitSheetSide.bottom,
  barrierDismissible: barrierDismissible,
);

/// A bottom drawer with a grab handle. Drag it down to dismiss.
///
/// Its content is centered and at most [KitMetrics.dialogWidth] wide.
class KitDrawer extends StatefulWidget {
  /// Creates a drawer.
  const KitDrawer({
    super.key,
    required this.title,
    this.description,
    this.child,
    this.actions = const <Widget>[],
  });

  /// The title.
  final String title;

  /// Optional text under the title.
  final String? description;

  /// The body.
  final Widget? child;

  /// Buttons at the bottom, stacked full width.
  final List<Widget> actions;

  @override
  State<KitDrawer> createState() => _KitDrawerState();
}

class _KitDrawerState extends State<KitDrawer> {
  double _drag = 0;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final Size handle = metrics.sheetHandleSize;
    return Transform.translate(
      offset: Offset(0, _drag),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: widget.title,
        child: KitSurface(
          part: KitPart.sheet,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (DragUpdateDetails d) => setState(
                    () => _drag = (_drag + d.delta.dy).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  onVerticalDragEnd: (DragEndDetails d) {
                    if (_drag > 80 || d.primaryVelocity! > 600) {
                      Navigator.maybePop(context);
                    } else {
                      setState(() => _drag = 0);
                    }
                  },
                  child: SizedBox(
                    height: metrics.spaceLg * 2 + handle.height,
                    width: double.infinity,
                    child: Center(
                      child: SizedBox.fromSize(
                        size: handle,
                        child: const KitSurface(part: KitPart.sheetHandle),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: metrics.dialogWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      metrics.panelPadding,
                      0,
                      metrics.panelPadding,
                      metrics.panelPadding,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spaceLg,
                      children: <Widget>[
                        Column(
                          spacing: metrics.spaceXs,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: KitText(
                                widget.title,
                                size: KitTextSize.lg,
                                weight: KitFontWeight.strong,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (widget.description != null)
                              KitText(
                                widget.description!,
                                muted: true,
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                        ?widget.child,
                        for (final Widget action in widget.actions)
                          SizedBox(width: double.infinity, child: action),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks the user to confirm an action. Returns true if they confirmed.
///
/// Unlike [showKitDialog], tapping outside does not dismiss it: the user
/// has to choose.
Future<bool> showKitAlertDialog({
  required BuildContext context,
  required String title,
  String? description,
  String confirmLabel = 'Continue',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final bool? result = await showKitDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => KitDialog(
      title: title,
      description: description,
      showClose: false,
      role: SemanticsRole.alertDialog,
      actions: <Widget>[
        KitButton(
          onPressed: () => Navigator.pop(context, false),
          label: cancelLabel,
          variant: KitButtonVariant.outline,
        ),
        KitButton(
          onPressed: () => Navigator.pop(context, true),
          label: confirmLabel,
          autofocus: true,
          variant: destructive
              ? KitButtonVariant.destructive
              : KitButtonVariant.primary,
        ),
      ],
    ),
  );
  return result ?? false;
}

// ------------------------------------------------------------------ toasts

/// A button on a toast.
@immutable
class KitToastAction {
  /// Creates a toast action.
  const KitToastAction({required this.label, required this.onPressed});

  /// The button's text.
  final String label;

  /// Called when the button is pressed. The toast closes afterwards.
  final VoidCallback onPressed;
}

class _ToastEntry {
  _ToastEntry({
    required this.id,
    required this.title,
    this.description,
    this.action,
    this.destructive = false,
  });

  final int id;
  final String title;
  final String? description;
  final KitToastAction? action;
  final bool destructive;
  Timer? timer;
}

/// Hosts toasts in the bottom trailing corner of [child].
///
/// [KitApp] puts one around every app, so you normally only call
/// [KitToaster.show].
class KitToaster extends StatefulWidget {
  /// Creates a toast host.
  const KitToaster({super.key, required this.child, this.maxVisible = 3});

  /// The app content.
  final Widget child;

  /// How many toasts show at once; older ones are dropped.
  final int maxVisible;

  /// Shows a toast from the nearest [KitToaster].
  static void show(
    BuildContext context, {
    required String title,
    String? description,
    KitToastAction? action,
    bool destructive = false,
    Duration duration = const Duration(seconds: 4),
  }) {
    final _KitToasterState? state = context
        .findAncestorStateOfType<_KitToasterState>();
    assert(state != null, 'No KitToaster above this context.');
    state?._add(
      title: title,
      description: description,
      action: action,
      destructive: destructive,
      duration: duration,
    );
  }

  @override
  State<KitToaster> createState() => _KitToasterState();
}

class _KitToasterState extends State<KitToaster> {
  final List<_ToastEntry> _toasts = <_ToastEntry>[];
  int _next = 0;

  void _add({
    required String title,
    String? description,
    KitToastAction? action,
    required bool destructive,
    required Duration duration,
  }) {
    final _ToastEntry entry = _ToastEntry(
      id: _next++,
      title: title,
      description: description,
      action: action,
      destructive: destructive,
    );
    entry.timer = Timer(duration, () => _remove(entry.id));
    setState(() {
      _toasts.add(entry);
      while (_toasts.length > widget.maxVisible) {
        _toasts.removeAt(0).timer?.cancel();
      }
    });
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        description == null ? title : '$title. $description',
        Directionality.of(context),
      ),
    );
  }

  void _remove(int id) {
    if (!mounted) {
      return;
    }
    setState(() {
      _toasts.removeWhere((_ToastEntry t) {
        if (t.id == id) {
          t.timer?.cancel();
          return true;
        }
        return false;
      });
    });
  }

  @override
  void dispose() {
    for (final _ToastEntry t in _toasts) {
      t.timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Stack(
      children: <Widget>[
        widget.child,
        PositionedDirectional(
          end: metrics.spaceLg,
          bottom: metrics.spaceLg,
          width: metrics.toastWidth,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spaceSm,
              children: <Widget>[
                for (final _ToastEntry t in _toasts)
                  _Toast(
                    key: ValueKey<int>(t.id),
                    entry: t,
                    onClose: () => _remove(t.id),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({super.key, required this.entry, required this.onClose});

  final _ToastEntry entry;
  final VoidCallback onClose;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _shown = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    final _ToastEntry t = widget.entry;
    final bool instant = motion.normal == Duration.zero;
    return AnimatedSlide(
      offset: _shown || instant ? Offset.zero : const Offset(0, 0.5),
      duration: motion.normal,
      curve: motion.curve,
      child: AnimatedOpacity(
        opacity: _shown || instant ? 1 : 0,
        alwaysIncludeSemantics: true,
        duration: motion.normal,
        curve: motion.curve,
        child: Semantics(
          container: true,
          child: KitSurface(
            part: KitPart.toast,
            states: <WidgetState>{if (t.destructive) WidgetState.error},
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                metrics.spaceLg,
                metrics.spaceMd,
                metrics.spaceSm,
                metrics.spaceMd,
              ),
              child: Row(
                spacing: metrics.spaceSm,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          t.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (t.description != null)
                          Opacity(opacity: 0.8, child: Text(t.description!)),
                      ],
                    ),
                  ),
                  if (t.action != null)
                    KitButton(
                      onPressed: () {
                        t.action!.onPressed();
                        widget.onClose();
                      },
                      label: t.action!.label,
                      size: KitControlSize.sm,
                      variant: KitButtonVariant.outline,
                    ),
                  KitIconButton(
                    onPressed: widget.onClose,
                    icon: const KitIcon(KitGlyph.close),
                    semanticLabel: 'Dismiss',
                    size: KitControlSize.sm,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- accordion

/// Shows or hides [child] below a trigger, animating its height with the
/// kit's motion.
///
/// The hidden child takes no space, so the layout is the same in every kit
/// once the animation ends.
class KitCollapsible extends StatelessWidget {
  /// Creates a collapsible region.
  const KitCollapsible({
    super.key,
    required this.open,
    required this.child,
    this.trigger,
  });

  /// Whether [child] is shown.
  final bool open;

  /// The content that shows and hides.
  final Widget child;

  /// An optional widget above the content, usually the control that flips
  /// [open].
  final Widget? trigger;

  @override
  Widget build(BuildContext context) {
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    final Widget shown = open
        ? child
        : const SizedBox(width: double.infinity, height: 0);
    // AnimatedSize cannot run with a zero duration, so motion-free kits
    // (and reduced motion) swap the content directly.
    final Widget body = motion.normal == Duration.zero
        ? shown
        : ClipRect(
            child: AnimatedSize(
              duration: motion.normal,
              curve: motion.curve,
              alignment: AlignmentDirectional.topStart,
              child: shown,
            ),
          );
    if (trigger == null) {
      return body;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[trigger!, body],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('open', value: open, ifTrue: 'open'));
  }
}

/// One section of a [KitAccordion].
@immutable
class KitAccordionItem {
  /// Creates an accordion section.
  const KitAccordionItem({required this.title, required this.content});

  /// The header text.
  final String title;

  /// The content shown when the section is expanded.
  final Widget content;
}

/// A stack of sections, each of which expands to show its content.
class KitAccordion extends StatefulWidget {
  /// Creates an accordion.
  const KitAccordion({
    super.key,
    required this.items,
    this.multiple = false,
    this.initiallyExpanded = const <int>{},
    this.onChanged,
  });

  /// The sections.
  final List<KitAccordionItem> items;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// The indexes of the sections open at first.
  final Set<int> initiallyExpanded;

  /// Called with the open sections after each change.
  final ValueChanged<Set<int>>? onChanged;

  @override
  State<KitAccordion> createState() => _KitAccordionState();
}

class _KitAccordionState extends State<KitAccordion> {
  late Set<int> _open = <int>{...widget.initiallyExpanded};

  void _toggle(int i) {
    setState(() {
      if (_open.contains(i)) {
        _open.remove(i);
      } else {
        _open = widget.multiple ? <int>{..._open, i} : <int>{i};
      }
    });
    widget.onChanged?.call(Set<int>.unmodifiable(_open));
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < widget.items.length; i++) ...<Widget>[
          if (i > 0) const KitSeparator(),
          KitCollapsible(
            open: _open.contains(i),
            trigger: Semantics(
              button: true,
              expanded: _open.contains(i),
              child: KitPressable(
                onPressed: () => _toggle(i),
                selected: _open.contains(i),
                builder: (BuildContext context, Set<WidgetState> states) =>
                    KitSurface(
                      part: KitPart.accordionTrigger,
                      states: states,
                      weight: KitFontWeight.medium,
                      child: SizedBox(
                        height: metrics.accordionTriggerHeight,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: metrics.spaceSm,
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  widget.items[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              AnimatedRotation(
                                turns: _open.contains(i) ? 0.5 : 0,
                                duration: motion.normal,
                                curve: motion.curve,
                                child: const KitIcon(KitGlyph.chevronDown),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                metrics.spaceSm,
                0,
                metrics.spaceSm,
                metrics.spaceLg,
              ),
              child: widget.items[i].content,
            ),
          ),
        ],
      ],
    );
  }
}
