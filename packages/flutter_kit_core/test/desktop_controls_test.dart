import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => KitApp(
  theme: PlainKit.light(),
  home: Center(child: SizedBox(width: 480, child: child)),
);

class PingIntent extends Intent {
  const PingIntent();
}

class PingAction extends Action<PingIntent> {
  PingAction(this.onPing);
  final VoidCallback onPing;
  bool enabled = true;

  void setEnabled(bool value) {
    enabled = value;
    notifyActionListeners();
  }

  @override
  bool isEnabled(PingIntent intent) => enabled;

  @override
  Object? invoke(PingIntent intent) {
    onPing();
    return null;
  }
}

void main() {
  group('kitShortcutLabel', () {
    test('writes shortcuts for the platform', () {
      const SingleActivator save = SingleActivator(
        LogicalKeyboardKey.keyS,
        control: true,
        shift: true,
      );
      expect(
        kitShortcutLabel(save, platform: TargetPlatform.windows),
        'Ctrl+Shift+S',
      );
      expect(
        kitShortcutLabel(
          const SingleActivator(LogicalKeyboardKey.keyS, meta: true),
          platform: TargetPlatform.macOS,
        ),
        '⌘S',
      );
      expect(
        kitShortcutLabel(
          const SingleActivator(LogicalKeyboardKey.f2),
          platform: TargetPlatform.linux,
        ),
        'F2',
      );
    });
  });

  group('intents', () {
    testWidgets('a button follows its action and invokes it', (
      WidgetTester tester,
    ) async {
      int pings = 0;
      final PingAction action = PingAction(() => pings++);
      await tester.pumpWidget(
        host(
          Actions(
            actions: <Type, Action<Intent>>{PingIntent: action},
            child: const Column(
              children: <Widget>[
                KitButton(label: 'Ping', intent: PingIntent()),
                KitToolbar(
                  children: <Widget>[
                    KitToolbarButton(
                      icon: KitIcon(KitGlyph.check),
                      label: 'Ping tool',
                      intent: PingIntent(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ping'));
      await tester.tap(find.byType(KitToolbarButton));
      expect(pings, 2);
      action.setEnabled(false);
      await tester.pump();
      await tester.tap(find.text('Ping'), warnIfMissed: false);
      expect(pings, 2);
      final KitButton disabled = tester.widget(find.byType(KitButton));
      expect(disabled.onPressed, isNull);
      expect(
        tester.getSemantics(find.text('Ping')),
        isSemantics(isButton: true, isEnabled: false, hasEnabledState: true),
      );
    });

    testWidgets('a button with no action in scope is disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(const KitButton(label: 'Orphan', intent: PingIntent())),
      );
      expect(
        tester.getSemantics(find.text('Orphan')),
        isSemantics(isButton: true, isEnabled: false, hasEnabledState: true),
      );
    });

    testWidgets('a menu item shows its shortcut', (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await tester.pumpWidget(
        host(
          const KitMenuPanel(
            children: <Widget>[
              KitMenuItem(
                label: 'Save',
                shortcutActivator: SingleActivator(
                  LogicalKeyboardKey.keyS,
                  control: true,
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Ctrl+S'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('KitSpinner', () {
    testWidgets('buttons, arrow keys, ends and wrap', (
      WidgetTester tester,
    ) async {
      String value = 'b';
      Widget build({bool wrap = false}) => host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              KitSpinner<String>(
                items: const <String>['a', 'b', 'c'],
                value: value,
                wrap: wrap,
                autofocus: true,
                onChanged: (String v) => setState(() => value = v),
              ),
        ),
      );
      await tester.pumpWidget(build());
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(value, 'c');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(value, 'c');
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 'a');
      await tester.pumpWidget(build(wrap: true));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 'c');
      final Rect field = tester.getRect(find.byType(KitSpinner<String>));
      await tester.tapAt(Offset(field.right - 4, field.bottom - 4));
      await tester.pump();
      expect(value, 'b');
    });

    testWidgets('holding a button repeats', (WidgetTester tester) async {
      String value = '0';
      final List<String> items = <String>[for (int i = 0; i < 50; i++) '$i'];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitSpinner<String>(
                  items: items,
                  value: value,
                  onChanged: (String v) => setState(() => value = v),
                ),
          ),
        ),
      );
      final Rect field = tester.getRect(find.byType(KitSpinner<String>));
      final TestGesture press = await tester.startGesture(
        Offset(field.right - 4, field.top + 4),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(value, '1');
      await tester.pump(const Duration(milliseconds: 400));
      for (int i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      await press.up();
      await tester.pump();
      expect(int.parse(value), greaterThan(4));
    });
  });

  group('KitNumberField', () {
    testWidgets('typing commits, clamps and rounds; keys step', (
      WidgetTester tester,
    ) async {
      double value = 5;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitNumberField(
                  value: value,
                  min: 0,
                  max: 10,
                  step: 0.5,
                  decimals: 1,
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      expect(find.text('5.0'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '42');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(value, 10);
      expect(find.text('10.0'), findsOneWidget);
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 9.5);
      await tester.enterText(find.byType(EditableText), 'abc');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(value, 9.5);
      expect(find.text('9.5'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '3.14159');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(value, 3.1);
    });

    testWidgets('the up button stops at the top', (WidgetTester tester) async {
      double value = 9;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitNumberField(
                  value: value,
                  max: 10,
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      final Rect field = tester.getRect(find.byType(KitNumberField));
      for (int i = 0; i < 3; i++) {
        await tester.tapAt(Offset(field.right - 4, field.top + 4));
        await tester.pump();
      }
      expect(value, 10);
    });
  });

  group('toolbar and menu button', () {
    testWidgets('toggle buttons report their state', (
      WidgetTester tester,
    ) async {
      bool bold = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => KitToolbar(
              children: <Widget>[
                KitToolbarButton(
                  icon: const KitIcon(KitGlyph.dot),
                  label: 'Bold',
                  selected: bold,
                  onPressed: () => setState(() => bold = !bold),
                ),
              ],
            ),
          ),
        ),
      );
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.tap(find.byType(KitToolbarButton));
      await tester.pump();
      expect(bold, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Bold')),
        isSemantics(
          label: 'Bold',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a split button runs its action or opens its menu', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await tester.pumpWidget(
        host(
          KitMenuButton(
            label: 'Save',
            onPressed: () => log.add('save'),
            children: <Widget>[
              KitMenuItem(label: 'Save as…', onSelected: () => log.add('as')),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(log, <String>['save']);
      expect(find.text('Save as…'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Save options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save as…'));
      await tester.pumpAndSettle();
      expect(log, <String>['save', 'as']);
    });
  });

  group('KitFormLayout', () {
    testWidgets('labels line up and validation shows under the field', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> form = GlobalKey<FormState>();
      await tester.pumpWidget(
        host(
          Form(
            key: form,
            child: KitFormLayout(
              labelWidth: 100,
              children: <Widget>[
                const KitFormRow(label: 'Name', child: KitInput()),
                KitFormTextRow(
                  label: 'Host name',
                  help: 'A server.',
                  validator: (String? v) =>
                      (v ?? '').isEmpty ? 'Enter a host.' : null,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Name:'), findsOneWidget);
      expect(find.text('A server.'), findsOneWidget);
      final List<Rect> fields = <Rect>[
        for (final Element e in find.byType(KitInput).evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(fields[0].left, fields[1].left);
      expect(
        tester.getRect(find.text('Name:')).right,
        closeTo(tester.getRect(find.text('Host name:')).right, 0.01),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a host.'), findsOneWidget);
      expect(find.text('A server.'), findsNothing);
    });
  });

  group('KitScrollbar arrows', () {
    testWidgets('arrows scroll a line and stop at the ends', (
      WidgetTester tester,
    ) async {
      final ScrollController scroll = ScrollController();
      await tester.pumpWidget(
        host(
          SizedBox(
            height: 200,
            child: KitScrollArea(
              controller: scroll,
              showArrows: true,
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < 50; i++) Text('Line $i'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final Rect bar = tester.getRect(find.byType(KitScrollbar));
      expect(bar.width, KitMetrics.standard.classicScrollbarThickness);
      await tester.tapAt(Offset(bar.center.dx, bar.bottom - 4));
      await tester.pump();
      expect(scroll.offset, KitMetrics.standard.listItemHeight);
      await tester.tapAt(Offset(bar.center.dx, bar.top + 4));
      await tester.pump();
      expect(scroll.offset, 0);
      await tester.tapAt(Offset(bar.center.dx, bar.top + 4));
      await tester.pump();
      expect(scroll.offset, 0);
    });
  });

  group('status bar and busy indicator', () {
    testWidgets('fields lay out and the indicator stands still without '
        'motion', (WidgetTester tester) async {
      await tester.pumpWidget(
        KitApp(
          theme: PlainKit.light().copyWith(motion: KitMotion.none),
          home: const Center(
            child: SizedBox(
              width: 400,
              child: KitStatusBar(
                children: <Widget>[
                  Expanded(child: KitStatusField(text: 'Ready')),
                  KitStatusField(width: 80, child: KitBusyIndicator()),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(KitStatusBar)).height,
        KitMetrics.standard.statusBarHeight,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
