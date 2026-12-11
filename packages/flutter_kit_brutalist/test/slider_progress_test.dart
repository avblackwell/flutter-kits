import 'dart:ui' show SemanticsAction;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  Widget slider({
    required double Function() value,
    required ValueChanged<double> set,
    int? divisions,
    FocusNode? node,
  }) {
    return SizedBox(
      width: 300,
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => BrutalSlider(
          value: value(),
          divisions: divisions,
          focusNode: node,
          semanticLabel: 'Volume',
          onChanged: (double v) => setState(() => set(v)),
        ),
      ),
    );
  }

  testWidgets('BrutalSlider moves with arrow keys, Home and End', (
    WidgetTester tester,
  ) async {
    double v = 0.5;
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      harness(
        slider(
          value: () => v,
          set: (double x) => v = x,
          divisions: 10,
          node: node,
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(v, closeTo(0.6, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(v, closeTo(0.4, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(v, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(v, 0);
  });

  testWidgets('BrutalSlider follows a drag and snaps to divisions', (
    WidgetTester tester,
  ) async {
    double v = 0;
    await tester.pumpWidget(
      harness(slider(value: () => v, set: (double x) => v = x, divisions: 4)),
    );
    final Rect r = tester.getRect(find.byType(BrutalSlider));
    await tester.dragFrom(
      r.centerLeft + const Offset(13, 0),
      Offset(r.width, 0),
    );
    await tester.pump();
    expect(v, 1);
    await tester.tapAt(r.center);
    await tester.pump();
    expect(v, 0.5);
  });

  testWidgets('BrutalSlider exposes value and increase/decrease', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    double v = 0.5;
    await tester.pumpWidget(
      harness(slider(value: () => v, set: (double x) => v = x)),
    );
    final SemanticsNode node = tester.getSemantics(find.byType(BrutalSlider));
    expect(node.label, 'Volume');
    expect(node.value, '50%');
    expect(node.increasedValue, '55%');
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await tester.pump();
    expect(v, closeTo(0.55, 1e-9));
    handle.dispose();
  });

  testWidgets('BrutalProgressBar reports a percentage', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        const SizedBox(
          width: 200,
          child: BrutalProgressBar(value: 0.42, semanticLabel: 'Upload'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final SemanticsNode node = tester.getSemantics(
      find.byType(BrutalProgressBar),
    );
    expect(node.label, 'Upload');
    expect(node.value, '42%');
    handle.dispose();
  });

  testWidgets('indeterminate indicators hold still under reduced motion', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      harness(
        const SizedBox(
          width: 200,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[BrutalProgressBar(), BrutalSpinner()],
          ),
        ),
      ),
    );
    // Would time out if anything were still repeating.
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
