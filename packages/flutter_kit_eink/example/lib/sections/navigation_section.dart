import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

import '../gallery.dart';

class NavigationSection extends StatefulWidget {
  const NavigationSection({super.key});

  @override
  State<NavigationSection> createState() => _NavigationSectionState();
}

class _NavigationSectionState extends State<NavigationSection> {
  String _lastAction = 'Nothing chosen yet';
  bool _showFolio = true;
  int _selectedChapter = 1;
  int _tab = 0;
  final ScrollController _listScroll = ScrollController();

  static const List<(String, String)> _chapters = <(String, String)>[
    ('I. The Mill Road', 'An arrival in autumn'),
    ('II. Ledger and Lamp', 'The bookkeeper’s night'),
    ('III. A Letter Unsent', 'Rain on the slate roof'),
    ('IV. The Long Field', 'Harvest, and an argument'),
    ('V. Ferry at Dusk', 'Crossing the grey water'),
    ('VI. Winter Index', 'Cataloguing what remains'),
    ('VII. The Thaw', 'A door opened again'),
    ('VIII. Afterword', 'Notes on the text'),
  ];

  @override
  void dispose() {
    _listScroll.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final bool ok = await showEinkConfirm(
      context: context,
      title: 'Remove from device?',
      message: 'The book stays in your library and can be downloaded again.',
      confirmLabel: 'Remove',
    );
    if (mounted) {
      setState(() => _lastAction = ok ? 'Removed' : 'Kept');
    }
  }

  Future<void> _about() {
    return showEinkDialog<void>(
      context: context,
      builder: (context) => EinkDialog(
        title: 'About this edition',
        content: const Text(
          'Set in a serif face on warm paper. Rules are hairlines; '
          'emphasis comes from weight and inversion rather than colour.',
        ),
        actions: <Widget>[
          EinkButton.filled(
            label: 'Close',
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Demo(
          title: 'Tab bar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EinkTabBar(
                tabs: const <String>[
                  'Library',
                  'Collections',
                  'Notes',
                  'Store',
                ],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Showing tab ${_tab + 1}.'),
              ),
            ],
          ),
        ),
        Demo(
          title: 'Menus',
          note: 'Opens instantly. Up and Down move, Escape closes.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              EinkMenuAnchor(
                menuChildren: <Widget>[
                  EinkMenuItem(
                    label: 'Go to page…',
                    shortcutText: 'Ctrl+G',
                    onPressed: () => setState(() => _lastAction = 'Go to page'),
                  ),
                  EinkMenuItem(
                    label: 'Search in book',
                    glyph: EinkGlyphs.search,
                    shortcutText: 'Ctrl+F',
                    onPressed: () => setState(() => _lastAction = 'Search'),
                  ),
                  EinkMenuItem(
                    label: 'Add bookmark',
                    glyph: EinkGlyphs.bookmark,
                    onPressed: () => setState(() => _lastAction = 'Bookmarked'),
                  ),
                  const EinkMenuDivider(),
                  EinkMenuItem(
                    label: 'Show page numbers',
                    checked: _showFolio,
                    onPressed: () => setState(() => _showFolio = !_showFolio),
                  ),
                  const EinkMenuItem(
                    label: 'Export notes (unavailable)',
                    onPressed: null,
                  ),
                ],
                builder: (context, controller) => EinkButton(
                  label: 'Book menu',
                  trailing: EinkGlyphs.chevronDown,
                  onPressed: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                ),
              ),
              EinkMenuAnchor(
                minWidth: 160,
                menuChildren: <Widget>[
                  EinkMenuItem(
                    label: 'Share',
                    onPressed: () => setState(() => _lastAction = 'Share'),
                  ),
                  EinkMenuItem(
                    label: 'Rename',
                    onPressed: () => setState(() => _lastAction = 'Rename'),
                  ),
                ],
                builder: (context, controller) => EinkIconButton(
                  glyph: EinkGlyphs.more,
                  semanticLabel: 'More actions',
                  outlined: true,
                  onPressed: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                ),
              ),
              Text('Last: $_lastAction'),
            ],
          ),
        ),
        Demo(
          title: 'Dialogs',
          note: 'No transition. The page behind fades like paper under tracing paper.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              EinkButton(label: 'Confirm dialog', onPressed: _confirm),
              EinkButton(label: 'Information dialog', onPressed: _about),
            ],
          ),
        ),
        Demo(
          title: 'List items and scrollbar',
          note: 'The scrollbar is always visible and never fades.',
          child: Container(
            height: 300,
            decoration: BoxDecoration(
              border: Border.all(color: EinkTheme.of(context).ink),
            ),
            child: EinkScrollbar(
              controller: _listScroll,
              child: ListView.builder(
                controller: _listScroll,
                itemCount: _chapters.length,
                itemBuilder: (context, i) => EinkListTile(
                  leading: const EinkGlyph(EinkGlyphs.book),
                  title: _chapters[i].$1,
                  subtitle: _chapters[i].$2,
                  selected: i == _selectedChapter,
                  trailing: Text('${i * 24 + 1}'),
                  onTap: () => setState(() => _selectedChapter = i),
                ),
              ),
            ),
          ),
        ),
        Demo(
          title: 'Glyphs',
          note: 'Drawn in code; original shapes.',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              for (final g in EinkGlyphs.values) EinkGlyph(g, size: 24),
            ],
          ),
        ),
      ],
    );
  }
}
