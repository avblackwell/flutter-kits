import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  group('PixelButton', () {
    testWidgets('taps, exposes button semantics and meets guidelines', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        pixelApp(PixelButton(onPressed: () => taps++, label: 'Start')),
      );
      await tester.tap(find.text('Start'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(PixelButton)),
        matchesSemantics(
          label: 'Start',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('activates from the keyboard', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        pixelApp(
          PixelButton(onPressed: () => taps++, label: 'Go', autofocus: true),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('is inert when disabled', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pixelApp(const PixelButton(onPressed: null, label: 'Locked')),
      );
      await tester.tap(find.text('Locked'), warnIfMissed: false);
      expect(
        tester.getSemantics(find.byType(PixelButton)),
        matchesSemantics(
          label: 'Locked',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('icon button has its semantic label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        pixelApp(
          PixelIconButton(
            onPressed: () => taps++,
            icon: PixelIcons.plus,
            semanticLabel: 'Add',
          ),
        ),
      );
      await tester.tap(find.byType(PixelIconButton));
      expect(taps, 1);
      expect(find.bySemanticsLabel('Add'), findsOneWidget);
      handle.dispose();
    });
  });

  group('toggles', () {
    testWidgets('checkbox toggles from box and label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool value = false;
      await tester.pumpWidget(
        pixelApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                PixelCheckbox(
                  value: value,
                  label: 'Music',
                  onChanged: (bool v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.text('Music'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.byType(PixelCheckbox)),
        matchesSemantics(
          label: 'Music',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('radios select through RadioGroup', (
      WidgetTester tester,
    ) async {
      String? value = 'a';
      await tester.pumpWidget(
        pixelApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                RadioGroup<String>(
                  groupValue: value,
                  onChanged: (String? v) => setState(() => value = v),
                  child: const Column(
                    children: <Widget>[
                      PixelRadio<String>(value: 'a', label: 'Alpha'),
                      PixelRadio<String>(value: 'b', label: 'Beta'),
                      PixelRadio<String>(
                        value: 'c',
                        label: 'Gamma',
                        enabled: false,
                      ),
                    ],
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.pump();
      expect(value, 'b');
      await tester.tap(find.text('Gamma'), warnIfMissed: false);
      await tester.pump();
      expect(value, 'b');
    });

    testWidgets('switch toggles and reports toggled state', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool value = false;
      await tester.pumpWidget(
        pixelApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                PixelSwitch(
                  value: value,
                  label: 'Shake',
                  onChanged: (bool v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.byType(PixelSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      final SemanticsNode node = tester.getSemantics(find.byType(PixelSwitch));
      expect(node.flagsCollection.isToggled, Tristate.isTrue);
      handle.dispose();
    });
  });

  group('PixelSlider', () {
    testWidgets('steps with arrow keys and semantics actions', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      double value = 2;
      await tester.pumpWidget(
        pixelApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                PixelSlider(
                  value: value,
                  min: 0,
                  max: 4,
                  divisions: 4,
                  focusNode: focus,
                  semanticLabel: 'Speed',
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, 1);

      final SemanticsNode node = tester.getSemantics(find.byType(PixelSlider));
      expect(node.label, 'Speed');
      expect(node.value, '25%');
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pump();
      expect(value, 2);
      handle.dispose();
    });

    testWidgets('tapping the track seeks', (WidgetTester tester) async {
      double value = 0;
      await tester.pumpWidget(
        pixelApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                PixelSlider(
                  value: value,
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      final Rect rect = tester.getRect(find.byType(PixelSlider));
      await tester.tapAt(rect.centerRight - const Offset(2, 0));
      expect(value, closeTo(1, 0.02));
    });
  });

  testWidgets('PixelTextField edits text and merges its label', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    String? submitted;
    await tester.pumpWidget(
      pixelApp(
        PixelTextField(
          controller: controller,
          label: 'Name',
          hintText: 'Type a name',
          maxLength: 5,
          onSubmitted: (String v) => submitted = v,
        ),
      ),
    );
    expect(find.text('Type a name'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Hero of time');
    await tester.pump();
    expect(controller.text, 'Hero ');
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'Hero ');
    final SemanticsNode node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('Name'));
    handle.dispose();
  });

  testWidgets('PixelTabs switch panels and use tab roles', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int index = 0;
    await tester.pumpWidget(
      pixelApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => PixelTabs(
            selectedIndex: index,
            onChanged: (int i) => setState(() => index = i),
            tabs: const <PixelTab>[
              PixelTab(label: 'One'),
              PixelTab(label: 'Two'),
            ],
            children: const <Widget>[Text('first'), Text('second')],
          ),
        ),
      ),
    );
    expect(find.text('first'), findsOneWidget);
    await tester.tap(find.text('Two'));
    await tester.pump();
    expect(find.text('second'), findsOneWidget);
    expect(find.text('first'), findsNothing);
    final SemanticsNode tab = tester.getSemantics(
      find.byType(PixelTappable).at(1),
    );
    expect(tab.role, SemanticsRole.tab);
    expect(tab.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  group('menus', () {
    testWidgets('PixelMenu runs callbacks and skips disabled items', (
      WidgetTester tester,
    ) async {
      final List<String> chosen = <String>[];
      await tester.pumpWidget(
        pixelApp(
          PixelMenu(
            items: <PixelMenuItem>[
              PixelMenuItem(label: 'Attack', onSelected: () => chosen.add('a')),
              const PixelMenuItem(label: 'Run'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Attack'));
      await tester.tap(find.text('Run'), warnIfMissed: false);
      expect(chosen, <String>['a']);
    });

    testWidgets('PixelMenuButton opens, selects and closes', (
      WidgetTester tester,
    ) async {
      String? chosen;
      await tester.pumpWidget(
        pixelApp(
          PixelMenuButton(
            label: 'Options',
            items: <PixelMenuItem>[
              PixelMenuItem(
                label: 'New game',
                onSelected: () => chosen = 'new',
              ),
            ],
          ),
        ),
      );
      expect(find.text('New game'), findsNothing);
      await tester.tap(find.text('Options'));
      await tester.pumpAndSettle();
      expect(find.text('New game'), findsOneWidget);
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();
      expect(chosen, 'new');
      expect(find.text('New game'), findsNothing);

      await tester.tap(find.text('Options'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('New game'), findsNothing);
    });
  });

  group('dialogs', () {
    testWidgets('PixelDialogBox types, skips and pages', (
      WidgetTester tester,
    ) async {
      int finished = 0;
      await tester.pumpWidget(
        pixelApp(
          PixelDialogBox(
            speaker: 'Sage',
            pages: const <String>['Hello there', 'Bye'],
            onFinished: () => finished++,
          ),
          disableAnimations: false,
        ),
      );
      // Screen readers get the full page immediately.
      expect(find.bySemanticsLabel(RegExp('Hello there')), findsOneWidget);
      String visible() {
        final RichText text = tester.widget<RichText>(
          find.descendant(
            of: find.byType(PixelTypewriterText),
            matching: find.byType(RichText),
          ),
        );
        // Revealed characters are drawn; the rest are transparent.
        final StringBuffer shown = StringBuffer();
        text.text.visitChildren((InlineSpan span) {
          if (span is TextSpan &&
              span.text != null &&
              span.style?.color != const Color(0x00000000)) {
            shown.write(span.text);
          }
          return true;
        });
        return shown.toString();
      }

      await tester.pump(const Duration(milliseconds: 105));
      expect(visible().length, inInclusiveRange(1, 4));
      await tester.tap(find.byType(PixelDialogBox));
      await tester.pump();
      expect(visible(), 'Hello there');
      await tester.tap(find.byType(PixelDialogBox));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(visible(), 'Bye');
      await tester.tap(find.byType(PixelDialogBox));
      await tester.pump();
      expect(finished, 1);
    });

    testWidgets('showPixelDialog returns the popped value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool? result;
      await tester.pumpWidget(
        pixelApp(
          Builder(
            builder: (BuildContext context) => PixelButton(
              label: 'Open',
              onPressed: () async {
                result = await showPixelDialog<bool>(
                  context: context,
                  builder: (BuildContext context) => PixelAlertDialog(
                    title: 'Save?',
                    content: const Text('Overwrite slot 1'),
                    actions: <Widget>[
                      PixelButton(
                        label: 'Yes',
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Overwrite slot 1'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Overwrite slot 1'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Overwrite slot 1'), findsNothing);
      expect(result, isNull);
      handle.dispose();
    });
  });

  group('bars', () {
    testWidgets('health bar reports value and draws a damage trail', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      Widget bar(double v) => pixelApp(
        PixelHealthBar(value: v, max: 100),
        disableAnimations: false,
      );
      await tester.pumpWidget(bar(80));
      expect(find.text('80/100'), findsOneWidget);
      final SemanticsNode node = tester.getSemantics(
        find.byType(PixelHealthBar),
      );
      expect(node.label, 'HP');
      expect(node.value, '80 of 100');
      await tester.pumpWidget(bar(20));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('20/100'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('heart meter rounds to halves', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pixelApp(const PixelHeartMeter(value: 2.4, maxHearts: 3)),
      );
      expect(
        tester.getSemantics(find.byType(PixelHeartMeter)).value,
        '2.5 of 3 hearts',
      );
      handle.dispose();
    });

    testWidgets('indeterminate progress bar animates without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        pixelApp(const PixelProgressBar(value: null), disableAnimations: false),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      // Unmount so the repeating animation stops.
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('PixelListTile taps and reports selection', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int taps = 0;
    await tester.pumpWidget(
      pixelApp(
        PixelListTile(
          title: 'Potion',
          subtitle: 'Restores 20 HP',
          leading: const PixelIcon(PixelIcons.potion),
          selected: true,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Potion'));
    expect(taps, 1);
    final SemanticsNode node = tester.getSemantics(find.byType(PixelListTile));
    expect(node.label, contains('Potion'));
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('PixelScrollbar wraps a scrollable', (WidgetTester tester) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      pixelApp(
        SizedBox(
          height: 100,
          child: PixelScrollbar(
            controller: controller,
            child: ListView(
              controller: controller,
              children: <Widget>[for (int i = 0; i < 40; i++) Text('row $i')],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(RawScrollbar), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('decorative icons are hidden, labeled icons are announced', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      pixelApp(
        const Row(
          children: <Widget>[
            PixelIcon(PixelIcons.heart),
            PixelIcon(PixelIcons.star, semanticLabel: 'Favorite'),
            PixelBadge(label: 'NEW'),
            PixelCounter(
              icon: PixelIcons.coin,
              value: 7,
              semanticLabel: 'Coins',
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Favorite'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('×7'), findsOneWidget);
    handle.dispose();
  });
}
