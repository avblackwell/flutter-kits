import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';

enum _Plan { free, pro, team }

/// A single scrolling page with a section for every widget in the kit.
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.chalkboard,
    required this.onChalkboardChanged,
    required this.roughness,
    required this.onRoughnessChanged,
  });

  final bool chalkboard;
  final ValueChanged<bool> onChalkboardChanged;
  final double roughness;
  final ValueChanged<double> onRoughnessChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scroll = ScrollController();
  final ScrollController _listScroll = ScrollController();

  bool _agree = true;
  bool? _partial;
  bool _notify = true;
  bool _wifi = false;
  _Plan _plan = _Plan.pro;
  double _volume = 0.4;
  double _rating = 3;
  double _progress = 0.35;
  int _selectedRow = 1;
  String? _fruit = 'Pear';
  final Set<String> _tags = <String>{'Wireframe'};
  final List<String> _removable = <String>['draft', 'v2', 'todo'];
  String _lastAction = 'Nothing yet';
  String? _emailError;

  @override
  void dispose() {
    _scroll.dispose();
    _listScroll.dispose();
    super.dispose();
  }

  Future<void> _openDialog() async {
    final bool? result = await showSketchDialog<bool>(
      context: context,
      builder: (BuildContext context) => SketchDialog(
        icon: const SketchIcon(SketchIcons.warning),
        title: 'Erase the whiteboard?',
        content: const Text(
          'Everything drawn on this board will be rubbed out. '
          'You can always sketch it again.',
        ),
        actions: SketchDialogActions.confirm(
          context,
          confirmLabel: 'Erase',
          destructive: true,
        ),
      ),
    );
    setState(() => _lastAction = 'Dialog returned $result');
  }

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return ColoredBox(
      color: theme.paperColor,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            SketchToolbar(
              leading: const SketchIcon(SketchIcons.pencil, size: 26),
              title: const Text('Sketch Kit'),
              actions: <Widget>[
                SketchSwitch(
                  value: widget.chalkboard,
                  onChanged: widget.onChalkboardChanged,
                  label: const Text('Chalkboard'),
                ),
              ],
            ),
            Expanded(
              child: SketchScrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 48),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _sections(theme),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(SketchThemeData theme) {
    return <Widget>[
      _Section(
        title: 'Wobble',
        child: Row(
          children: <Widget>[
            const Text('Roughness'),
            const SizedBox(width: 16),
            Expanded(
              child: SketchSlider(
                value: widget.roughness,
                max: 3,
                onChanged: widget.onRoughnessChanged,
                semanticFormatterCallback: (double v) => v.toStringAsFixed(1),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(widget.roughness.toStringAsFixed(1)),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Buttons',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SketchButton(
                  onPressed: () => setState(() => _lastAction = 'Primary'),
                  child: const Text('Primary'),
                ),
                SketchButton(
                  variant: SketchButtonVariant.outlined,
                  icon: const SketchIcon(SketchIcons.plus),
                  onPressed: () => setState(() => _lastAction = 'Outlined'),
                  child: const Text('Add item'),
                ),
                SketchButton(
                  variant: SketchButtonVariant.text,
                  onPressed: () => setState(() => _lastAction = 'Text'),
                  child: const Text('Text button'),
                ),
                SketchButton(
                  variant: SketchButtonVariant.danger,
                  icon: const SketchIcon(SketchIcons.trash),
                  onPressed: () => setState(() => _lastAction = 'Danger'),
                  child: const Text('Delete'),
                ),
                const SketchButton(onPressed: null, child: Text('Disabled')),
                SketchTooltip(
                  message: 'Search the sketchbook',
                  child: SketchIconButton(
                    tooltip: 'Search',
                    icon: const SketchIcon(SketchIcons.search),
                    onPressed: () => setState(() => _lastAction = 'Search'),
                  ),
                ),
                SketchIconButton(
                  tooltip: 'Favourite',
                  icon: const SketchIcon(SketchIcons.heart),
                  onPressed: () => setState(() => _lastAction = 'Favourite'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Last action: $_lastAction', style: theme.captionStyle),
          ],
        ),
      ),
      _Section(
        title: 'Text fields',
        child: Wrap(
          spacing: 24,
          runSpacing: 20,
          children: <Widget>[
            const SizedBox(
              width: 280,
              child: SketchTextField(
                label: 'Name',
                hintText: 'Ada Lovelace',
                prefix: SketchIcon(SketchIcons.user),
                helperText: 'As it should appear on the card',
              ),
            ),
            SizedBox(
              width: 280,
              child: SketchTextField(
                label: 'Email',
                hintText: 'you@example.com',
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                onChanged: (String v) => setState(
                  () => _emailError = v.isEmpty || v.contains('@')
                      ? null
                      : 'That needs an @',
                ),
              ),
            ),
            const SizedBox(
              width: 280,
              child: SketchTextField(
                label: 'Password',
                obscureText: true,
                shape: SketchShape.underline,
                hintText: 'Underline style',
              ),
            ),
            const SizedBox(
              width: 280,
              child: SketchTextField(
                label: 'Disabled',
                hintText: 'Can’t touch this',
                enabled: false,
              ),
            ),
            const SizedBox(
              width: 584,
              child: SketchTextField(
                label: 'Notes',
                hintText: 'Multi-line…',
                maxLines: 4,
                minLines: 3,
              ),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Checkboxes, radios and switches',
        child: Wrap(
          spacing: 48,
          runSpacing: 16,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SketchCheckbox(
                  value: _agree,
                  onChanged: (bool? v) => setState(() => _agree = v!),
                  label: const Text('I agree'),
                ),
                SketchCheckbox(
                  value: _partial,
                  tristate: true,
                  onChanged: (bool? v) => setState(() => _partial = v),
                  label: const Text('Tristate'),
                ),
                const SketchCheckbox(
                  value: true,
                  onChanged: null,
                  label: Text('Disabled'),
                ),
              ],
            ),
            RadioGroup<_Plan>(
              groupValue: _plan,
              onChanged: (_Plan? v) => setState(() => _plan = v!),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SketchRadio<_Plan>(value: _Plan.free, label: Text('Free')),
                  SketchRadio<_Plan>(value: _Plan.pro, label: Text('Pro')),
                  SketchRadio<_Plan>(
                    value: _Plan.team,
                    label: Text('Team (disabled)'),
                    enabled: false,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SketchSwitch(
                  value: _notify,
                  onChanged: (bool v) => setState(() => _notify = v),
                  label: const Text('Notifications'),
                ),
                SketchSwitch(
                  value: _wifi,
                  onChanged: (bool v) => setState(() => _wifi = v),
                  label: const Text('Wi-Fi'),
                ),
                const SketchSwitch(
                  value: true,
                  onChanged: null,
                  label: Text('Disabled'),
                ),
              ],
            ),
          ],
        ),
      ),
      _Section(
        title: 'Sliders and progress',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Volume ${(_volume * 100).round()}%'),
            SketchSlider(
              value: _volume,
              onChanged: (double v) => setState(() => _volume = v),
            ),
            Text('Rating ${_rating.round()} / 5 (with divisions)'),
            SketchSlider(
              value: _rating,
              min: 1,
              max: 5,
              divisions: 4,
              onChanged: (double v) => setState(() => _rating = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: SketchProgressBar(
                    value: _progress,
                    semanticLabel: 'Upload',
                  ),
                ),
                const SizedBox(width: 12),
                SketchButton(
                  variant: SketchButtonVariant.outlined,
                  onPressed: () => setState(
                    () => _progress = _progress >= 1
                        ? 0
                        : (_progress + 0.15).clamp(0, 1),
                  ),
                  child: const Text('Step'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Row(
              children: <Widget>[
                Expanded(child: SketchProgressBar(semanticLabel: 'Loading')),
                SizedBox(width: 24),
                SketchSpinner(semanticLabel: 'Loading'),
              ],
            ),
          ],
        ),
      ),
      const _Section(
        title: 'Tabs',
        child: SketchTabs(
          tabs: <Widget>[Text('Sketch'), Text('Wireframe'), Text('Ship')],
          children: <Widget>[
            Text('Rough ideas first. Pencil is cheap and erasers exist.'),
            SketchImagePlaceholder(height: 100, label: 'hero image'),
            Row(
              children: <Widget>[
                SketchIcon(SketchIcons.star),
                SizedBox(width: 8),
                Expanded(child: Text('When it feels right, ship it.')),
              ],
            ),
          ],
        ),
      ),
      _Section(
        title: 'Menus and dropdowns',
        child: Wrap(
          spacing: 24,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SketchMenuAnchor(
              items: <SketchMenuItem?>[
                SketchMenuItem(
                  label: 'Rename',
                  icon: SketchIcons.pencil,
                  onSelected: () => setState(() => _lastAction = 'Rename'),
                ),
                SketchMenuItem(
                  label: 'Duplicate',
                  icon: SketchIcons.plus,
                  onSelected: () => setState(() => _lastAction = 'Duplicate'),
                ),
                const SketchMenuItem(label: 'Share (soon)', onSelected: null),
                null,
                SketchMenuItem(
                  label: 'Delete',
                  icon: SketchIcons.trash,
                  destructive: true,
                  onSelected: () => setState(() => _lastAction = 'Delete'),
                ),
              ],
              builder: (BuildContext context, MenuController controller) =>
                  SketchButton(
                    variant: SketchButtonVariant.outlined,
                    icon: const SketchIcon(SketchIcons.menu),
                    onPressed: () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
                    child: const Text('Actions'),
                  ),
            ),
            SketchDropdown<String>(
              value: _fruit,
              semanticLabel: 'Fruit',
              options: const <String>['Apple', 'Pear', 'Plum', 'Quince'],
              labelOf: (String s) => s,
              onChanged: (String v) => setState(() => _fruit = v),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Dialogs and windows',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SketchButton(
              onPressed: _openDialog,
              child: const Text('Open dialog'),
            ),
            const SizedBox(height: 20),
            SketchWindow(
              title: 'untitled-sketch.txt',
              onClose: () => setState(() => _lastAction = 'Window close'),
              child: const Text(
                'Windows are framed panels with a hatched title strip. '
                'Use them for palettes, inspectors and mock desktop apps.',
              ),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Lists and scrollbars',
        child: SizedBox(
          height: 240,
          child: SketchBox(
            padding: const EdgeInsets.all(4),
            seed: 9,
            child: SketchScrollbar(
              controller: _listScroll,
              child: ListView.builder(
                controller: _listScroll,
                itemCount: 20,
                itemBuilder: (BuildContext context, int i) => SketchListTile(
                  leading: SketchAvatar(
                    initials: String.fromCharCode(65 + i),
                    size: 36,
                  ),
                  title: Text('Sketch #${i + 1}'),
                  subtitle: Text('Edited ${i + 1} days ago'),
                  trailing: const SketchIcon(SketchIcons.chevronRight),
                  selected: i == _selectedRow,
                  onTap: () => setState(() => _selectedRow = i),
                ),
              ),
            ),
          ),
        ),
      ),
      _Section(
        title: 'Chips, badges and avatars',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (final String tag in <String>['Wireframe', 'Mockup', 'Final'])
              SketchChip(
                label: tag,
                selected: _tags.contains(tag),
                onSelected: (bool on) =>
                    setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
              ),
            for (final String tag in _removable)
              SketchChip(
                label: tag,
                onDeleted: () => setState(() => _removable.remove(tag)),
              ),
            const SizedBox(width: 12),
            const SketchBadge(
              label: '3',
              child: SketchIcon(SketchIcons.home, size: 30),
            ),
            const SizedBox(width: 12),
            const SketchAvatar(semanticLabel: 'Anonymous user'),
            const SketchAvatar(initials: 'AL', semanticLabel: 'Ada Lovelace'),
          ],
        ),
      ),
      _Section(
        title: 'Icons',
        child: Wrap(
          spacing: 18,
          runSpacing: 18,
          children: <Widget>[
            for (final SketchIcons icon in SketchIcons.values)
              SketchTooltip(
                message: icon.name,
                child: SketchIcon(icon, size: 28, semanticLabel: icon.name),
              ),
          ],
        ),
      ),
      _Section(
        title: 'Cards and annotations',
        child: Wrap(
          spacing: 32,
          runSpacing: 24,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 260,
              child: SketchCard(
                onTap: () => setState(() => _lastAction = 'Card tapped'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SketchImagePlaceholder(height: 90),
                    const SizedBox(height: 10),
                    Text(
                      'Tappable card',
                      style: theme.headingStyle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text('With a hatched shadow.', style: theme.captionStyle),
                  ],
                ),
              ),
            ),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SketchStickyNote(
                  child: Text('Remember: make the logo bigger!'),
                ),
                SketchArrow(direction: AxisDirection.right),
              ],
            ),
            const Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text('Some text with a '),
                SketchHighlight('highlighted phrase'),
                Text(' in it.'),
              ],
            ),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: <Widget>[
                for (final SketchFill fill in SketchFill.values)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SketchBox(
                        width: 110,
                        height: 70,
                        fill: fill,
                        fillColor: theme.accentColor.withValues(alpha: 0.6),
                        seed: fill.index,
                      ),
                      const SizedBox(height: 4),
                      Text(fill.name, style: theme.captionStyle),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: theme.headingStyle),
          ),
          const SketchDivider(thickness: 14),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
