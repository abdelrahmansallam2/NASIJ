import 'package:flutter/material.dart';

import '../profile_models.dart';
import '../profile_theme.dart';
import 'shared_widgets.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: NasijColors.surface,
        shape: StadiumBorder(side: BorderSide(color: NasijColors.sageBorder)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 9,
          vertical: 4,
        ),
        child: Text(label, style: NasijText.pillLabel),
      ),
    );
  }
}

class MeasurementTile extends StatelessWidget {
  const MeasurementTile({required this.measurement, super.key});

  final Measurement measurement;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: NasijColors.surface,
          borderRadius: NasijRadii.tile,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 6,
            vertical: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                measurement.label,
                textAlign: TextAlign.center,
                style: NasijText.microLabel,
              ),
              const SizedBox(height: 3),
              Text(
                measurement.displayValue,
                textAlign: TextAlign.center,
                style: NasijText.tileValue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three equal-width tiles per row; rows grow with the text size.
class MeasurementGrid extends StatelessWidget {
  const MeasurementGrid({required this.measurements, super.key});

  static const double _gap = 8;
  static const int _columns = 3;

  final List<Measurement> measurements;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            ((constraints.maxWidth - _gap * (_columns - 1)) / _columns)
                .floorToDouble();
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final measurement in measurements)
              SizedBox(
                width: tileWidth,
                child: MeasurementTile(measurement: measurement),
              ),
          ],
        );
      },
    );
  }
}

/// Sage-colored "Your fit profile" card.
class FitProfileCard extends StatelessWidget {
  const FitProfileCard({required this.fitProfile, super.key});

  final FitProfile fitProfile;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      color: NasijColors.sage,
      borderColor: null,
      hasShadow: false,
      padding: const EdgeInsetsDirectional.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Your fit profile', style: NasijText.cardTitle),
              ),
              if (fitProfile.isComplete) const StatusPill(label: 'COMPLETE'),
            ],
          ),
          const SizedBox(height: 4),
          Text(fitProfile.summaryLabel, style: NasijText.captionSmall),
          const SizedBox(height: 12),
          MeasurementGrid(measurements: fitProfile.measurements),
        ],
      ),
    );
  }
}
