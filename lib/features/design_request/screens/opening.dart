part of 'journey_screen.dart';

extension _Opening on _Journey {
  String get firstName => t(designer).split(' ').first;
  String copy(String key) => t(key).replaceAll('@', firstName);
  Widget get savePill => pill('save', t('save'), c.saveSessionDraft);
  Widget get avatar => designer == 'laila'
      ? ClipOval(child: photo('designers_laila_avatar'))
      : ClipOval(
          child: Image.asset(
            customerDesignerById(AppLocalizations.of(context)!, designer).image,
            fit: BoxFit.cover,
          ),
        );
  Widget get briefPill => touch(
    'brief',
    () {
      if (step == StepId.board) {
        c.saveSessionDraft();
      } else {
        reviewBoard();
      }
    },
    Row(
      children: [
        SizedBox(width: 30, child: pieceImage(look)),
        Expanded(child: label(t(step == StepId.board ? 'save' : 'brief'), 12)),
        const SizedBox(width: 9),
      ],
    ),
    fill: card,
    r: 22,
  );
  Widget welcome() => frame(
    'welcome',
    [
      pos(
        0,
        116,
        393,
        14,
        label(t('atelier').split('').join(rtl ? '' : ' '), 11, 700),
      ),
      pos(10, 146, 373, 35, label(t('welcome'), 29, 700)),
      pos(8, 194, 377, 19, label(t('intro'), 15, 400, muted)),
      halo(25, 249, 343, 348),
      Positioned.fill(
        child: _Float(
          (v) => Stack(
            children: [
              shadow(62 + 15 * v, 593, 269 - 30 * v, 22),
              for (final p in [
                (GarmentType.dress, -55.0, 326 + 10 * v, 195.0, 231.0),
                (GarmentType.shirt, 300.0, 273 + 9 * v, 181.0, 253.0),
                (GarmentType.blazer, 48.0, 255 - 13 * v, 297.0, 336.0),
              ])
                pos(
                  p.$2,
                  p.$3,
                  p.$4,
                  p.$5,
                  GestureDetector(
                    onTap: () {
                      c.changeGarment(p.$1);
                      go(StepId.begin);
                    },
                    child: Opacity(
                      opacity: p.$1 == GarmentType.blazer ? 1 : .73,
                      child: pieceImage('garments_${p.$1.name}'),
                    ),
                  ),
                ),
              pos(
                254,
                530 - 7 * v,
                100,
                43,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final i in [0, 1, 4])
                        Padding(
                          padding: const EdgeInsets.all(2),
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: Color(_tones[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      pos(
        75,
        647,
        243,
        53,
        touch(
          'designer',
          () => go(StepId.designers),
          Row(
            children: [
              const SizedBox(width: 12),
              SizedBox.square(dimension: 42, child: avatar),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    label(t('by'), 12, 400, muted),
                    label(t(designer), 17),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      if (c.savedDraft != null)
        pos(
          80,
          702,
          233,
          42,
          pill('resume', t('resume'), c.resumeDraft, secondary: true),
        ),
    ],
    action: t('launch'),
    next: () => go(StepId.begin),
  );
  Widget begin() => frame(
    'begin',
    [
      choice(
        'direct',
        'inspiration_piece_sketch',
        224,
        () => start(StartingMethod.directPiece, StepId.pieces0),
      ),
      choice(
        'photo',
        'inspiration_blazer_photo',
        349,
        () => start(StartingMethod.photoReference, StepId.capture),
      ),
      choice(
        'discover',
        'inspiration_palette',
        474,
        () => start(StartingMethod.occasionDiscovery, StepId.occasion),
      ),
      choice('idea', 'inspiration_idea_sketch', 599, () => go(StepId.idea)),
      soft('designers', t('designers'), () => go(StepId.designers), 750),
    ],
    title: t('begin'),
    hint: copy('startHelp'),
    progress: 1,
    trailing: savePill,
  );
}
