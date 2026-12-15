part of '../screens/journey_screen.dart';

const _ink = Color(0xff144b3e), _paper = Color(0xfff7f5f0);
const _tones = [
  0xff797b48,
  0xffd9c4a6,
  0xffc68887,
  0xff202f44,
  0xfff4eedf,
  0xff97ac91,
  0xffb75b42,
  0xff232323,
];
const _styles = [
  'classic',
  'relaxed',
  'minimal',
  'bold',
  'elegant',
  'streetwear',
];
const _gap = SizedBox(height: 12);
mixin _Atelier<T extends StatefulWidget> on State<T> {
  String t(String id) => AppLocalizations.of(context)!.label(id);
  bool get dark => Theme.of(context).brightness == Brightness.dark;
  Color get ink => dark ? const Color(0xffb6e2cf) : _ink;
  Color get card => dark ? const Color(0xff233932) : Colors.white;
  Duration get speed =>
      Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320);
  void back();
  Widget art(String id, [double h = 190]) => Image.asset(
    'assets/images/journey/$id.png',
    height: h,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
  Widget hero(String id, {double h = 248, Color? tint, double scale = 1}) {
    Widget image = art(id, h);
    if (tint != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.mode(
          tint.withValues(alpha: .64),
          BlendMode.srcATop,
        ),
        child: image,
      );
    }
    return Container(
      height: h + 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            dark ? Colors.white24 : const Color(0xffe1e8d6),
            dark ? const Color(0x0011241e) : const Color(0x00e1e8d6),
          ],
        ),
      ),
      child: AnimatedSwitcher(
        duration: speed,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((id, tint, scale)),
          duration: speed,
          tween: Tween(begin: .86, end: 1),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Transform.translate(
            offset: Offset(0, 90 * (1 - v)),
            child: Transform.scale(scale: v * scale, child: child),
          ),
          child: image,
        ),
      ),
    );
  }

  Widget tile(
    String id,
    VoidCallback? tap, {
    String? value,
    String? image,
    Widget? icon,
    bool selected = false,
    String? key,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected
            ? (dark ? const Color(0xff355c4e) : const Color(0xffe2ebdd))
            : card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(color: selected ? ink : ink.withValues(alpha: .1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey(key ?? id),
          onTap: tap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Row(
                children: [
                  if (image != null || icon != null) ...[
                    SizedBox(
                      width: icon is Icon ? 23 : 58,
                      child:
                          icon ??
                          ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: art(image!, 62),
                          ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t(id),
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        if (value != null && value.isNotEmpty)
                          Text(
                            value,
                            style: TextStyle(
                              color: ink.withValues(alpha: .8),
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected || tap != null)
                    Icon(
                      selected ? Icons.check_circle : Icons.chevron_right,
                      color: ink,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget grid(List<Widget> items) => LayoutBuilder(
    builder: (_, box) => Wrap(
      spacing: 10,
      children: [
        for (final item in items)
          SizedBox(width: (box.maxWidth - 10) / 2, child: item),
      ],
    ),
  );
  Widget link(String id, VoidCallback tap) => TextButton(
    key: ValueKey(id),
    onPressed: tap,
    child: Text(
      t(id),
      textAlign: TextAlign.center,
      style: TextStyle(color: ink),
    ),
  );
  Widget page(
    String id,
    List<Widget> items, {
    int level = 1,
    String? hint,
    String action = 'next',
    VoidCallback? next,
    VoidCallback? save,
    String? identity,
  }) {
    final k = identity ?? id;
    return Scaffold(
      backgroundColor: dark ? const Color(0xff11241e) : _paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 490),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      NasijHeaderLogo(
                        width: 96,
                        darkColor: dark ? Colors.white : Colors.black,
                        greenColor: ink,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BackButton(
                            key: const ValueKey('back'),
                            color: ink,
                            onPressed: back,
                          ),
                          if (save != null) link('save', save),
                        ],
                      ),
                    ],
                  ),
                ),
                if (level > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 19, 4),
                    child: Row(
                      children: [
                        for (int i = 0; i < 5; i++)
                          Expanded(
                            child: AnimatedContainer(
                              duration: speed,
                              margin: const EdgeInsetsDirectional.only(end: 5),
                              height: 4,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: i < level
                                    ? ink
                                    : ink.withValues(alpha: .12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey('screen-$k'),
                    padding: const EdgeInsets.fromLTRB(24, 29, 24, 16),
                    child: TweenAnimationBuilder<double>(
                      duration: speed,
                      tween: Tween(begin: 0, end: 1),
                      curve: Curves.easeOut,
                      builder: (_, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - v)),
                          child: child,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            t(id),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 25,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          if (hint != null) ...[
                            const SizedBox(height: 9),
                            Text(
                              t(hint),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: ink.withValues(alpha: .77),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          ...items,
                        ],
                      ),
                    ),
                  ),
                ),
                if (next != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 26),
                    child: FilledButton(
                      key: const ValueKey('continue'),
                      onPressed: next,
                      style: FilledButton.styleFrom(
                        backgroundColor: _ink,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(58),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(19),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 24),
                          Expanded(
                            child: Text(
                              t(action),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
