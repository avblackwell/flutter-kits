import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

import 'sections/controls_section.dart';
import 'sections/inputs_section.dart';
import 'sections/navigation_section.dart';
import 'sections/reading_section.dart';

class GalleryHome extends StatelessWidget {
  const GalleryHome({
    super.key,
    required this.night,
    required this.onToggleNight,
  });

  final bool night;
  final VoidCallback onToggleNight;

  @override
  Widget build(BuildContext context) {
    return EinkPage(
      masthead: EinkMasthead(
        title: 'The E-ink Kit',
        subtitle: 'High contrast · no animation · serif type · hairline rules',
        actions: <Widget>[
          EinkIconButton(
            glyph: night ? EinkGlyphs.sun : EinkGlyphs.moon,
            semanticLabel: night
                ? 'Switch to day palette'
                : 'Switch to night palette',
            onPressed: onToggleNight,
          ),
        ],
      ),
      body: const EinkTabs(
        expand: true,
        tabs: <String>['Controls', 'Inputs', 'Navigation', 'Reading'],
        children: <Widget>[
          _Scroller(child: ControlsSection()),
          _Scroller(child: InputsSection()),
          _Scroller(child: NavigationSection()),
          ReadingSection(),
        ],
      ),
    );
  }
}

/// A scrolling column with the kit scrollbar and a comfortable measure.
class _Scroller extends StatefulWidget {
  const _Scroller({required this.child});

  final Widget child;

  @override
  State<_Scroller> createState() => _ScrollerState();
}

class _ScrollerState extends State<_Scroller> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EinkScrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(24, 16, 32, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A labelled demo block used by every section.
class Demo extends StatelessWidget {
  const Demo({super.key, required this.title, required this.child, this.note});

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = EinkTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          EinkSectionHeader(title),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                note!,
                style: theme.typography.caption.copyWith(
                  color: theme.faintInk,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
