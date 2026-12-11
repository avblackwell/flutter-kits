import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';

import 'sections.dart';

/// Accent colors offered in the gallery header.
const Map<String, Color> kAccents = <String, Color>{
  'Blue': Color(0xFF3D6BFF),
  'Violet': Color(0xFF7C4DFF),
  'Teal': Color(0xFF0E9F8E),
  'Coral': Color(0xFFF0545C),
};

/// The gallery's single screen: a header, three pages of demos and a
/// floating navigation dock.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({
    super.key,
    required this.dark,
    required this.accent,
    required this.onDarkChanged,
    required this.onAccentChanged,
  });

  /// Whether dark glass is showing.
  final bool dark;

  /// The current accent color.
  final Color accent;

  /// Called to switch between light and dark glass.
  final ValueChanged<bool> onDarkChanged;

  /// Called to change the accent color.
  final ValueChanged<Color> onAccentChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int _page = 0;

  static const List<GlassNavigationItem> _destinations = <GlassNavigationItem>[
    GlassNavigationItem(
      icon: GlassIcon(GlassIcons.settings),
      label: 'Controls',
    ),
    GlassNavigationItem(icon: GlassIcon(GlassIcons.cloud), label: 'Surfaces'),
    GlassNavigationItem(icon: GlassIcon(GlassIcons.menu), label: 'Lists'),
  ];

  List<Widget> _sections() {
    switch (_page) {
      case 0:
        return const <Widget>[
          ButtonsSection(),
          TextFieldsSection(),
          SelectionSection(),
          SliderProgressSection(),
          TabsSection(),
        ];
      case 1:
        return const <Widget>[
          MenusSection(),
          DialogsSection(),
          WindowSection(),
          ChipsSection(),
          ElevationSection(),
        ];
      default:
        return const <Widget>[SettingsListSection(), ScrollbarSection()];
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      colors: widget.dark
          ? GlassBackground.darkColors
          : GlassBackground.lightColors,
      baseColor: widget.dark
          ? const Color(0xFF0B1020)
          : const Color(0xFFE9EEFF),
      child: BackdropGroup(
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _Header(
                            dark: widget.dark,
                            accent: widget.accent,
                            onDarkChanged: widget.onDarkChanged,
                            onAccentChanged: widget.onAccentChanged,
                          ),
                          const SizedBox(height: 24),
                          LayoutBuilder(
                            builder:
                                (
                                  BuildContext context,
                                  BoxConstraints constraints,
                                ) {
                                  final double width = constraints.maxWidth;
                                  final int columns = width > 1100
                                      ? 3
                                      : width > 720
                                      ? 2
                                      : 1;
                                  final double cardWidth =
                                      (width - (columns - 1) * 20) / columns;
                                  return Wrap(
                                    spacing: 20,
                                    runSpacing: 20,
                                    children: <Widget>[
                                      for (final Widget section in _sections())
                                        SizedBox(
                                          width: cardWidth,
                                          child: section,
                                        ),
                                    ],
                                  );
                                },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 20,
                child: Center(
                  child: GlassNavigationBar(
                    items: _destinations,
                    selectedIndex: _page,
                    onChanged: (int i) => setState(() => _page = i),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.dark,
    required this.accent,
    required this.onDarkChanged,
    required this.onAccentChanged,
  });

  final bool dark;
  final Color accent;
  final ValueChanged<bool> onDarkChanged;
  final ValueChanged<Color> onAccentChanged;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return Wrap(
      spacing: 16,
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
                'Glass',
                style: theme.textTheme.display.copyWith(
                  color: theme.foregroundColor,
                ),
              ),
            ),
            Text(
              'Frosted panels, blurred backdrops, thin light borders.',
              style: theme.textTheme.body.copyWith(
                color: theme.secondaryForegroundColor,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            GlassSelect<Color>(
              width: 150,
              semanticLabel: 'Accent color',
              value: accent,
              onChanged: onAccentChanged,
              options: <GlassSelectOption<Color>>[
                for (final MapEntry<String, Color> e in kAccents.entries)
                  GlassSelectOption<Color>(value: e.value, label: e.key),
              ],
            ),
            const SizedBox(width: 12),
            GlassTooltip(
              message: dark ? 'Switch to light glass' : 'Switch to dark glass',
              child: GlassIconButton(
                semanticLabel: dark
                    ? 'Switch to light glass'
                    : 'Switch to dark glass',
                icon: GlassIcon(dark ? GlassIcons.sun : GlassIcons.moon),
                onPressed: () => onDarkChanged(!dark),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
