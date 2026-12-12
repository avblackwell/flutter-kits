import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_gallery/gallery.dart';
import 'package:flutter_kit_gallery/kits.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the gallery page under [kit] at [density] and returns the rect of
/// every shared widget (and every painted surface inside them), in tree
/// order.
Future<List<Rect>> layoutOf(
  WidgetTester tester,
  GalleryKit kit, {
  KitDensity density = KitDensity.standard,
}) async {
  await tester.pumpWidget(
    KitApp(
      theme: kit.theme,
      density: density,
      home: GalleryPage(
        kit: kit,
        onKitChanged: (_) {},
        density: density,
        onDensityChanged: (_) {},
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  final Finder shared = find.byWidgetPredicate(
    (Widget w) => w.runtimeType.toString().startsWith('Kit'),
    skipOffstage: false,
  );
  final int count = shared.evaluate().length;
  return <Rect>[for (int i = 0; i < count; i++) tester.getRect(shared.at(i))];
}

void main() {
  setUp(() {
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = const Size(1000, 2400)
      ..devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  for (final KitDensity density in KitDensity.values) {
    testWidgets('every kit lays out the gallery identically ($density)', (
      WidgetTester tester,
    ) async {
      final List<Rect> reference = await layoutOf(
        tester,
        GalleryKit.plain,
        density: density,
      );
      expect(reference.length, greaterThan(100));
      for (final GalleryKit kit in GalleryKit.values.skip(1)) {
        final List<Rect> rects = await layoutOf(tester, kit, density: density);
        expect(rects.length, reference.length, reason: '${kit.label} count');
        for (int i = 0; i < rects.length; i++) {
          expect(rects[i], reference[i], reason: '${kit.label}, widget #$i');
        }
      }
    });
  }

  // Overlays are laid out by the shared library too, so opening one must
  // give the same rects under every kit.
  final Map<String, Finder Function()> overlays = <String, Finder Function()>{
    'dropdown menu': () => find.byKey(const ValueKey<String>('dropdown')),
    'popover': () => find.byKey(const ValueKey<String>('popover')),
    'menubar menu': () => find.text('File'),
    'sheet': () => find.text('Sheet'),
    'drawer': () => find.text('Drawer'),
    'alert dialog': () => find.text('Alert dialog'),
    'command palette': () => find.text('Command palette'),
  };
  for (final MapEntry<String, Finder Function()> overlay in overlays.entries) {
    testWidgets('every kit lays out the open ${overlay.key} identically', (
      WidgetTester tester,
    ) async {
      Future<List<Rect>> openUnder(GalleryKit kit) async {
        await layoutOf(tester, kit);
        final Finder trigger = overlay.value();
        // The gallery has looping animations (spinner, skeleton), so pump a
        // fixed time instead of settling.
        await tester.ensureVisible(trigger);
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(trigger);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final Finder shared = find.byWidgetPredicate(
          (Widget w) => w.runtimeType.toString().startsWith('Kit'),
        );
        final int count = shared.evaluate().length;
        final List<Rect> rects = <Rect>[
          for (int i = 0; i < count; i++) tester.getRect(shared.at(i)),
        ];
        // Close it again so the next kit starts from a clean page.
        await tester.pumpWidget(const SizedBox());
        return rects;
      }

      final List<Rect> reference = await openUnder(GalleryKit.plain);
      for (final GalleryKit kit in GalleryKit.values.skip(1)) {
        final List<Rect> rects = await openUnder(kit);
        expect(rects.length, reference.length, reason: '${kit.label} count');
        for (int i = 0; i < rects.length; i++) {
          expect(rects[i], reference[i], reason: '${kit.label}, widget #$i');
        }
      }
    });
  }

  testWidgets('density changes layout, kits do not', (
    WidgetTester tester,
  ) async {
    final List<Rect> standard = await layoutOf(tester, GalleryKit.retro95);
    final List<Rect> compact = await layoutOf(
      tester,
      GalleryKit.retro95,
      density: KitDensity.compact,
    );
    expect(compact, isNot(equals(standard)));
  });

  testWidgets('swapping the kit at runtime keeps state and layout', (
    WidgetTester tester,
  ) async {
    GalleryKit kit = GalleryKit.retro95;
    late StateSetter setOuter;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          setOuter = setState;
          return KitApp(
            theme: kit.theme,
            home: GalleryPage(
              kit: kit,
              onKitChanged: (_) {},
              density: KitDensity.standard,
              onDensityChanged: (_) {},
            ),
          );
        },
      ),
    );
    await tester.pump();
    // Change some state, then swap the kit underneath it.
    await tester.tap(find.text('Accept terms'));
    await tester.pump();
    final Rect before = tester.getRect(find.text('Notifications'));
    setOuter(() => kit = GalleryKit.glass);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      KitTheme.of(tester.element(find.text('Accept terms'))).name,
      'Glass',
    );
    final Finder terms = find.ancestor(
      of: find.text('Accept terms'),
      matching: find.byType(KitCheckbox),
    );
    expect(tester.widget<KitCheckbox>(terms).value, isFalse);
    expect(tester.getRect(find.text('Notifications')), before);
  });

  testWidgets('each kit paints differently', (WidgetTester tester) async {
    await layoutOf(tester, GalleryKit.glass);
    expect(find.byType(BackdropFilter), findsWidgets);
    await layoutOf(tester, GalleryKit.retro95);
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
