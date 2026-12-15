part of 'journey_screen.dart';

extension _Measurements on _Editing {
  List<MeasurementField> get fields =>
      DesignJourneyCatalog.guidedMeasurementsFor(d.garment.chosen!) ??
      DesignJourneyCatalog.guidedMeasurementsFor(GarmentType.blazer)!;
  Map<MeasurementField, MeasurementValue> get sample =>
      d.savedMeasurements.chosen?.values ??
      {
        for (final f in MeasurementField.values)
          f: MeasurementValue([88.0, 70.0, 39.0, 58.0, 96.0, 168.0][f.index]),
      };
  void saveMeasurements(bool later, {MeasurementField? current}) => done(
    MeasurementFeatureResult(
      method: later
          ? const Deferred()
          : const Selected(MeasurementMethod.guided),
      progress: MeasurementProgress(values: values, currentField: current),
    ),
  );
  Widget measurements() {
    switch (view) {
      case 'fit':
        return page('fit', [
          for (final f in FitPreference.values)
            tile(
              f.name,
              () => done(FitFeatureResult(Selected(f))),
              selected: d.fit.chosen == f,
            ),
          link(
            'decide',
            () => done(const FitFeatureResult(DelegatedToDesigner())),
          ),
        ], level: 4);
      case 'measurements':
        return page('size', [
          for (final id in ['savedSize', 'global', 'guided'])
            tile(id, () => push(id)),
          link(
            'later',
            () => saveMeasurements(
              true,
              current: d.measurementProgress.currentField,
            ),
          ),
        ], level: 4);
      case 'global':
        return frame(
          'global',
          [
            pos(24, 221, 345, 230, photo('sizing_size_tag', radius: 24)),
            for (final g in GlobalSize.values)
              pos(
                24 + 117.0 * (g.index % 3),
                480 + 80.0 * (g.index ~/ 3),
                110,
                70,
                pill(
                  g.name.toUpperCase(),
                  g.name.toUpperCase(),
                  () => done(
                    MeasurementFeatureResult(
                      method: const Selected(MeasurementMethod.globalSize),
                      globalSize: Selected(g),
                      progress: MeasurementProgress(),
                    ),
                  ),
                  selected: d.globalSize.chosen == g,
                  font: 19,
                  r: 17,
                ),
              ),
            pos(
              24,
              674,
              345,
              79,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: label(t('sizeHelp'), 13, 500),
                ),
              ),
            ),
          ],
          title: t('usual'),
          hint: t('usualHelp'),
          progress: 4,
          trailing: editorHeader,
        );
      case 'savedSize':
      case 'verify':
        final saved = view == 'savedSize';
        final set = saved ? sample : values;
        void editField(MeasurementField f) {
          if (saved) values.addAll(sample);
          push(f.name);
        }
        return frame(
          view,
          [
            pos(24, 218, 345, 174, photo('sizing_tape')),
            for (final f in saved ? MeasurementField.values : fields)
              pos(
                24 + 176.0 * (f.index % 2),
                414 + 82.0 * (f.index ~/ 2),
                169,
                73,
                touch(
                  f.name,
                  () => editField(f),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      label(t(f.name), 12, 400, muted),
                      const SizedBox(height: 3),
                      label('${set[f]?.value ?? "–"} cm', 18),
                    ],
                  ),
                  fill: card,
                ),
              ),
            soft('guided', t('guided'), () => editField(fields.first), 687),
          ],
          title: t(view),
          hint: t('cm'),
          progress: 4,
          trailing: editorHeader,
          next: () => saved
              ? done(
                  MeasurementFeatureResult(
                    method: const Selected(MeasurementMethod.savedProfile),
                    progress: MeasurementProgress(),
                    savedProfile: Selected(SavedMeasurementSet(values: sample)),
                  ),
                )
              : saveMeasurements(false),
        );
      default:
        final f = view == 'guided'
            ? (d.measurementProgress.currentField ?? fields.first)
            : MeasurementField.values.byName(view);
        final idx = fields.indexOf(f);
        final value = (values[f] ?? sample[f]!).value;
        final max = f == MeasurementField.shoulder || f == MeasurementField.arm
            ? 110.0
            : 250.0;
        void adjust(double n) => change(
          () => values[f] = MeasurementValue(n.clamp(10, max).toDouble()),
        );
        return frame(
          f.name,
          [
            halo(87, 255, 217, 220),
            pos(
              106,
              201,
              180,
              320,
              SvgPicture.asset('assets/images/journey/sizing_mannequin.svg'),
            ),
            AnimatedPositionedDirectional(
              duration: ms(420),
              curve: Curves.easeInOut,
              start: 164,
              top: [301.0, 339.0, 264.0, 375.0, 384.0, 211.0][f.index],
              width: 64,
              height: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            pos(
              12,
              522,
              369,
              14,
              label(
                '${t("measure")}   ${idx < 0 ? f.index + 1 : idx + 1} / ${idx < 0 ? 6 : fields.length}',
                11,
                700,
              ),
            ),
            for (int j = 0; j < 33; j++)
              pos(
                36 + 10.0 * j,
                j % 4 == 0 ? 551 : 560,
                2,
                j % 4 == 0 ? 17 : 8,
                ColoredBox(color: j == 16 ? ink : ink.withValues(alpha: .22)),
              ),
            pos(
              24,
              539,
              345,
              44,
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (e) =>
                    adjust(value + e.delta.dx * (rtl ? -0.5 : 0.5)),
                onTapDown: (e) =>
                    adjust(value + (e.localPosition.dx < 172 ? -.5 : .5)),
              ),
            ),
            pos(
              24,
              584,
              345,
              74,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    label(value.toStringAsFixed(value % 1 == 0 ? 0 : 1), 24),
                    label('cm', 12, 400, muted),
                  ],
                ),
              ),
            ),
            for (final n in [-1, 1])
              pos(
                n < 0 ? 36 : 305,
                595,
                52,
                52,
                pill(
                  n < 0 ? 'minus' : 'plus',
                  n < 0 ? '−' : '+',
                  () => adjust(value + n * .5),
                  secondary: true,
                  font: 24,
                ),
              ),
            soft('finish', t('finish'), () {
              values[f] = MeasurementValue(value);
              saveMeasurements(true, current: idx < 0 ? fields.first : f);
            }, 678),
          ],
          title: t(f.name),
          hint: t('${f.name}Tip'),
          progress: 4,
          trailing: editorHeader,
          action: t(idx == fields.length - 1 ? 'verify' : 'measureNext'),
          next: () {
            values[f] = MeasurementValue(value);
            push(
              idx < 0 || idx == fields.length - 1
                  ? 'verify'
                  : fields[idx + 1].name,
            );
          },
        );
    }
  }
}
