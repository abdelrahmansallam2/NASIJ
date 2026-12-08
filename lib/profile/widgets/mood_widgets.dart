import 'package:flutter/material.dart';

import '../profile_models.dart';
import '../profile_theme.dart';
import 'shared_widgets.dart';

class MoodSwatch extends StatelessWidget {
  const MoodSwatch({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: NasijRadii.swatch),
    );
  }
}

/// The tinted box with "MOOD / 01" and the two color swatches.
class MoodPreview extends StatelessWidget {
  const MoodPreview({required this.mood, super.key});

  final MoodBoard mood;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: NasijColors.moodBoxBackground,
        borderRadius: NasijRadii.moodBox,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mood.label, style: NasijText.microLabel),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: MoodSwatch(color: mood.primarySwatch),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: MoodSwatch(color: mood.secondarySwatch),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MoodCard extends StatelessWidget {
  const MoodCard({required this.mood, super.key});

  final MoodBoard mood;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      padding: const EdgeInsetsDirectional.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoodPreview(mood: mood),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 6, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mood.title, style: NasijText.rowTitle),
                const SizedBox(height: 2),
                Text(mood.tags, style: NasijText.captionSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Side-by-side mood cards of equal width and height.
class MoodCardsRow extends StatelessWidget {
  const MoodCardsRow({required this.moods, super.key});

  final List<MoodBoard> moods;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < moods.length; i++) ...[
            if (i > 0) const SizedBox(width: NasijSpacing.cardGap),
            Expanded(child: MoodCard(mood: moods[i])),
          ],
        ],
      ),
    );
  }
}
