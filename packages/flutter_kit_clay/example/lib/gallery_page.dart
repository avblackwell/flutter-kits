import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';

import 'main.dart';
import 'sections.dart';

/// The single scrolling gallery page, laid out in one to three columns.
class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final GallerySettings settings = GallerySettings.of(context);
    final bool dark = settings.brightness == Brightness.dark;
    const List<Widget> sections = <Widget>[
      ButtonsSection(),
      SelectionSection(),
      TextFieldsSection(),
      SlidersSection(),
      TabsSection(),
      ProgressSection(),
      MenusDialogsSection(),
      ListSection(),
      SurfacesSection(),
    ];

    return SafeArea(
      child: ClayScrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 40),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final int columns = c.maxWidth >= 1150
                  ? 3
                  : c.maxWidth >= 740
                  ? 2
                  : 1;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: 20,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              'Soft Clay',
                              style: theme.headlineStyle,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Puffy, pastel widgets for Flutter',
                            style: theme.captionStyle.copyWith(fontSize: 15),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          for (final GalleryPalette p in GalleryPalette.values)
                            ClayChip(
                              label: p.label,
                              selected: p == settings.palette,
                              onSelected: (_) => settings.onPaletteChanged(p),
                            ),
                          const SizedBox(width: 4),
                          ClayIconButton(
                            semanticLabel: dark
                                ? 'Switch to light mode'
                                : 'Switch to dark mode',
                            icon: ClayGlyph(
                              dark ? ClayGlyphs.sun : ClayGlyphs.moon,
                            ),
                            tone: ClayTone.secondary,
                            onPressed: () => settings.onBrightnessChanged(
                              dark ? Brightness.light : Brightness.dark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (int col = 0; col < columns; col++) ...<Widget>[
                        if (col > 0) const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (
                                int i = col;
                                i < sections.length;
                                i += columns
                              ) ...<Widget>[
                                sections[i],
                                const SizedBox(height: 28),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
