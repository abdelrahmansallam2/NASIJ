part of 'journey_screen.dart';

extension _Discovery on _Journey {
  void start(StartingMethod method, StepId target) {
    if (d.startingMethod.chosen != method) {
      c.updateWrittenIdea(null);
      c.updateVoiceNote(null);
      c.updateOccasion(const Unselected());
      c.updateReferences(const Unselected());
    }
    c.selectStartingMethod(Selected(method));
    go(target);
  }

  void suggestPiece() {
    if (returningToBrief) {
      back();
      return;
    }
    c.changeGarment(switch (d.occasion.chosen) {
      Occasion.wedding || Occasion.party => GarmentType.dress,
      Occasion.vacation || Occasion.everyday => GarmentType.shirt,
      _ => GarmentType.blazer,
    });
    c.selectStyle(const Selected(StyleOption.classic));
    go(StepId.suggest);
  }

  Widget discovery() {
    final refs = d.references.chosen;
    final source = step == StepId.camera
        ? ReferenceSource.camera
        : step == StepId.saved
        ? ReferenceSource.savedInspiration
        : ReferenceSource.library;
    final sample = step == StepId.saved
        ? 'inspiration_board'
        : 'inspiration_blazer_photo';
    final focus = refs?.attributes[LocalOptionKey('focus')]?.value;
    switch (step) {
      case StepId.welcome:
        return welcome();
      case StepId.begin:
        return begin();
      case StepId.designers:
        return page('designers', [
          for (final id in customerDesigners(
            AppLocalizations.of(context)!,
          ).where((item) => item.openForRequests).map((item) => item.id))
            tile(
              id,
              () {
                c.selectDesigner(id);
                c.goBack();
                if (step == StepId.welcome) go(StepId.begin);
              },
              selected: id == designer,
              icon: id == 'laila'
                  ? art('designers_laila_avatar', 54)
                  : CircleAvatar(child: Text(t(id)[0])),
            ),
        ]);
      case StepId.capture:
        return frame(
          'capture',
          [
            pos(24, 221, 345, 282, photo('inspiration_upload')),
            for (final (j, id) in [
              StepId.library,
              StepId.camera,
              StepId.saved,
            ].indexed)
              line(
                id.name,
                t(id.name),
                '',
                () => go(id),
                524 + 71.0 * j,
                h: 58,
                font: 15,
              ),
            soft('skip', t('skipPieces'), () => go(StepId.pieces0), 752),
          ],
          title: t('bring'),
          hint: t('referenceHelp'),
          progress: 1,
          trailing: savePill,
        );
      case StepId.camera:
      case StepId.library:
      case StepId.saved:
        return frame(
          step.name,
          [
            pos(24, 219, 345, 417, photo(sample)),
            soft('source', t('source'), back),
          ],
          title: t(step.name),
          hint: t('sample'),
          progress: 1,
          trailing: savePill,
          action: t('usePhoto'),
          next: () {
            c.updateReferences(
              Selected(
                ReferenceCollection(
                  images: [
                    ReferenceImage(
                      localUri: 'assets/images/journey/$sample.png',
                      source: source,
                    ),
                  ],
                ),
              ),
            );
            go(StepId.reference);
          },
        );
      case StepId.reference:
        return frame(
          'reference',
          [
            pos(
              24,
              214,
              345,
              220,
              photo(
                refs?.images.first.source == ReferenceSource.savedInspiration
                    ? 'inspiration_board'
                    : 'inspiration_reference',
              ),
            ),
            for (final (j, f) in [
              'color',
              'shape',
              'fabric',
              'details',
              'all',
            ].indexed)
              line(
                f,
                t(f),
                focus == f ? '✓' : '',
                () {
                  c.updateReferences(
                    Selected(
                      ReferenceCollection(
                        images: refs!.images,
                        attributes: {
                          LocalOptionKey('focus'): LocalOptionKey(f),
                        },
                      ),
                    ),
                  );
                },
                449 + 59.0 * j,
                h: 51,
                font: 15,
              ),
          ],
          title: t('reference'),
          hint: t('attention'),
          trailing: savePill,
          progress: 1,
          next: () {
            if (focus == null) {
              c.updateReferences(
                Selected(
                  ReferenceCollection(
                    images: refs!.images,
                    attributes: {
                      LocalOptionKey('focus'): LocalOptionKey('all'),
                    },
                  ),
                ),
              );
            }
            if (returningToBrief) {
              back();
              return;
            }
            go(StepId.match);
          },
        );
      case StepId.match:
        return frame(
          'match',
          [
            pos(
              24,
              221,
              345,
              411,
              photo('inspiration_blazer_photo', radius: 24),
            ),
            soft('different', t('different'), () => go(StepId.pieces0)),
          ],
          title: t('match'),
          hint: t('sample'),
          progress: 1,
          trailing: savePill,
          action: pick('choose', 'blazer'),
          next: () {
            c.changeGarment(GarmentType.blazer);
            c.selectStyle(const Selected(StyleOption.classic));
            go(StepId.studio);
          },
        );
      case StepId.occasion:
        return frame(
          'occasion',
          [
            for (final o in Occasion.values)
              pos(
                24 + 178.0 * (o.index % 2),
                215 + 197.0 * (o.index ~/ 2),
                167,
                184,
                touch(
                  o.name,
                  () {
                    c.updateOccasion(Selected(o));
                    suggestPiece();
                  },
                  Column(
                    children: [
                      SizedBox(height: 143, child: photo('occasion_${o.name}')),
                      Expanded(child: Center(child: label(t(o.name), 14))),
                    ],
                  ),
                  fill: card,
                ),
              ),
          ],
          title: t('occasion'),
          hint: t('closest'),
          progress: 1,
          trailing: savePill,
        );
      case StepId.suggest:
        return frame(
          'suggest',
          [
            pos(
              24,
              214,
              345,
              128,
              photo('occasion_${d.occasion.chosen!.name}'),
            ),
            for (final g in GarmentType.values)
              choice(g.name, 'garments_${g.name}', 357 + 119.0 * g.index, () {
                c.changeGarment(g);
                c.selectStyle(const Selected(StyleOption.classic));
                go(StepId.style0);
              }, h: 108),
          ],
          title: t('suggest'),
          hint: t(d.occasion.chosen!.name),
          progress: 1,
          trailing: savePill,
          action: pick('choose', garment.name),
          next: () => go(StepId.style0),
        );
      case StepId.idea:
        return frame(
          'idea',
          [
            pos(24, 219, 345, 265, photo('inspiration_idea_sketch')),
            line(
              'write',
              t('write'),
              '',
              () => start(StartingMethod.writtenIdea, StepId.write),
              510,
              h: 58,
              font: 15,
            ),
            line(
              'record',
              t('record'),
              '',
              () => start(StartingMethod.voiceIdea, StepId.record),
              583,
              h: 58,
              font: 15,
            ),
            line(
              'photo',
              t('photo'),
              '',
              () => start(StartingMethod.photoReference, StepId.capture),
              656,
              h: 58,
              font: 15,
            ),
            soft('skip', t('skipPieces'), () => go(StepId.pieces0), 750),
          ],
          title: t('tell'),
          hint: t('few'),
          progress: 1,
          trailing: savePill,
        );
      case StepId.write:
        return page(
          'write',
          [
            TextFormField(
              initialValue: d.writtenIdea,
              maxLength: 600,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: t('example'),
                filled: true,
                fillColor: card,
                border: const OutlineInputBorder(),
              ),
              onChanged: c.updateWrittenIdea,
            ),
          ],
          next: (d.writtenIdea ?? '').trim().isEmpty
              ? null
              : () => go(StepId.pieces0),
        );
      case StepId.record:
      case StepId.listen:
        final recording = step == StepId.record;
        return frame(
          step.name,
          [
            halo(36, 218, 321, 321),
            pos(
              44,
              255,
              305,
              178,
              TweenAnimationBuilder<double>(
                duration: ms(1250),
                tween: Tween(begin: 0, end: 1),
                builder: (_, v, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < 40; i++)
                      Container(
                        width: 4,
                        height:
                            10 +
                            (i * 29 % 103) *
                                (.4 + .6 * ((v * 6 + i % 8) % 2 - 1).abs()),
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: i / 40 < v ? ink : sage,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            pos(24, 454, 345, 50, label('00:12', 30, 700)),
            pos(
              24,
              530,
              345,
              76,
              Center(
                child: Text(
                  t('example'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ink, fontSize: 17),
                ),
              ),
            ),
            if (!recording) soft('again', t('record'), back),
          ],
          title: t(step.name),
          hint: t('sample'),
          progress: 1,
          trailing: savePill,
          action: t(recording ? 'listen' : 'next'),
          next: recording
              ? () => go(StepId.listen)
              : () {
                  c.updateVoiceNote(
                    VoiceNoteDraft(
                      localUri: 'sample:idea',
                      transcript: t('example'),
                    ),
                  );
                  go(StepId.pieces0);
                },
        );
      default:
        throw StateError(step.name);
    }
  }
}
