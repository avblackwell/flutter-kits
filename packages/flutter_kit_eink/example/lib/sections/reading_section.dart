import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

/// A small e-reader: pages turn whole, with no slide.
class ReadingSection extends StatelessWidget {
  const ReadingSection({super.key});

  static const List<String> _pages = <String>[
    'Morning came slowly to the mill road. Mist sat in the ditches and the hedges dripped, and the only sound '
        'was the wheel turning somewhere below the bridge. Ada walked with her satchel held against her side, '
        'counting the milestones the way her father had taught her, one for every thought she meant to finish.',
    'The bookkeeper kept his lamp low. Columns of figures ran down the ledger like rain on a window, and he '
        'followed each with the blunt end of his pencil, murmuring the sums. When a number would not balance he '
        'did not frown; he simply turned back a page and began again, patient as the river.',
    'She wrote the letter three times and sent none of them. The first was too long, the second too short, and '
        'the third said exactly what she meant, which was the worst of all. She folded it into the back of a '
        'book and forgot it there until the thaw.',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = EinkTheme.of(context);
    return EinkPager(
      pageCount: _pages.length,
      itemBuilder: (context, i) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Chapter ${['I', 'II', 'III'][i]}',
                  textAlign: TextAlign.center,
                  style: theme.typography.caption.copyWith(
                    letterSpacing: 3,
                    color: theme.faintInk,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  <String>[
                    'The Mill Road',
                    'Ledger and Lamp',
                    'A Letter Unsent',
                  ][i],
                  textAlign: TextAlign.center,
                  style: theme.typography.display.copyWith(color: theme.ink),
                ),
                const SizedBox(height: 16),
                const EinkDivider(doubled: true, indent: 120),
                const SizedBox(height: 24),
                EinkDropCapParagraph(_pages[i]),
                const SizedBox(height: 24),
                const EinkPanel(
                  title: 'Margin note',
                  child: Text(
                    'Panels are hairline boxes; raise one with a hard offset shadow for cards.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
