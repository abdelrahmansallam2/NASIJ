part of 'journey_screen.dart';

extension _Review on _Journey {
  String value(Tool tool, [String fallback = 'unset']) =>
      summary(tool).isEmpty ? t(fallback) : summary(tool);
  Widget entry(Tool f, String key, double y, {String fallback = 'unset'}) =>
      line(
        f.name,
        t(key),
        value(f, fallback),
        () => edit(
          f,
          field: switch (f) {
            Tool.fabric => DesignRequestField.fabricFeel,
            Tool.extras => DesignRequestField.logo,
            _ => DesignRequestField.values.byName(f.name),
          },
        ),
        y,
      );
  Widget pieceRow(double y) => line(
    garment.name,
    t('pieceLabel'),
    t(garment.name),
    () => go(StepId.pieces0),
    y,
  );
  Widget styleRow(double y) => line(
    _styles[styleIndex],
    t('styleLabel'),
    t(_styles[styleIndex]),
    () => go(StepId.style0),
    y,
  );
  Widget sizeRow(double y) => line(
    'size',
    t('sizeLabel'),
    d.measurementMethod.chosen == null ? t('laterLabel') : sizeText,
    () => edit(Tool.measurements, field: DesignRequestField.measurements),
    y,
  );
  Widget board() => frame(
    'board',
    [
      pos(
        24,
        214,
        345,
        177,
        touch(
          'details',
          () => edit(Tool.details),
          Stack(
            children: [
              pos(5, 9, 161, 159, pieceImage(look, tint: tone(d.color.chosen))),
              pos(
                172,
                10,
                159,
                85,
                photo(
                  d.fabricFeel.chosen == null
                      ? 'inspiration_palette'
                      : 'fabric_${d.fabricFeel.chosen!.name}',
                ),
              ),
              pos(
                172,
                102,
                159,
                65,
                photo(
                  d.references.chosen == null
                      ? 'inspiration_idea_sketch'
                      : 'inspiration_reference',
                ),
              ),
            ],
          ),
          fill: dark ? card : const Color(0xffeee9df),
          r: 22,
        ),
      ),
      pieceRow(402),
      styleRow(450),
      entry(Tool.color, 'color', 498),
      entry(Tool.fabric, 'fabric', 546),
      entry(Tool.extras, 'extra', 594, fallback: 'empty'),
      line(
        'fit',
        t('fitLabel'),
        t(d.fit.chosen?.name ?? 'decide'),
        () => edit(
          Tool.measurements,
          option: 'fit',
          field: DesignRequestField.fit,
        ),
        642,
      ),
      sizeRow(690),
    ],
    title: t('board'),
    hint: t('edit'),
    trailing: savePill,
    progress: 5,
    action: t('reviewDetails'),
    next: () => go(StepId.preferences),
  );
  Widget finalTouches() => frame(
    'preferences',
    [
      entry(Tool.deadline, 'deadline', 211),
      entry(Tool.budget, 'money', 259),
      entry(Tool.notes, 'note', 307, fallback: 'empty'),
      line(
        'photo',
        t('inspire'),
        d.writtenIdea ??
            d.voiceNote?.transcript ??
            t(
              d.references.chosen?.attributes.values.firstOrNull?.value ??
                  'empty',
            ),
        () => go(
          d.references.chosen != null
              ? StepId.reference
              : d.writtenIdea != null
              ? StepId.write
              : d.voiceNote != null
              ? StepId.listen
              : StepId.capture,
        ),
        355,
      ),
      line(
        'occasion',
        t('occasionLabel'),
        t(d.occasion.chosen?.name ?? 'any'),
        () => go(StepId.occasion),
        403,
      ),
      for (final f in DetailField.values)
        line(
          f.name,
          t(f.name),
          t(
            details[f.index].chosen?.value ??
                (details[f.index] is DelegatedToDesigner ? 'decide' : 'unset'),
          ),
          () => edit(
            Tool.details,
            option: f.name,
            field: DesignRequestField.values.byName(f.name),
          ),
          451 + 48.0 * f.index,
        ),
    ],
    title: t('preferences'),
    hint: t('optional'),
    progress: 5,
    trailing: briefPill,
    action: t('reviewDesigner'),
    next: () => go(StepId.confirm),
  );
  void reviewBoard() {
    if (c.history.any(
      (e) => e is OwnedJourneyLocation && e.step == StepId.board,
    )) {
      while (c.currentStep != StepId.board && c.goBack()) {}
    } else {
      go(StepId.board);
    }
  }

  Widget confirmation() => frame(
    'confirm',
    [
      pos(
        158,
        215,
        76,
        76,
        touch('designer', () => go(StepId.designers), avatar, r: 40),
      ),
      pos(10, 308, 373, 24, label(t(designer), 20)),
      pieceRow(363),
      styleRow(415),
      sizeRow(467),
      entry(Tool.deadline, 'deadline', 519),
      entry(Tool.budget, 'money', 571),
      soft('review', t('review'), reviewBoard, 687),
    ],
    title: t('confirm'),
    hint: t('prototype'),
    trailing: briefPill,
    progress: 5,
    action: t('send'),
    next: submit,
  );
  Widget receipt() {
    final sealing = step == StepId.seal, tracking = step == StepId.track;
    return frame(
      step.name,
      [
        if (sealing)
          TweenAnimationBuilder<double>(
            duration: ms(1250),
            curve: const Interval(.36, 1, curve: Curves.easeInOut),
            tween: Tween(begin: 0, end: 1),
            onEnd: () {
              if (mounted && c.currentStep == StepId.seal) go(StepId.sent);
            },
            builder: (_, v, child) => Stack(
              children: [
                pos(
                  99 - 75 * v,
                  327 - 98 * v,
                  195 + 150 * v,
                  195 + 150 * v,
                  child!,
                ),
              ],
            ),
            child: photo('feedback_envelope', radius: 25),
          )
        else ...[
          pos(
            24,
            229,
            345,
            345,
            touch(
              'summary',
              showSummary,
              photo('feedback_envelope', radius: 25),
              r: 25,
            ),
          ),
          pos(
            24,
            599,
            345,
            39,
            touch('receipt', showSummary, label(t(designer), 18)),
          ),
          soft('close', copy('returnProfile'), exit, 687),
        ],
      ],
      title: t(
        sealing
            ? 'sending'
            : tracking
            ? 'waiting'
            : 'sentTitle',
      ),
      hint: t('prototype'),
      hideBack: true,
      action: t(tracking ? 'another' : 'track'),
      next: sealing
          ? null
          : tracking
          ? () {
              c.startNewDesign(selectedDesignerId: designer);
            }
          : () => go(StepId.track),
    );
  }

  void showSummary() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: .87,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            label(t('summary'), 22),
            _gap,
            ...boardRows(locked: true),
            ...preferences(locked: true),
          ],
        ),
      ),
    );
  }
}
