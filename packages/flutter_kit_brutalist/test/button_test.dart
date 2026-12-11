import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('BrutalButton calls onPressed on tap', (
    WidgetTester tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(BrutalButton(onPressed: () => taps++, child: const Text('Go'))),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });

  testWidgets('a disabled BrutalButton ignores taps and says so', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(const BrutalButton(onPressed: null, child: Text('Nope'))),
    );
    await tester.tap(find.text('Nope'), warnIfMissed: false);
    expect(
      tester.getSemantics(find.byType(BrutalButton)),
      matchesSemantics(label: 'Nope', isButton: true, hasEnabledState: true),
    );
    handle.dispose();
  });

  testWidgets('BrutalButton activates with Enter and Space when focused', (
    WidgetTester tester,
  ) async {
    var taps = 0;
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      harness(
        BrutalButton(
          focusNode: node,
          onPressed: () => taps++,
          child: const Text('Key'),
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(taps, 2);
  });

  testWidgets('BrutalButton exposes a tappable button to screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(BrutalButton(onPressed: () {}, child: const Text('Save'))),
    );
    expect(
      tester.getSemantics(find.byType(BrutalButton)),
      matchesSemantics(
        label: 'Save',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('BrutalIconButton uses its semantic label and selected state', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    var pressed = false;
    await tester.pumpWidget(
      harness(
        BrutalIconButton(
          icon: BrutalIcons.heart,
          semanticLabel: 'Like',
          selected: true,
          onPressed: () => pressed = true,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Like'));
    expect(pressed, isTrue);
    final SemanticsNode node = tester.getSemantics(
      find.bySemanticsLabel('Like'),
    );
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('pressing sinks the button onto its shadow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(BrutalButton(onPressed: () {}, child: const Text('Push'))),
    );
    final Offset before = tester.getTopLeft(find.text('Push'));
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.text('Push')),
    );
    await tester.pumpAndSettle();
    final Offset during = tester.getTopLeft(find.text('Push'));
    expect(during - before, BrutalistThemeData.light().shadowOffset);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Push')), before);
  });
}
