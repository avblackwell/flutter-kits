import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';

import 'sections.dart';

/// One scrolling page with a card for every widget family in the kit.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({
    super.key,
    required this.dark,
    required this.soft,
    required this.onDarkChanged,
    required this.onSoftChanged,
  });

  /// Whether the dark theme is on.
  final bool dark;

  /// Whether rounded corners are on.
  final bool soft;

  /// Toggles the dark theme.
  final ValueChanged<bool> onDarkChanged;

  /// Toggles rounded corners.
  final ValueChanged<bool> onSoftChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

const List<BrutalTone> _headerTones = <BrutalTone>[
  BrutalTone.primary,
  BrutalTone.secondary,
  BrutalTone.accent,
  BrutalTone.success,
  BrutalTone.warning,
];

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    const List<(String, Widget)> sections = <(String, Widget)>[
      ('Buttons', ButtonsSection()),
      ('Text fields', TextFieldsSection()),
      ('Checkboxes & radios', ChecksSection()),
      ('Switches & sliders', SwitchesSection()),
      ('Progress', ProgressSection()),
      ('Tabs', TabsSection()),
      ('Menus & dropdowns', MenusSection()),
      ('Dialogs & windows', DialogsSection()),
      ('List tiles', ListSection()),
      ('Chips & badges', ChipsSection()),
      ('Alerts', AlertsSection()),
      ('Scrollbar', ScrollbarSection()),
      ('Icons', IconsSection()),
    ];

    return ColoredBox(
      color: theme.colors.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BrutalTopBar(
            title: 'BRUTALIST KIT',
            actions: <Widget>[
              BrutalTooltip(
                message: widget.soft ? 'Square corners' : 'Soft corners',
                child: BrutalIconButton(
                  icon: BrutalIcons.star,
                  semanticLabel: 'Soft corners',
                  selected: widget.soft,
                  onPressed: () => widget.onSoftChanged(!widget.soft),
                ),
              ),
              BrutalTooltip(
                message: widget.dark ? 'Light theme' : 'Dark theme',
                child: BrutalIconButton(
                  icon: BrutalIcons.bolt,
                  semanticLabel: 'Dark theme',
                  selected: widget.dark,
                  onPressed: () => widget.onDarkChanged(!widget.dark),
                ),
              ),
            ],
          ),
          const BrutalMarquee(
            text: 'Thick lines  ·  hard shadows  ·  loud colors  ·  no blur',
          ),
          Expanded(
            child: BrutalScrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  theme.spacing * 3,
                  theme.spacing * 3,
                  theme.spacing * 5,
                  theme.spacing * 6,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final double gap = theme.spacing * 3;
                    final int columns = c.maxWidth >= 1100
                        ? 3
                        : c.maxWidth >= 700
                        ? 2
                        : 1;
                    final double width =
                        (c.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: <Widget>[
                        for (int i = 0; i < sections.length; i++)
                          SizedBox(
                            width: width,
                            child: BrutalCard(
                              title: sections[i].$1,
                              headerTone: _headerTones[i % _headerTones.length],
                              child: sections[i].$2,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
