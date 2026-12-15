part of 'journey_screen.dart';

extension _Brief on _Journey {
  List<DesignChoice<LocalOptionKey>> get details => [
    d.pocket,
    d.sleeve,
    d.collar,
    d.buttons,
    d.length,
    d.backside,
  ];
  List<DesignChoice<ExtraSpecification>> get extras => [
    d.logo,
    d.initials,
    d.embroidery,
    d.print,
  ];
  String get sizeText => switch (d.measurementMethod.chosen) {
    MeasurementMethod.globalSize => d.globalSize.chosen!.name.toUpperCase(),
    MeasurementMethod.savedProfile => t('savedSize'),
    MeasurementMethod.guided =>
      d.measurementProgress.values.entries
          .map((e) => '${t(e.key.name)} ${e.value.value} cm')
          .join(' · '),
    null => t('later'),
  };
  String summary(Tool tool) => switch (tool) {
    Tool.color =>
      d.color.chosen == null
          ? (d.color is DelegatedToDesigner ? t('decide') : '')
          : t(_colors[_tones.indexOf(tone(d.color.chosen)!.toARGB32())]),
    Tool.fabric => t(
      d.specificMaterial.chosen?.name ??
          d.fabricFeel.chosen?.name ??
          (d.fabricFeel is DelegatedToDesigner ? 'decide' : ''),
    ),
    Tool.details => [
      for (final v in details)
        if (v.chosen != null) t(v.chosen!.value),
    ].join(' · '),
    Tool.extras => [
      for (final e in extras)
        if (e.chosen case final spec?)
          '${spec.text ?? t(spec.option!.value)} · ${t(spec.placement!.value)}',
    ].join(', '),
    Tool.deadline =>
      d.deadlineDate == null
          ? t('flexible')
          : MaterialLocalizations.of(context).formatMediumDate(d.deadlineDate!),
    Tool.budget =>
      d.budget.chosen == null
          ? t('quotes')
          : '${d.budget.chosen!.egp.toStringAsFixed(0)} EGP',
    Tool.notes => d.notes ?? '',
    _ => '',
  };
  Widget row(Tool tool, {bool locked = false}) => tile(
    tool.name,
    locked
        ? null
        : () => edit(
            tool,
            field: switch (tool) {
              Tool.fabric => DesignRequestField.fabricFeel,
              Tool.details => DesignRequestField.pocket,
              Tool.extras => DesignRequestField.logo,
              _ => DesignRequestField.values.byName(tool.name),
            },
          ),
    value: summary(tool),
  );
  List<Widget> boardRows({bool locked = false}) => [
    tile(garment.name, locked ? null : () => go(StepId.pieces0)),
    tile(_styles[styleIndex], locked ? null : () => go(StepId.style0)),
    for (final tool in [Tool.color, Tool.fabric, Tool.details, Tool.extras])
      row(tool, locked: locked),
    tile(
      'fit',
      locked
          ? null
          : () => edit(
              Tool.measurements,
              option: 'fit',
              field: DesignRequestField.fit,
            ),
      value: t(d.fit.chosen?.name ?? 'decide'),
    ),
    tile(
      'size',
      locked
          ? null
          : () =>
                edit(Tool.measurements, field: DesignRequestField.measurements),
      value: sizeText,
    ),
  ];
  List<Widget> preferences({bool locked = false}) => [
    for (final tool in [Tool.deadline, Tool.budget, Tool.notes])
      row(tool, locked: locked),
    if (d.references.chosen case final refs?)
      tile(
        'photo',
        locked ? null : () => go(StepId.reference),
        value: t(refs.attributes.values.firstOrNull?.value ?? 'all'),
        image: refs.images.first.source == ReferenceSource.savedInspiration
            ? 'inspiration_board'
            : 'inspiration_blazer_photo',
      ),
    if (d.occasion.chosen case final o?)
      tile(
        'occasion',
        locked ? null : () => go(StepId.occasion),
        value: t(o.name),
      ),
    if (d.writtenIdea != null || d.voiceNote != null)
      tile(
        'idea',
        locked ? null : () => go(StepId.idea),
        value: d.writtenIdea ?? d.voiceNote?.transcript,
      ),
    for (final f in DetailField.values)
      if (!locked || details[f.index].chosen != null)
        tile(
          f.name,
          locked
              ? null
              : () => edit(
                  Tool.details,
                  option: f.name,
                  field: DesignRequestField.values.byName(f.name),
                ),
          value: t(
            details[f.index].chosen?.value ??
                (details[f.index] is DelegatedToDesigner ? 'decide' : ''),
          ),
        ),
  ];
  void submit() {
    if (!c.beginSubmission()) return;
    go(StepId.seal);
    // The local state transition is synchronous. Motion never decides success.
    c.finishSubmission(succeeded: true);
  }

  Widget brief() {
    switch (step) {
      case StepId.draft:
        return page(
          'draft',
          [hero('inspiration_board'), link('close', exit)],
          hint: 'session',
          action: 'resume',
          next: c.resumeDraft,
        );
      case StepId.board:
        return board();
      case StepId.preferences:
        return finalTouches();
      case StepId.confirm:
        return confirmation();
      default:
        return receipt();
    }
  }
}
