part of 'journey_screen.dart';

const _detailOptions = {
  DetailField.pocket: ['flap', 'patch', 'hidden'],
  DetailField.sleeve: ['short', 'elbow', 'full'],
  DetailField.collar: ['classic', 'wide', 'open'],
  DetailField.buttons: ['matching', 'gold', 'contrast', 'hidden'],
  DetailField.length: ['short', 'standard', 'long'],
  DetailField.backside: ['plain', 'pleated', 'vented'],
};
const _colors = [
  'olive',
  'sand',
  'rose',
  'midnight',
  'ivory',
  'sage',
  'terra',
  'black',
];

class _Editor extends StatefulWidget {
  const _Editor({required this.request, required this.switchTool, this.option});
  final DesignRequestFeatureRequest request;
  final String? option;
  final ValueChanged<Tool> switchTool;
  @override
  State<_Editor> createState() => _Editing();
}

class _Editing extends State<_Editor> with _Atelier<_Editor> {
  DesignRequestDraft get d => widget.request.draft;
  late final paths = [widget.option ?? widget.request.feature.name];
  String get view => paths.last;
  late String notes = d.notes ?? '';
  late String initials = d.initials.chosen?.text ?? 'MH';
  late String amount = d.budget.chosen?.egp.toStringAsFixed(0) ?? '';
  late final values = {...d.measurementProgress.values};
  late int colorIndex = _tones
      .indexOf(tone(d.color.chosen)?.toARGB32() ?? _tones.first)
      .clamp(0, _tones.length - 1);
  late FabricFeel feel = d.fabricFeel.chosen ?? FabricFeel.breathable;

  ExtraField extra = ExtraField.logo;
  void change(VoidCallback fn) => setState(fn);
  void push(String id) => change(() => paths.add(id));
  void done(DesignFeatureOutcome result) {
    if (ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, result);
    }
  }

  @override
  void back() {
    if (paths.length == 1) {
      Navigator.pop(context);
    } else {
      change(paths.removeLast);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: paths.length == 1,
    onPopInvokedWithResult: (ok, _) {
      if (!ok) back();
    },
    child: body(),
  );
  Widget body() {
    final detail = DetailField.values.where((f) => f.name == view).firstOrNull;
    if (detail != null) {
      void select(String? id) => done(
        DetailFeatureResult(
          field: detail,
          selection: id == null
              ? const DelegatedToDesigner()
              : Selected(LocalOptionKey(id)),
        ),
      );
      if (detail == DetailField.pocket) {
        return frame(
          view,
          [
            pos(24, 220, 345, 212, photo('pockets_flap')),
            for (final (j, id) in _detailOptions[detail]!.indexed)
              pos(
                24,
                450 + 73.0 * j,
                345,
                60,
                touch(
                  id,
                  () => select(id),
                  Row(
                    children: [
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 84,
                        height: 50,
                        child: photo('pockets_$id', radius: 10),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: label(t(id), 15),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: ink),
                    ],
                  ),
                  fill: card,
                ),
              ),
            soft('decide', t('decide'), () => select(null), 751),
          ],
          title: t('pocketsTitle'),
          hint: t('option'),
          progress: 4,
          trailing: editorHeader,
        );
      }
      return options(
        view,
        garmentAsset,
        [for (final id in _detailOptions[detail]!) (id, () => select(id))],
        delegate: _detailOptions[detail]!.length < 4
            ? () => select(null)
            : null,
      );
    }
    switch (view) {
      case 'color':
      case 'fabric':
      case 'details':
      case 'extras':
        return tools();
      case 'more':
        return frame(
          view,
          [
            pos(24, 219, 345, 224, photo('inspiration_palette')),
            for (int j = 6; j < 8; j++)
              pos(
                24,
                474 + 74.0 * (j - 6),
                345,
                58,
                touch(
                  _colors[j],
                  () => change(() => colorIndex = j),
                  Row(
                    children: [
                      const SizedBox(width: 15),
                      CircleAvatar(backgroundColor: Color(_tones[j])),
                      const SizedBox(width: 15),
                      label(t(_colors[j])),
                    ],
                  ),
                  fill: j == colorIndex ? sage : card,
                ),
              ),
            soft(
              'decide',
              t('decide'),
              () => done(const ColorFeatureResult(DelegatedToDesigner())),
            ),
          ],
          title: t('more'),
          hint: t('option'),
          progress: 4,
          trailing: editorHeader,
          next: () => done(
            ColorFeatureResult(
              Selected<DesignColor>(
                colorIndex < 6
                    ? NamedDesignColor(PaletteColor.values[colorIndex])
                    : CustomDesignColor(_tones[colorIndex]),
              ),
            ),
          ),
        );
      case 'material':
        return options('fabric', 'inspiration_palette', [
          for (final m in SpecificMaterial.values)
            (
              m.name,
              () => done(
                FabricFeatureResult(
                  feel: const Unselected(),
                  material: Selected(m),
                ),
              ),
            ),
        ]);
      case 'initials':
      case 'logo':
        return page(
          view,
          [
            if (view == 'logo') ...[
              hero('inspiration_piece_sketch'),
              const Center(child: NasijHeaderLogo()),
            ] else
              TextFormField(
                initialValue: initials,
                maxLength: 12,
                onChanged: (s) => change(() => initials = s),
                decoration: InputDecoration(labelText: t('initials')),
              ),
            link(
              'decide',
              () => done(
                ExtraFeatureResult(
                  field: extra,
                  selection: const DelegatedToDesigner(),
                ),
              ),
            ),
          ],
          level: 3,
          next: view == 'initials' && initials.trim().isEmpty
              ? null
              : () => push('place'),
        );
      case 'place':
        return options('place', 'garments_${d.garment.chosen!.name}', [
          for (final place in ['left', 'right', 'upper', 'hem'])
            (
              place,
              () => done(
                ExtraFeatureResult(
                  field: extra,
                  selection: Selected(
                    ExtraSpecification(
                      option: LocalOptionKey(extra.name),
                      text: extra == ExtraField.initials
                          ? initials.trim()
                          : null,
                      localAttachmentUri: extra == ExtraField.logo
                          ? 'assets/logos/nasig_logo_transparent.png'
                          : null,
                      placement: LocalOptionKey(place),
                    ),
                  ),
                ),
              ),
            ),
        ]);
      case 'deadline':
        return options('deadlineTitle', 'brief_calendar', [
          (
            'flexible',
            () => done(
              const DeadlineFeatureResult(
                preference: Selected(DeadlinePreference.flexible),
              ),
            ),
          ),
          for (final n in [7, 30])
            (
              n == 7 ? 'week' : 'month',
              () => date(
                DateUtils.dateOnly(DateTime.now()).add(Duration(days: n)),
              ),
            ),
          ('date', pickDate),
        ], hint: 'chooseHelp');
      case 'budget':
        return options('budget', 'brief_budget', [
          ('amount', () => push('amount')),
          ('quotes', () => done(const BudgetFeatureResult(Deferred()))),
        ], hint: 'cost');
      case 'amount':
        final number = int.tryParse(amount);
        return page(
          view,
          [
            hero('brief_budget', h: 130),
            TextFormField(
              initialValue: amount,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: t('amount'),
                suffixText: 'EGP',
              ),
              onChanged: (s) => change(() => amount = s),
            ),
          ],
          level: 5,
          hint: 'cost',
          next:
              number == null ||
                  number <= 0 ||
                  !RegExp(r'^[0-9]+$').hasMatch(amount)
              ? null
              : () => done(
                  BudgetFeatureResult(Selected(BudgetAmount(number * 100))),
                ),
        );
      case 'notes':
        return options('notes', 'inspiration_idea_sketch', [
          for (final id in ['light', 'layers'])
            (id, () => done(NotesFeatureResult(t(id)))),
          ('write', () => push('customNote')),
          ('none', () => done(const NotesFeatureResult(null))),
        ], hint: 'chooseHelp');
      case 'customNote':
        return page(
          'notes',
          [
            TextFormField(
              initialValue: notes,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: t('notes'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (s) => notes = s,
            ),
            for (final id in ['light', 'layers', 'none'])
              tile(
                id,
                () => done(NotesFeatureResult(id == 'none' ? null : t(id))),
              ),
          ],
          level: 5,
          next: () => done(
            NotesFeatureResult(notes.trim().isEmpty ? null : notes.trim()),
          ),
        );
      default:
        return measurements();
    }
  }

  void date(DateTime value) => done(
    DeadlineFeatureResult(
      preference: const Selected(DeadlinePreference.specificDate),
      date: value,
    ),
  );
  Future<void> pickDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final chosen = await showDatePicker(
      context: context,
      firstDate: now,
      initialDate: d.deadlineDate?.isAfter(now) == true ? d.deadlineDate : now,
      lastDate: DateTime(now.year + 4),
    );
    if (mounted && chosen != null) date(chosen);
  }
}
