import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';

void main() => runApp(const PixelGalleryApp());

/// The palettes the gallery can switch between.
enum GalleryPalette { dusk, daybreak }

/// Gallery app showing every widget in the kit.
class PixelGalleryApp extends StatefulWidget {
  const PixelGalleryApp({super.key});

  @override
  State<PixelGalleryApp> createState() => _PixelGalleryAppState();
}

class _PixelGalleryAppState extends State<PixelGalleryApp> {
  GalleryPalette _palette = GalleryPalette.dusk;
  double _pixelSize = 3;

  PixelThemeData get _theme => switch (_palette) {
    GalleryPalette.dusk => PixelThemeData.dusk(pixelSize: _pixelSize),
    GalleryPalette.daybreak => PixelThemeData.daybreak(pixelSize: _pixelSize),
  };

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = _theme;
    return WidgetsApp(
      title: 'Pixel Kit Gallery',
      color: theme.primary,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PixelPageRoute<T>(settings: settings, builder: builder),
      builder: (BuildContext context, Widget? child) {
        return AnimatedPixelTheme(
          data: theme,
          child: ScrollConfiguration(
            behavior: const PixelScrollBehavior(),
            child: child!,
          ),
        );
      },
      home: GalleryHome(
        palette: _palette,
        onPaletteChanged: (GalleryPalette p) => setState(() => _palette = p),
        pixelSize: _pixelSize,
        onPixelSizeChanged: (double s) => setState(() => _pixelSize = s),
      ),
    );
  }
}

/// The scrolling gallery page.
class GalleryHome extends StatelessWidget {
  const GalleryHome({
    super.key,
    required this.palette,
    required this.onPaletteChanged,
    required this.pixelSize,
    required this.onPixelSizeChanged,
  });

  final GalleryPalette palette;
  final ValueChanged<GalleryPalette> onPaletteChanged;
  final double pixelSize;
  final ValueChanged<double> onPixelSizeChanged;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(theme.px(6)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _Header(
                palette: palette,
                onPaletteChanged: onPaletteChanged,
                pixelSize: pixelSize,
                onPixelSizeChanged: onPixelSizeChanged,
              ),
              SizedBox(height: theme.px(8)),
              Wrap(
                spacing: theme.px(8),
                runSpacing: theme.px(8),
                children: const <Widget>[
                  _Section(title: 'Buttons', child: ButtonsDemo()),
                  _Section(title: 'Text fields', child: TextFieldsDemo()),
                  _Section(title: 'Toggles', child: TogglesDemo()),
                  _Section(title: 'Sliders', child: SlidersDemo()),
                  _Section(title: 'Bars and meters', child: BarsDemo()),
                  _Section(title: 'Tabs', child: TabsDemo()),
                  _Section(title: 'Menus', child: MenusDemo()),
                  _Section(title: 'Dialogs', child: DialogsDemo()),
                  _Section(title: 'Lists', child: ListsDemo()),
                  _Section(title: 'Scrollbar', child: ScrollbarDemo()),
                  _Section(title: 'Icons', child: IconsDemo()),
                  _Section(title: 'Extras', child: ExtrasDemo()),
                ],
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
    required this.palette,
    required this.onPaletteChanged,
    required this.pixelSize,
    required this.onPixelSizeChanged,
  });

  final GalleryPalette palette;
  final ValueChanged<GalleryPalette> onPaletteChanged;
  final double pixelSize;
  final ValueChanged<double> onPixelSizeChanged;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Wrap(
      spacing: theme.px(8),
      runSpacing: theme.px(4),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'PIXEL KIT',
            style: theme.titleStyle.copyWith(fontSize: 32),
          ),
        ),
        PixelSwitch(
          value: palette == GalleryPalette.daybreak,
          label: 'Daybreak palette',
          onChanged: (bool v) => onPaletteChanged(
            v ? GalleryPalette.daybreak : GalleryPalette.dusk,
          ),
        ),
        RadioGroup<double>(
          groupValue: pixelSize,
          onChanged: (double? v) => onPixelSizeChanged(v ?? pixelSize),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Scale', style: theme.labelStyle),
              for (final double s in <double>[2, 3, 4]) ...<Widget>[
                SizedBox(width: theme.px(4)),
                PixelRadio<double>(value: s, label: '${s.toInt()}x'),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return SizedBox(
      width: theme.px(150),
      child: PixelWindow(title: title, child: child),
    );
  }
}

/// Vertical spacing of [n] art pixels.
Widget _gap(BuildContext context, [double n = 4]) => SizedBox(
  height: PixelTheme.of(context).px(n),
  width: PixelTheme.of(context).px(n),
);

class ButtonsDemo extends StatefulWidget {
  const ButtonsDemo({super.key});

  @override
  State<ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<ButtonsDemo> {
  int _presses = 0;

  @override
  Widget build(BuildContext context) {
    void press() => setState(() => _presses++);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: PixelTheme.of(context).px(3),
          runSpacing: PixelTheme.of(context).px(3),
          children: <Widget>[
            PixelButton(onPressed: press, label: 'Start'),
            PixelButton(
              onPressed: press,
              label: 'Mana',
              variant: PixelButtonVariant.secondary,
            ),
            PixelButton(
              onPressed: press,
              label: 'Drop',
              icon: PixelIcons.close,
              variant: PixelButtonVariant.danger,
            ),
            PixelButton(
              onPressed: press,
              label: 'Save',
              icon: PixelIcons.check,
              variant: PixelButtonVariant.neutral,
            ),
            const PixelButton(onPressed: null, label: 'Locked'),
          ],
        ),
        _gap(context),
        Row(
          children: <Widget>[
            PixelIconButton(
              onPressed: press,
              icon: PixelIcons.plus,
              semanticLabel: 'Add',
            ),
            _gap(context, 3),
            PixelIconButton(
              onPressed: press,
              icon: PixelIcons.gear,
              semanticLabel: 'Settings',
              variant: PixelButtonVariant.secondary,
            ),
            _gap(context, 3),
            Text('Pressed $_presses times'),
          ],
        ),
        _gap(context),
        PixelButton(onPressed: press, label: 'Full width', expand: true),
      ],
    );
  }
}

class TextFieldsDemo extends StatelessWidget {
  const TextFieldsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PixelTextField(
          label: 'Hero name',
          hintText: 'Type a name',
          maxLength: 12,
        ),
        _gap(context),
        const PixelTextField(
          label: 'Passcode',
          hintText: '****',
          obscureText: true,
        ),
        _gap(context),
        const PixelTextField(
          label: 'Disabled',
          hintText: 'Read only',
          enabled: false,
        ),
      ],
    );
  }
}

class TogglesDemo extends StatefulWidget {
  const TogglesDemo({super.key});

  @override
  State<TogglesDemo> createState() => _TogglesDemoState();
}

class _TogglesDemoState extends State<TogglesDemo> {
  bool _music = true;
  bool _sfx = false;
  bool _vibes = true;
  String _difficulty = 'Normal';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PixelCheckbox(
          value: _music,
          label: 'Music',
          onChanged: (bool v) => setState(() => _music = v),
        ),
        _gap(context, 3),
        PixelCheckbox(
          value: _sfx,
          label: 'Sound effects',
          onChanged: (bool v) => setState(() => _sfx = v),
        ),
        _gap(context, 3),
        const PixelCheckbox(value: true, label: 'Disabled', onChanged: null),
        _gap(context),
        RadioGroup<String>(
          groupValue: _difficulty,
          onChanged: (String? v) =>
              setState(() => _difficulty = v ?? _difficulty),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final String d in <String>[
                'Easy',
                'Normal',
                'Hard',
              ]) ...<Widget>[
                PixelRadio<String>(value: d, label: d),
                _gap(context, 2),
              ],
              const PixelRadio<String>(
                value: 'Nightmare',
                label: 'Nightmare',
                enabled: false,
              ),
            ],
          ),
        ),
        _gap(context),
        PixelSwitch(
          value: _vibes,
          label: 'Screen shake',
          onChanged: (bool v) => setState(() => _vibes = v),
        ),
        _gap(context, 3),
        const PixelSwitch(value: false, label: 'Disabled', onChanged: null),
      ],
    );
  }
}

class SlidersDemo extends StatefulWidget {
  const SlidersDemo({super.key});

  @override
  State<SlidersDemo> createState() => _SlidersDemoState();
}

class _SlidersDemoState extends State<SlidersDemo> {
  double _volume = 0.6;
  double _speed = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Volume ${(_volume * 100).round()}%'),
        _gap(context, 2),
        PixelSlider(
          value: _volume,
          semanticLabel: 'Volume',
          onChanged: (double v) => setState(() => _volume = v),
        ),
        _gap(context),
        Text('Text speed ${_speed.toInt()}'),
        _gap(context, 2),
        PixelSlider(
          value: _speed,
          min: 1,
          max: 5,
          divisions: 4,
          color: PixelTheme.of(context).secondary,
          semanticLabel: 'Text speed',
          semanticFormatter: (double v) => '${v.toInt()} of 5',
          onChanged: (double v) => setState(() => _speed = v),
        ),
        _gap(context),
        const Text('Disabled'),
        _gap(context, 2),
        const PixelSlider(value: 0.3, onChanged: null),
      ],
    );
  }
}

class BarsDemo extends StatefulWidget {
  const BarsDemo({super.key});

  @override
  State<BarsDemo> createState() => _BarsDemoState();
}

class _BarsDemoState extends State<BarsDemo> {
  double _hp = 80;
  double _hearts = 3.5;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PixelHealthBar(value: _hp, max: 100),
        _gap(context, 3),
        PixelHealthBar(value: 32, max: 50, label: 'MP', color: theme.secondary),
        _gap(context, 3),
        Wrap(
          spacing: theme.px(3),
          runSpacing: theme.px(3),
          children: <Widget>[
            PixelButton(
              label: 'Hit -15',
              variant: PixelButtonVariant.danger,
              onPressed: () => setState(() {
                _hp = (_hp - 15).clamp(0, 100);
                _hearts = (_hearts - 0.5).clamp(0, 5);
              }),
            ),
            PixelButton(
              label: 'Heal',
              icon: PixelIcons.potion,
              onPressed: () => setState(() {
                _hp = 100;
                _hearts = 5;
              }),
            ),
          ],
        ),
        _gap(context),
        PixelHeartMeter(value: _hearts, maxHearts: 5),
        _gap(context),
        const Text('Quest progress'),
        _gap(context, 2),
        const PixelProgressBar(value: 0.45, semanticLabel: 'Quest progress'),
        _gap(context, 3),
        const Text('Loading'),
        _gap(context, 2),
        const PixelProgressBar(value: null, semanticLabel: 'Loading'),
      ],
    );
  }
}

class TabsDemo extends StatefulWidget {
  const TabsDemo({super.key});

  @override
  State<TabsDemo> createState() => _TabsDemoState();
}

class _TabsDemoState extends State<TabsDemo> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return PixelTabs(
      selectedIndex: _index,
      onChanged: (int i) => setState(() => _index = i),
      tabs: const <PixelTab>[
        PixelTab(label: 'Items', icon: PixelIcons.potion),
        PixelTab(label: 'Gear', icon: PixelIcons.sword),
        PixelTab(label: 'Map'),
      ],
      children: const <Widget>[
        Text('3 potions, 1 rusty key and a suspicious mushroom.'),
        Text('Wooden sword, pot lid shield, very fine hat.'),
        Text('You are here. The cave is over there.'),
      ],
    );
  }
}

class MenusDemo extends StatefulWidget {
  const MenusDemo({super.key});

  @override
  State<MenusDemo> createState() => _MenusDemoState();
}

class _MenusDemoState extends State<MenusDemo> {
  String _last = 'nothing yet';

  @override
  Widget build(BuildContext context) {
    PixelMenuItem item(
      String label, {
      PixelIconData? icon,
      String? trailing,
      bool enabled = true,
    }) {
      return PixelMenuItem(
        label: label,
        icon: icon,
        trailing: trailing,
        onSelected: enabled ? () => setState(() => _last = label) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PixelMenu(
          items: <PixelMenuItem>[
            item('Attack', icon: PixelIcons.sword),
            item('Defend', icon: PixelIcons.shield),
            item('Magic', icon: PixelIcons.bolt, trailing: '4 MP'),
            item('Run away', enabled: false),
          ],
        ),
        _gap(context),
        PixelMenuButton(
          label: 'Options',
          items: <PixelMenuItem>[
            item('New game', trailing: 'N'),
            item('Continue', trailing: 'C'),
            item('Settings', icon: PixelIcons.gear),
          ],
        ),
        _gap(context, 3),
        Text('Chose: $_last'),
      ],
    );
  }
}

class DialogsDemo extends StatefulWidget {
  const DialogsDemo({super.key});

  @override
  State<DialogsDemo> createState() => _DialogsDemoState();
}

class _DialogsDemoState extends State<DialogsDemo> {
  int _conversation = 0;
  String _answer = '';

  Future<void> _confirm() async {
    final bool? ok = await showPixelDialog<bool>(
      context: context,
      builder: (BuildContext context) => PixelAlertDialog(
        title: 'Save game?',
        icon: PixelIcons.star,
        content: const Text('Your progress will overwrite slot 1.'),
        actions: <Widget>[
          PixelButton(
            label: 'Cancel',
            variant: PixelButtonVariant.neutral,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PixelButton(
            label: 'Save',
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (mounted) {
      setState(
        () => _answer = ok == null ? 'Dismissed' : (ok ? 'Saved' : 'Cancelled'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PixelDialogBox(
          key: ValueKey<int>(_conversation),
          speaker: 'Old Sage',
          portrait: PixelIcon(
            PixelIcons.person,
            color: theme.secondary,
            scale: 1.5,
          ),
          pages: const <String>[
            'Ah, a traveler! The road ahead is long and full of slimes.',
            'Take this potion. Tap or press Enter to keep reading.',
            'Good luck out there!',
          ],
          onFinished: () => setState(() => _conversation++),
        ),
        _gap(context, 6),
        Row(
          children: <Widget>[
            PixelButton(label: 'Open alert', onPressed: _confirm),
            _gap(context, 3),
            Flexible(child: Text(_answer)),
          ],
        ),
      ],
    );
  }
}

class ListsDemo extends StatefulWidget {
  const ListsDemo({super.key});

  @override
  State<ListsDemo> createState() => _ListsDemoState();
}

class _ListsDemoState extends State<ListsDemo> {
  int _selected = 0;

  static const List<(String, String, PixelIconData)> _items =
      <(String, String, PixelIconData)>[
        ('Potion', 'Restores 20 HP', PixelIcons.potion),
        ('Iron key', 'Opens a small door', PixelIcons.key),
        ('Lucky coin', 'Shiny. Possibly lucky.', PixelIcons.coin),
      ];

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      bevel: PixelBevel.sunken,
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < _items.length; i++) ...<Widget>[
            if (i > 0) const PixelDivider(),
            PixelListTile(
              title: _items[i].$1,
              subtitle: _items[i].$2,
              leading: PixelIcon(_items[i].$3),
              trailing: PixelBadge(label: 'x${i + 1}'),
              selected: i == _selected,
              onTap: () => setState(() => _selected = i),
            ),
          ],
        ],
      ),
    );
  }
}

class ScrollbarDemo extends StatefulWidget {
  const ScrollbarDemo({super.key});

  @override
  State<ScrollbarDemo> createState() => _ScrollbarDemoState();
}

class _ScrollbarDemoState extends State<ScrollbarDemo> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return PixelPanel(
      bevel: PixelBevel.sunken,
      height: theme.px(60),
      padding: EdgeInsets.all(theme.px(1)),
      child: PixelScrollbar(
        controller: _controller,
        child: ListView.builder(
          controller: _controller,
          // The explicit scrollbar above replaces the behavior's default one.
          primary: false,
          itemCount: 30,
          itemBuilder: (BuildContext context, int i) => Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.px(2),
              vertical: theme.px(1),
            ),
            child: Text('Log entry ${i + 1}: a slime appears!'),
          ),
        ),
      ),
    );
  }
}

class IconsDemo extends StatelessWidget {
  const IconsDemo({super.key});

  static final Map<String, PixelIconData> icons = <String, PixelIconData>{
    'heart': PixelIcons.heart,
    'star': PixelIcons.star,
    'coin': PixelIcons.coin,
    'sword': PixelIcons.sword,
    'shield': PixelIcons.shield,
    'potion': PixelIcons.potion,
    'key': PixelIcons.key,
    'lock': PixelIcons.lock,
    'gear': PixelIcons.gear,
    'home': PixelIcons.home,
    'bolt': PixelIcons.bolt,
    'search': PixelIcons.search,
    'person': PixelIcons.person,
    'close': PixelIcons.close,
    'check': PixelIcons.check,
    'plus': PixelIcons.plus,
    'minus': PixelIcons.minus,
    'menu': PixelIcons.menu,
    'left': PixelIcons.arrowLeft,
    'right': PixelIcons.arrowRight,
    'up': PixelIcons.arrowUp,
    'down': PixelIcons.arrowDown,
  };

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final List<Color> colors = <Color>[
      theme.danger,
      theme.warning,
      theme.primary,
      theme.secondary,
      theme.success,
      theme.text,
    ];
    int i = 0;
    return Wrap(
      spacing: theme.px(4),
      runSpacing: theme.px(4),
      children: <Widget>[
        for (final MapEntry<String, PixelIconData> e in icons.entries)
          PixelTooltip(
            message: e.key,
            child: PixelIcon(
              e.value,
              color: colors[i++ % colors.length],
              scale: 1.5,
              semanticLabel: e.key,
            ),
          ),
      ],
    );
  }
}

class ExtrasDemo extends StatelessWidget {
  const ExtrasDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: theme.px(3),
          runSpacing: theme.px(3),
          children: <Widget>[
            const PixelBadge(label: 'NEW'),
            PixelBadge(
              label: 'LV 12',
              color: theme.secondary,
              textColor: theme.onSecondary,
            ),
            PixelBadge(
              label: 'RARE',
              color: theme.warning,
              textColor: theme.outline,
            ),
          ],
        ),
        _gap(context),
        Wrap(
          spacing: theme.px(8),
          runSpacing: theme.px(3),
          children: <Widget>[
            const PixelCounter(
              icon: PixelIcons.coin,
              value: 1250,
              semanticLabel: 'Coins',
            ),
            const PixelCounter(
              icon: PixelIcons.key,
              value: 3,
              digits: 2,
              semanticLabel: 'Keys',
            ),
            PixelCounter(
              icon: PixelIcons.heart,
              value: 2,
              semanticLabel: 'Lives',
              iconColor: theme.danger,
            ),
          ],
        ),
        _gap(context),
        Row(
          children: <Widget>[
            PixelBlink(
              child: Text(
                'PRESS START',
                style: theme.labelStyle.copyWith(color: theme.primary),
              ),
            ),
          ],
        ),
        _gap(context),
        const PixelPanel(child: Text('A raised panel')),
        _gap(context, 3),
        const PixelPanel(
          bevel: PixelBevel.sunken,
          child: Text('A sunken well'),
        ),
        _gap(context, 3),
        const PixelDivider(),
        _gap(context, 3),
        const Text('All glyphs: ABC abc 0123 !?#&*(){}[] ♥ ★ ▶'),
      ],
    );
  }
}
