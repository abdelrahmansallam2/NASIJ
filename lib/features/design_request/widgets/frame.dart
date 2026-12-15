part of '../screens/journey_screen.dart';

/// The source artboard is 393 by 852. System insets replace the reserved
/// status and gesture areas on devices. Short windows scroll instead of cropping.
extension _Frame on _Atelier {
  bool get rtl => Directionality.of(context) == TextDirection.rtl;
  Color get sage => dark ? const Color(0xff304e41) : const Color(0xffe6ebda);
  Color get muted => dark ? Colors.white70 : const Color(0xff646661);
  Duration ms(int n) => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : Duration(milliseconds: n);
  Widget pos(double x, double y, double w, double h, Widget child) =>
      PositionedDirectional(
        start: x,
        top: y,
        width: w,
        height: h,
        child: child,
      );
  Widget label(String s, [double font = 16, int weight = 600, Color? color]) =>
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          s,
          style: TextStyle(
            fontFamily: rtl ? 'Noto Sans Arabic' : 'Inter',
            fontSize: font,
            height: 1.22,
            fontVariations: [FontVariation.weight(weight.toDouble())],
            fontWeight: FontWeight.values[weight ~/ 100 - 1],
            color: color ?? ink,
          ),
        ),
      );
  Widget photo(String name, {double radius = 16, BoxFit fit = BoxFit.cover}) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/images/journey/$name.png',
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          excludeFromSemantics: true,
        ),
      );
  Widget touch(
    String key,
    VoidCallback tap,
    Widget child, {
    Color? fill,
    double r = 16,
  }) => Material(
    color: fill ?? Colors.transparent,
    borderRadius: BorderRadius.circular(r),
    clipBehavior: Clip.antiAlias,
    child: InkWell(key: ValueKey(key), onTap: tap, child: child),
  );
  Widget pill(
    String key,
    String text,
    VoidCallback tap, {
    bool selected = false,
    bool secondary = false,
    double r = 30,
    double font = 14,
  }) => touch(
    key,
    tap,
    Center(child: label(text, font, 600, selected ? Colors.white : ink)),
    fill: selected
        ? _ink
        : secondary
        ? sage
        : card,
    r: r,
  );
  Widget soft(String key, String text, VoidCallback tap, [double y = 681]) =>
      pos(
        24,
        y,
        345,
        48,
        pill(key, text, tap, r: 15, secondary: true, font: 15),
      );
  Widget line(
    String key,
    String title,
    String value,
    VoidCallback tap,
    double y, {
    double h = 45,
    double font = 13,
  }) => pos(
    24,
    y,
    345,
    h,
    touch(
      key,
      tap,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Flexible(
              flex: 5,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: label(title, font, 400, muted),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 6,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontSize: font + 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Icon(Icons.chevron_right, size: 18, color: ink),
          ],
        ),
      ),
      fill: card,
      r: h > 50 ? 16 : 12,
    ),
  );
  Widget choice(
    String id,
    String asset,
    double y,
    VoidCallback tap, {
    double h = 112,
    String? title,
    String? subtitle,
  }) => pos(
    24,
    y,
    345,
    h,
    touch(
      id,
      tap,
      Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            SizedBox(width: 82, child: photo(asset, radius: 14)),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(title ?? t(id), 15),
                  const SizedBox(height: 8),
                  Text(
                    subtitle ?? t('${id}Help'),
                    style: TextStyle(fontSize: 13, color: muted, height: 1.25),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: ink),
            const SizedBox(width: 13),
          ],
        ),
      ),
      fill: card,
    ),
  );
  Widget frame(
    String key,
    List<Widget> children, {
    String? title,
    String? hint,
    int progress = 0,
    Widget? trailing,
    String? action,
    VoidCallback? next,
    bool hideBack = false,
  }) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: dark ? const Color(0xff11241e) : _paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, box) {
            final width = box.maxWidth.clamp(0.0, 480.0);
            final scale = width / 393;
            final top = (padding.top / scale).clamp(0.0, 44.0);
            final bottom = (padding.bottom / scale).clamp(0.0, 34.0);
            return Center(
              child: SingleChildScrollView(
                key: ValueKey('screen-$key'),
                child: SizedBox(
                  width: width,
                  height: (852 - top - bottom) * scale,
                  child: FittedBox(
                    child: SizedBox(
                      width: 393,
                      height: 852 - top - bottom,
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            top: -top,
                            left: 0,
                            width: 393,
                            height: 852,
                            child: Stack(
                              children: [
                                if (!hideBack)
                                  pos(
                                    8,
                                    44,
                                    44,
                                    46,
                                    touch(
                                      'back',
                                      back,
                                      Icon(
                                        Icons.chevron_left_rounded,
                                        color: ink,
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                pos(
                                  148.5,
                                  55,
                                  96,
                                  25,
                                  NasijHeaderLogo(
                                    width: 96,
                                    darkColor: dark
                                        ? Colors.white
                                        : Colors.black,
                                    greenColor: ink,
                                  ),
                                ),
                                if (trailing != null)
                                  pos(287, 46, 82, 42, trailing),
                                if (progress > 0)
                                  for (int j = 0; j < 5; j++)
                                    pos(
                                      24 + j * 70,
                                      102,
                                      65,
                                      4,
                                      AnimatedContainer(
                                        duration: ms(380),
                                        decoration: BoxDecoration(
                                          color: j < progress
                                              ? ink
                                              : ink.withValues(alpha: .12),
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                    ),
                                if (title != null)
                                  pos(14, 134, 365, 30, label(title, 25, 700)),
                                if (hint != null)
                                  pos(
                                    14,
                                    174,
                                    365,
                                    17,
                                    label(hint, 13, 400, muted),
                                  ),
                                ...children,
                                if (next != null)
                                  pos(
                                    24,
                                    751,
                                    345,
                                    58,
                                    touch(
                                      'continue',
                                      next,
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: label(
                                              action ?? t('next'),
                                              16,
                                              600,
                                              Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                                      fill: _ink,
                                      r: 19,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget halo(double x, double y, double w, double h) => pos(
    x,
    y,
    w,
    h,
    DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: dark
              ? [Colors.white12, Colors.transparent]
              : const [Color(0xffd9deac), Color(0x00d9deac)],
        ),
      ),
    ),
  );
  Widget shadow(double x, double y, double w, double h) => pos(
    x,
    y,
    w,
    h,
    Transform.scale(
      scaleY: .12,
      scaleX: 1,
      child: OverflowBox(
        maxHeight: w,
        minHeight: w,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0x6647471e), Color(0x0047471e)],
            ),
          ),
        ),
      ),
    ),
  );
  Widget pieceImage(String name, {Color? tint}) {
    final image = photo(name, radius: 0, fit: BoxFit.contain);
    return DecoratedBox(
      decoration: const BoxDecoration(),
      child: tint == null
          ? image
          : ColorFiltered(
              colorFilter: ColorFilter.mode(
                tint.withValues(alpha: .63),
                BlendMode.srcATop,
              ),
              child: image,
            ),
    );
  }

  Widget garmentStage(String name, {Color? tint}) => Stack(
    children: [
      halo(66, 196, 262, 244),
      shadow(92, 417, 209, 24),
      pos(
        89,
        201,
        215,
        217,
        AnimatedSwitcher(
          duration: ms(420),
          child: KeyedSubtree(
            key: ValueKey((name, tint)),
            child: pieceImage(name, tint: tint),
          ),
        ),
      ),
    ],
  );
  Widget tabs(void Function(Tool) onTap, {Tool? active}) => Stack(
    children: [
      for (final f in [Tool.color, Tool.fabric, Tool.details, Tool.extras])
        pos(
          24.0 + 87 * f.index,
          453,
          83,
          44,
          pill(
            f == active ? 'active-${f.name}' : f.name,
            t(f == Tool.color ? 'colors' : f.name),
            () => onTap(f),
            selected: active == f,
            font: 13,
          ),
        ),
    ],
  );
}
