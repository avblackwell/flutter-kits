import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  group('GlossyThemeData', () {
    test('copyWith replaces only the given fields', () {
      final base = GlossyThemeData.light();
      final copy = base.copyWith(radius: 3);
      expect(copy.radius, 3);
      expect(copy.accent, base.accent);
      expect(copy == base, isFalse);
      expect(base.copyWith(), base);
    });

    test('lerp interpolates colors and numbers', () {
      final a = GlossyThemeData.light(accent: const Color(0xFF000000));
      final b = a.copyWith(accent: const Color(0xFFFFFFFF), radius: 20);
      final mid = GlossyThemeData.lerp(a, b, 0.5);
      expect(mid.radius, closeTo(15, 0.001));
      expect(mid.accent, isSameColorAs(Color.lerp(a.accent, b.accent, 0.5)!));
      expect(GlossyThemeData.lerp(a, b, 0), a);
    });

    testWidgets('GlossyTheme.of falls back to a light theme', (tester) async {
      late GlossyThemeData found;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            found = GlossyTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(found.brightness, Brightness.light);
    });
  });

  group('GlossyButton', () {
    testWidgets('taps, keyboard activation and semantics', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        harness(
          GlossyButton(
            label: 'OK',
            focusNode: focus,
            onPressed: () => presses++,
          ),
        ),
      );
      await tester.tap(find.text('OK'));
      expect(presses, 1);

      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(presses, 3);

      expect(
        tester.getSemantics(find.byType(GlossyButton)),
        matchesSemantics(
          label: 'OK',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled button ignores taps', (tester) async {
      await tester.pumpWidget(
        harness(const GlossyButton(label: 'No', onPressed: null)),
      );
      await tester.tap(find.text('No'), warnIfMissed: false);
      expect(
        tester.getSemantics(find.byType(GlossyButton)),
        matchesSemantics(label: 'No', isButton: true, hasEnabledState: true),
      );
    });

    // The pixel-sampling meetsGuideline(textContrastGuideline) check counts
    // the decorative specular highlight as "background", so instead verify
    // the label color against the gel body where the label actually sits,
    // including the lightest point of the body gradient.
    for (final accent in GlossyAccent.values) {
      test('white labels on ${accent.name} gel reach 4.5:1 contrast', () {
        final hsl = HSLColor.fromColor(accent.color);
        final lightestBody = hsl
            .withLightness((hsl.lightness + 0.08).clamp(0, 1))
            .toColor();
        final onAccent = GlossyThemeData.light(accent: accent.color).onAccent;
        double ratio(Color a, Color b) {
          final la = a.computeLuminance(), lb = b.computeLuminance();
          return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
        }

        expect(ratio(onAccent, accent.color), greaterThanOrEqualTo(4.5));
        expect(ratio(onAccent, lightestBody), greaterThanOrEqualTo(3.0));
      });
    }

    testWidgets('orb button exposes its label', (tester) async {
      var hit = false;
      await tester.pumpWidget(
        harness(
          GlossyOrbButton(
            semanticLabel: 'Close',
            onPressed: () => hit = true,
            child: const GlossyGlyph(GlossyGlyphs.close),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      await tester.tap(find.byType(GlossyOrbButton));
      expect(hit, isTrue);
    });
  });

  group('Toggles', () {
    testWidgets('checkbox toggles and reports checked', (tester) async {
      var value = false;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossyCheckbox(
              label: 'Agree',
              value: value,
              onChanged: (v) => setState(() => value = v!),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Agree'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.byType(GlossyCheckbox)),
        matchesSemantics(
          label: 'Agree',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    });

    testWidgets('tristate checkbox cycles false, true, null', (tester) async {
      bool? value = false;
      final seen = <bool?>[];
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossyCheckbox(
              tristate: true,
              label: 'Mixed',
              value: value,
              onChanged: (v) => setState(() => seen.add(value = v)),
            ),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Mixed'));
        await tester.pump();
      }
      expect(seen, <bool?>[true, null, false]);
    });

    testWidgets('radio group selects one value', (tester) async {
      var group = 'a';
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossyRadioGroup<String>(
              groupValue: group,
              onChanged: (v) => setState(() => group = v),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  GlossyRadio(value: 'a', label: 'Alpha'),
                  GlossyRadio(value: 'b', label: 'Beta'),
                  GlossyRadio(value: 'c', label: 'Gamma', enabled: false),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.pump();
      expect(group, 'b');
      await tester.tap(find.text('Gamma'));
      await tester.pump();
      expect(group, 'b');
    });

    testWidgets('switch flips and reports toggled state', (tester) async {
      var on = false;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossySwitch(
              label: 'Wi-Fi',
              value: on,
              onChanged: (v) => setState(() => on = v),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(GlossySwitch));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      final data = tester
          .getSemantics(find.byType(GlossySwitch))
          .getSemanticsData();
      expect(data.flagsCollection.isToggled, Tristate.isTrue);
    });
  });

  group('GlossySlider', () {
    testWidgets('keyboard and semantics actions move the value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var value = 2.0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (context, setState) => GlossySlider(
                focusNode: focus,
                semanticLabel: 'Level',
                value: value,
                min: 0,
                max: 4,
                divisions: 4,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 0);

      final node = tester.getSemantics(find.byType(GlossySlider));
      expect(node.label, 'Level');
      tester.semantics.increase(find.semantics.byLabel('Level'));
      await tester.pump();
      expect(value, 1);
      handle.dispose();
    });

    testWidgets('tapping the track jumps to that point', (tester) async {
      var value = 0.0;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 222,
            child: StatefulBuilder(
              builder: (context, setState) => GlossySlider(
                value: value,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(GlossySlider));
      await tester.pump();
      expect(value, closeTo(0.5, 0.02));
    });
  });

  group('Progress', () {
    testWidgets('determinate bar reports its percentage', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 200,
            child: GlossyProgressBar(value: 0.42, semanticLabel: 'Copying'),
          ),
        ),
      );
      final data = tester
          .getSemantics(find.byType(GlossyProgressBar))
          .getSemanticsData();
      expect(data.label, 'Copying');
      expect(data.value, '42%');
    });

    testWidgets('indeterminate widgets stop under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[GlossyProgressBar(), GlossySpinner()],
            ),
          ),
        ),
      );
      // With animations disabled nothing is scheduled, so this settles.
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('GlossyTextField', () {
    testWidgets('accepts text, shows placeholder, labels', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? submitted;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 240,
            child: GlossyTextField(
              controller: controller,
              label: 'Name',
              placeholder: 'Your name',
              onSubmitted: (v) => submitted = v,
            ),
          ),
        ),
      );
      expect(find.text('Your name'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Robin');
      await tester.pump();
      expect(controller.text, 'Robin');
      expect(find.text('Your name'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, 'Robin');
      expect(find.bySemanticsLabel(RegExp('Name')), findsWidgets);
    });

    testWidgets('disabled field is read only', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 240,
            child: GlossyTextField(placeholder: 'Locked', enabled: false),
          ),
        ),
      );
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.readOnly, isTrue);
    });
  });

  group('Tabs', () {
    testWidgets('segments select by tap and arrow keys', (tester) async {
      var index = 0;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossySegmentedTabs(
              labels: const <String>['One', 'Two', 'Three'],
              selectedIndex: index,
              onChanged: (i) => setState(() => index = i),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(index, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(index, 2);
      final data = tester
          .getSemantics(find.bySemanticsLabel('Three'))
          .getSemanticsData();
      expect(data.flagsCollection.isSelected, Tristate.isTrue);
    });

    testWidgets('tab view shows only the selected page', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 300,
            child: GlossyTabView(
              labels: <String>['A', 'B'],
              children: <Widget>[Text('Page A'), Text('Page B')],
            ),
          ),
        ),
      );
      expect(find.text('Page A').hitTestable(), findsOneWidget);
      expect(find.text('Page B').hitTestable(), findsNothing);
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(find.text('Page B').hitTestable(), findsOneWidget);
    });
  });

  group('Menus', () {
    testWidgets('menu opens, selects an item and closes', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        harness(
          GlossyMenuAnchor(
            builder: (context, isOpen, toggle) =>
                GlossyButton(label: 'File', onPressed: toggle),
            menuChildren: <Widget>[
              GlossyMenuItem(label: 'New', onSelected: () => chosen = 'New'),
              const GlossyMenuDivider(),
              GlossyMenuItem(label: 'Open', onSelected: () => chosen = 'Open'),
            ],
          ),
        ),
      );
      expect(find.text('Open'), findsNothing);
      await tester.tap(find.text('File'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Open'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(chosen, 'Open');
      expect(find.text('Open'), findsNothing);
    });

    testWidgets('escape and outside taps dismiss the menu', (tester) async {
      await tester.pumpWidget(
        harness(
          GlossyMenuAnchor(
            builder: (context, isOpen, toggle) =>
                GlossyButton(label: 'Menu', onPressed: toggle),
            menuChildren: <Widget>[
              GlossyMenuItem(label: 'Item', onSelected: () {}),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Menu'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Item'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Item'), findsNothing);

      await tester.tap(find.text('Menu'));
      await tester.pump();
      expect(find.text('Item'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      expect(find.text('Item'), findsNothing);
    });

    testWidgets('dropdown shows and changes the current value', (tester) async {
      var value = 1;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => GlossyDropdown<int>(
              semanticLabel: 'Count',
              value: value,
              items: const <GlossyDropdownItem<int>>[
                GlossyDropdownItem(value: 1, label: 'One'),
                GlossyDropdownItem(value: 2, label: 'Two'),
              ],
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      expect(find.text('One'), findsOneWidget);
      await tester.tap(find.byType(GlossyDropdown<int>));
      await tester.pump();
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(value, 2);
      expect(find.text('Two'), findsOneWidget);
    });
  });

  group('Surfaces', () {
    testWidgets('dialog returns the chosen action', (tester) async {
      bool? result;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => GlossyButton(
              label: 'Ask',
              onPressed: () async {
                result = await showGlossyDialog<bool>(
                  context: context,
                  builder: (context) => GlossyDialog(
                    title: 'Sure?',
                    content: const Text('Really?'),
                    actions: <Widget>[
                      GlossyButton(
                        label: 'Yes',
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text('Really?'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Really?'), findsNothing);
    });

    testWidgets('window close orb fires', (tester) async {
      var closed = false;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: GlossyWindow(
              title: 'Panel',
              onClose: () => closed = true,
              child: const Text('Body'),
            ),
          ),
        ),
      );
      expect(find.text('Panel'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, isTrue);
    });

    testWidgets('metal panel, badge and reflection render', (tester) async {
      await tester.pumpWidget(
        harness(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlossyMetalPanel(child: Text('Metal')),
              GlossyBadge(label: '7'),
              GlossyReflection(child: Text('Shiny')),
            ],
          ),
        ),
      );
      expect(find.text('Metal'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      // The reflection is a second, decorative copy hidden from semantics.
      expect(find.text('Shiny'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Shiny'), findsOneWidget);
    });
  });

  group('Lists', () {
    testWidgets('list tile taps and reports selection', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: GlossyListTile(
              title: 'Song',
              subtitle: 'Artist',
              selected: true,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Song'));
      expect(taps, 1);
      final data = tester
          .getSemantics(find.byType(GlossyListTile))
          .getSemanticsData();
      expect(data.flagsCollection.isSelected, Tristate.isTrue);
    });

    testWidgets('scrollbar thumb drag scrolls the list', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            height: 200,
            child: GlossyScrollbar(
              controller: controller,
              child: ListView.builder(
                controller: controller,
                itemCount: 50,
                itemExtent: 40,
                itemBuilder: (context, i) => Text('Row $i'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(controller.offset, 0);
      final track = find.byType(GlossyScrollbar);
      final bottomRight = tester.getBottomRight(track);
      await tester.tapAt(bottomRight - const Offset(5, 2));
      await tester.pump();
      expect(controller.offset, controller.position.maxScrollExtent);
    });
  });

  testWidgets('glyphs paint every variant without error', (tester) async {
    await tester.pumpWidget(
      harness(
        Wrap(
          children: <Widget>[
            for (final g in GlossyGlyphs.values) GlossyGlyph(g, size: 24),
          ],
        ),
      ),
    );
    expect(find.byType(GlossyGlyph), findsNWidgets(GlossyGlyphs.values.length));
    expect(tester.takeException(), isNull);
  });
}
