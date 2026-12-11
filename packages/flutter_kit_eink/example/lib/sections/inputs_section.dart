import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

import '../gallery.dart';

class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  final TextEditingController _email = TextEditingController();
  String? _emailError;
  String? _font = 'serif';
  String? _spacing;
  final Set<String> _genres = <String>{'Essays'};
  final List<String> _tags = <String>['To read', 'Library', 'Annotated'];

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _validate(String v) {
    setState(
      () => _emailError = v.isEmpty || v.contains('@')
          ? null
          : 'An address needs an @ sign.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Demo(
          title: 'Text fields',
          note: 'Errors are marked with a glyph and italic type, never by colour alone.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const EinkTextField(
                label: 'Title',
                hint: 'Untitled notebook',
                helper: 'Shown on the cover.',
              ),
              const SizedBox(height: 20),
              EinkTextField(
                label: 'Email',
                hint: 'reader@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                errorText: _emailError,
                onChanged: _validate,
              ),
              const SizedBox(height: 20),
              const EinkTextField(label: 'Passphrase', obscureText: true),
              const SizedBox(height: 20),
              const EinkTextField(
                label: 'Note',
                hint: 'Write in the margin…',
                maxLines: 4,
                minLines: 3,
              ),
              const SizedBox(height: 20),
              const EinkTextField(
                label: 'Disabled',
                hint: 'Read only',
                enabled: false,
              ),
            ],
          ),
        ),
        Demo(
          title: 'Select',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EinkSelect<String>(
                label: 'Typeface',
                value: _font,
                options: const <EinkSelectOption<String>>[
                  EinkSelectOption(value: 'serif', label: 'Serif'),
                  EinkSelectOption(value: 'slab', label: 'Slab serif'),
                  EinkSelectOption(value: 'sans', label: 'Sans serif'),
                  EinkSelectOption(value: 'mono', label: 'Monospace'),
                ],
                onChanged: (v) => setState(() => _font = v),
              ),
              const SizedBox(height: 20),
              EinkSelect<String>(
                label: 'Line spacing',
                value: _spacing,
                options: const <EinkSelectOption<String>>[
                  EinkSelectOption(value: 'tight', label: 'Tight'),
                  EinkSelectOption(value: 'normal', label: 'Normal'),
                  EinkSelectOption(value: 'loose', label: 'Loose'),
                ],
                onChanged: (v) => setState(() => _spacing = v),
              ),
            ],
          ),
        ),
        Demo(
          title: 'Chips and badges',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final g in <String>[
                    'Fiction',
                    'Essays',
                    'Poetry',
                    'History',
                  ])
                    EinkChip(
                      label: g,
                      selected: _genres.contains(g),
                      onSelected: (on) => setState(
                        () => on ? _genres.add(g) : _genres.remove(g),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final t in _tags)
                    EinkChip(
                      label: t,
                      onDeleted: () => setState(() => _tags.remove(t)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: <Widget>[
                  Text('Highlights '),
                  EinkBadge('12', semanticLabel: '12 highlights'),
                  SizedBox(width: 16),
                  Text('Status '),
                  EinkBadge('New'),
                ],
              ),
            ],
          ),
        ),
        const Demo(
          title: 'Notices',
          note: 'Tones differ by rule weight and inversion, so they survive a monochrome panel.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EinkNotice(
                title: 'Synced.',
                message: 'Your place in three books was saved.',
              ),
              SizedBox(height: 12),
              EinkNotice(
                title: 'Low battery.',
                message: 'Twelve percent left; wireless will turn off at five.',
                tone: EinkNoticeTone.warning,
              ),
              SizedBox(height: 12),
              EinkNotice(
                title: 'Could not open.',
                message: 'The file appears to be damaged.',
                tone: EinkNoticeTone.error,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
