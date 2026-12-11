import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] inside a [MonoApp] with a roomy surface.
Future<void> pumpMono(
  WidgetTester tester,
  Widget child, {
  MonoThemeData theme = const MonoThemeData(),
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MonoApp(
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
}
