part of 'journey_screen.dart';

extension _Studio on _Journey {
  int get styleIndex => d.style.chosen?.index ?? 0;
  String pick(String template, String name) =>
      t(template).replaceAll('@', t(name).toLowerCase());
  Widget browse(bool styles) {
    final index = styles ? styleIndex : garment.index;
    void select(int n) {
      if (styles) {
        c.selectStyle(Selected(StyleOption.values[n % 6]));
      } else {
        c.changeGarment(GarmentType.values[n % 3]);
      }
    }

    void shift(int n) => select(index + n);
    final stepLabel = label(styles ? '02 / 05' : '01 / 05', 14);
    final carousel = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (e) {
        if (e.primaryVelocity != 0) {
          shift((e.primaryVelocity! < 0) != rtl ? 1 : -1);
        }
      },
      child: styles ? deck(index, shift) : pieces(index, shift),
    );
    return frame(
      styles ? 'style' : 'piece',
      [
        Positioned.fill(child: carousel),
        if (styles) ...[
          for (int j = 0; j < 6; j++)
            pos(
              29.0 + 57 * j,
              607,
              49,
              56,
              touch(
                _styles[j],
                () => select(j),
                AnimatedContainer(
                  duration: ms(200),
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: j == index ? ink : card,
                  ),
                  child: photo('style_${_styles[j]}', radius: 10),
                ),
                r: 12,
              ),
            ),
          pos(
            24,
            683,
            150,
            46,
            pill('prev', '‹   ${t("previous")}', () => shift(-1)),
          ),
          pos(
            219,
            683,
            150,
            46,
            pill('nextLook', '${t("nextLook")}   ›', () => shift(1)),
          ),
          pos(
            292,
            248,
            48,
            48,
            touch(
              'like',
              () => toggleLike(index),
              AnimatedSwitcher(
                duration: ms(220),
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Icon(
                  likes.contains(index)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  key: ValueKey(likes.contains(index)),
                  color: ink,
                ),
              ),
              fill: card,
              r: 25,
            ),
          ),
        ] else ...[
          pos(
            10,
            576,
            373,
            28,
            label(t(['tailored', 'flowing', 'daily'][index]), 23, 700),
          ),
          pos(
            14,
            613,
            365,
            18,
            label(t('${garment.name}Help'), 14, 400, muted),
          ),
          for (final g in GarmentType.values)
            pos(
              36.0 + 109 * g.index,
              670,
              103,
              45,
              pill(
                g.name,
                t(g.name),
                () => select(g.index),
                selected: g == garment,
              ),
            ),
          for (final n in [-1, 1])
            pos(
              n < 0 ? 24 : 325,
              479,
              44,
              44,
              Material(
                elevation: 5,
                shadowColor: Colors.black26,
                shape: const CircleBorder(),
                color: card,
                child: touch(
                  'side$n',
                  () => shift(n),
                  Icon(
                    n == 1 ? Icons.chevron_right : Icons.chevron_left,
                    color: ink,
                  ),
                  r: 22,
                ),
              ),
            ),
        ],
      ],
      progress: styles ? 5 : 3,
      trailing: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: stepLabel,
      ),
      title: t(styles ? 'style' : 'piece'),
      hint: t(styles ? 'styleHelp' : 'piecesHelp'),
      action: styles
          ? pick('choose', _styles[index])
          : pick('pickPiece', garment.name),
      next: () {
        if (!styles && d.style.chosen == null) {
          c.selectStyle(const Selected(StyleOption.classic));
        }
        if (returningToBrief) {
          back();
          return;
        }
        go(styles ? StepId.preview : StepId.style0);
      },
    );
  }

  Widget pieces(int i, void Function(int) shift) => Stack(
    children: [
      halo(38, 219, 317, 360),
      shadow(82, 532, 229, 30),
      for (final n in [-1, 1, 0])
        AnimatedPositionedDirectional(
          key: ValueKey('garment-${(i + n) % 3}'),
          duration: ms(420),
          curve: Curves.easeInOut,
          start: n == 0
              ? 62
              : n < 0
              ? -118
              : 320,
          top: n == 0 ? 218 : 293,
          width: n == 0 ? 269 : 187,
          height: n == 0 ? 312 : 195,
          child: GestureDetector(
            onTap: () => shift(n),
            child: AnimatedOpacity(
              opacity: n == 0 ? 1 : 0.66,
              duration: ms(420),
              child: pieceImage(
                'garments_${GarmentType.values[(i + n) % 3].name}',
              ),
            ),
          ),
        ),
    ],
  );
  Widget deck(int i, void Function(int) shift) => Stack(
    children: [
      for (final depth in [2, 1, 0, -1])
        AnimatedPositionedDirectional(
          key: ValueKey('card-${(i + depth) % 6}'),
          duration: ms(420),
          curve: Curves.easeInOut,
          start: depth < 0 ? -385 : 43,
          top: 237,
          width: 307,
          height: 326,
          child: AnimatedRotation(
            turns: depth < 0 ? -0.08 : [0.0, -.018, .016][depth],
            duration: ms(420),
            child: GestureDetector(
              onTap: () => shift(1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x290d392e),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 247,
                        child: photo(
                          'style_${_styles[(i + depth) % 6]}',
                          radius: 21,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: label(
                                  t(_styles[(i + depth) % 6]),
                                  22,
                                  700,
                                ),
                              ),
                              label(
                                '0${(i + depth) % 6 + 1}  /  06',
                                12,
                                500,
                                muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
  Widget studio() {
    switch (step) {
      case StepId.pieces0:
        return browse(false);
      case StepId.style0:
        return browse(true);
      case StepId.preview:
        return frame(
          'preview',
          [
            pos(12, 134, 369, 16, label(t('first'), 12, 700)),
            pos(10, 168, 373, 32, label(t('point'), 27, 700)),
            pos(12, 210, 369, 19, label(copy('pointHelp'), 15, 400, muted)),
            halo(35, 200, 323, 330),
            shadow(66, 516, 261, 26),
            pos(68, 247, 257, 262, pieceImage(look)),
            for (final n in likes)
              pos(
                66 + 45.0 * n,
                536,
                37,
                34,
                touch(
                  'liked$n',
                  () => c.selectStyle(Selected(StyleOption.values[n])),
                  photo('style_${_styles[n]}', radius: 8),
                  r: 8,
                ),
              ),
            line(
              garment.name,
              t('pieceLabel'),
              t(garment.name),
              () => go(StepId.pieces0),
              577,
              h: 62,
              font: 16,
            ),
            line(
              _styles[styleIndex],
              t('styleLabel'),
              t(_styles[styleIndex]),
              back,
              652,
              h: 62,
              font: 16,
            ),
          ],
          action: t('personal'),
          next: () => go(StepId.studio),
        );
      case StepId.studio:
        return frame(
          'studio',
          [
            garmentStage(look, tint: tone(d.color.chosen)),
            tabs(edit),
            for (final (j, f) in [Tool.color, Tool.fabric, Tool.extras].indexed)
              line(
                'row-${f.name}',
                t(f.name),
                summary(f).isEmpty ? t(j == 2 ? 'empty' : 'unset') : summary(f),
                () => edit(f),
                515 + 50.0 * j,
              ),
            soft('decide', t('decide'), () {
              if (d.color is Unselected) {
                c.selectColor(const DelegatedToDesigner());
              }
              if (d.fabricFeel is Unselected &&
                  d.specificMaterial is Unselected) {
                c.selectFabricFeel(const DelegatedToDesigner());
              }
              go(StepId.fit1);
            }),
          ],
          title: t('studio'),
          hint: copy('studioHelp'),
          trailing: briefPill,
          progress: 4,
          action: t('chooseFit'),
          next: () => go(StepId.fit1),
        );
      case StepId.fit1:
        return fitting();
      default:
        return frame(
          'size',
          [
            for (final (j, k) in ['savedSize', 'global', 'guided'].indexed)
              choice(
                k,
                ['sizing_tape', 'sizing_size_tag', 'sizing_waist'][j],
                229 + 146.0 * j,
                () => edit(Tool.measurements, option: k),
                h: 128,
              ),
            soft('later', t('laterBrief'), () {
              c.deferMeasurements();
              go(StepId.board);
            }, 734),
          ],
          title: t('size'),
          hint: t('sizeHelp'),
          progress: 4,
          trailing: briefPill,
        );
    }
  }

  Widget fitting() {
    final i = d.fit.chosen?.index ?? 1;
    void select(int j) =>
        c.selectFit(Selected(FitPreference.values[j.clamp(0, 3)]));
    void drag(double x) {
      final j = ((x - 20) / 88).floor();
      select(rtl ? 3 - j : j);
    }

    return frame(
      'fit',
      [
        pos(
          24,
          210,
          345,
          355,
          DecoratedBox(
            decoration: BoxDecoration(
              color: sage,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        for (final n in [-1, 1])
          pos(
            n < 0 ? 32 : 279,
            238,
            82,
            300,
            touch(
              'fit$n',
              () => select(i + n),
              Opacity(
                opacity: .55,
                child: photo(n < 0 ? 'fit_fitted' : 'fit_oversized'),
              ),
            ),
          ),
        pos(
          124,
          210,
          145,
          355,
          GestureDetector(
            onTap: () => select((i + 1) % 4),
            onHorizontalDragEnd: (e) =>
                select(i + (e.primaryVelocity! < 0 ? 1 : -1)),
            child: AnimatedSwitcher(
              duration: ms(420),
              child: ClipRRect(
                key: ValueKey(i),
                borderRadius: BorderRadius.circular(24),
                child: Transform.scale(
                  scale: i == 2 ? 1.14 : 1,
                  child: photo(
                    'fit_${['fitted', 'regular', 'oversized', 'oversized'][i]}',
                  ),
                ),
              ),
            ),
          ),
        ),
        pos(64, 607, 265, 4, ColoredBox(color: ink.withValues(alpha: .18))),
        AnimatedPositionedDirectional(
          duration: ms(380),
          curve: Curves.easeInOut,
          start: 54 + 88.5 * i,
          top: 599,
          width: 20,
          height: 20,
          child: CircleAvatar(backgroundColor: ink),
        ),
        for (final f in FitPreference.values)
          pos(
            20 + 88.0 * f.index,
            588,
            87,
            73,
            touch(
              f.name,
              () => select(f.index),
              Align(
                alignment: Alignment.bottomCenter,
                child: label(t(f.name), 13, f.index == i ? 700 : 400),
              ),
            ),
          ),
        pos(
          0,
          582,
          393,
          40,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (e) => drag(e.localPosition.dx),
            onHorizontalDragUpdate: (e) => drag(e.localPosition.dx),
          ),
        ),
        soft('decide', copy('leave'), () {
          c.selectFit(const DelegatedToDesigner());
          go(StepId.size);
        }),
      ],
      title: t('fit'),
      hint: t('fitHint'),
      progress: 4,
      trailing: briefPill,
      action: pick('choose', FitPreference.values[i].name),
      next: () => go(StepId.size),
    );
  }
}

Color? tone(DesignColor? color) => switch (color) {
  NamedDesignColor(:final value) => Color(_tones[value.index]),
  CustomDesignColor(:final argb) => Color(argb),
  _ => null,
};
