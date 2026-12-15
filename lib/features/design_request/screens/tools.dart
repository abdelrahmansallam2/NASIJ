part of 'journey_screen.dart';

extension _StudioTools on _Editing {
  String get garmentAsset => 'garments_${d.garment.chosen!.name}';
  Widget get editorHeader => touch(
    'return',
    back,
    Row(
      children: [
        SizedBox(width: 31, child: pieceImage(garmentAsset)),
        Expanded(child: label(t('brief'), 12)),
        const SizedBox(width: 9),
      ],
    ),
    fill: card,
    r: 22,
  );
  Widget tools() {
    final current = Tool.values.byName(view);
    final section = current.index;
    void switchTab(Tool target) {
      if (target != current) widget.switchTool(target);
    }

    void finish() {
      if (current == Tool.color) {
        done(
          ColorFeatureResult(
            Selected<DesignColor>(
              colorIndex < 6
                  ? NamedDesignColor(PaletteColor.values[colorIndex])
                  : CustomDesignColor(_tones[colorIndex]),
            ),
          ),
        );
      } else if (current == Tool.fabric) {
        done(
          FabricFeatureResult(
            feel: Selected(feel),
            material: const Unselected(),
          ),
        );
      } else {
        back();
      }
    }

    return frame(
      view,
      [
        garmentStage(
          garmentAsset,
          tint: section == 0
              ? (colorIndex == 0 ? null : Color(_tones[colorIndex]))
              : tone(d.color.chosen),
        ),
        tabs(switchTab, active: current),
        if (current == Tool.color) ...[
          for (int j = 0; j < 6; j++)
            pos(
              24 + 58.0 * j,
              521,
              54,
              78,
              touch(
                _colors[j],
                () => change(() => colorIndex = j),
                Column(
                  children: [
                    AnimatedContainer(
                      duration: ms(220),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(_tones[j]),
                        border: Border.all(
                          width: 2,
                          color: j == colorIndex ? ink : card,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    label(t(_colors[j]), 10),
                  ],
                ),
              ),
            ),
          line('more', t('more'), '', () => push('more'), 608, h: 58, font: 15),
          soft(
            'surprise',
            t('trySage'),
            () => change(() => colorIndex = 5),
            680,
          ),
        ] else if (current == Tool.fabric) ...[
          for (final f in FabricFeel.values)
            pos(
              24 + 176.0 * (f.index % 2),
              514 + 74.0 * (f.index ~/ 2),
              169,
              66,
              touch(
                f.name,
                () => change(() => feel = f),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 58,
                        child: photo('fabric_${f.name}', radius: 12),
                      ),
                      const SizedBox(width: 5),
                      Expanded(child: label(t(f.name), 13)),
                    ],
                  ),
                ),
                fill: feel == f ? sage : card,
              ),
            ),
          soft('material', t('material'), () => push('material'), 687),
        ] else if (current == Tool.details) ...[
          for (final p in [
            ('pocket', 220.0, 340.0),
            ('sleeve', 99.0, 321.0),
            ('collar', 180.0, 238.0),
          ])
            pos(
              p.$2,
              p.$3,
              36,
              36,
              pill(
                'spot-${p.$1}',
                '+',
                () => push(p.$1),
                selected: true,
                font: 20,
              ),
            ),
          for (final f in DetailField.values)
            pos(
              24 + 175.0 * (f.index % 2),
              509 + 74.0 * (f.index ~/ 2),
              169,
              64,
              pill(f.name, '${t(f.name)}   ›', () => push(f.name), r: 16),
            ),
        ] else ...[
          for (final (j, e) in [
            ExtraField.embroidery,
            ExtraField.print,
            ExtraField.logo,
            ExtraField.initials,
          ].indexed)
            pos(
              24 + 175.0 * (j % 2),
              509 + 74.0 * (j ~/ 2),
              169,
              64,
              pill(e.name, t(e.name), () {
                extra = e;
                push(
                  e == ExtraField.logo || e == ExtraField.initials
                      ? e.name
                      : 'place',
                );
              }, r: 16),
            ),
          soft('decide', t('decide'), back, 663),
        ],
      ],
      title: t(['chooseColor', 'feel', 'explore', 'touches'][section]),
      hint: t(['colorHelp', 'feelHelp', 'tapPoint', 'personalHelp'][section]),
      progress: 4,
      trailing: editorHeader,
      action: t('finishTool'),
      next: finish,
    );
  }

  Widget options(
    String title,
    String asset,
    List<(String, VoidCallback)> options, {
    String hint = 'option',
    VoidCallback? delegate,
  }) {
    return frame(
      view,
      [
        pos(24, 220, 345, 254, photo(asset, radius: 20)),
        for (final (i, item) in options.indexed)
          line(
            item.$1,
            t(item.$1),
            '',
            item.$2,
            495 + 78.0 * i,
            h: 58,
            font: 15,
          ),
        if (delegate != null) soft('decide', t('decide'), delegate, 752),
      ],
      title: t(title),
      hint: t(hint),
      progress: view == 'deadline' || view == 'budget' ? 5 : 4,
      trailing: editorHeader,
    );
  }
}
