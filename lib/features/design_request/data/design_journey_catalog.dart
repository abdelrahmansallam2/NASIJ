import 'package:nasij/features/design_request/models/design_request_draft.dart';

/// Static first-party options confirmed by the NASIJ Visual Journeys prototype.
/// Display strings remain in localization/UI code, never in draft state.
abstract final class DesignJourneyCatalog {
  static const garments = <GarmentType>[
    GarmentType.blazer,
    GarmentType.dress,
    GarmentType.shirt,
  ];

  static const styles = <StyleOption>[
    StyleOption.classic,
    StyleOption.variant1,
    StyleOption.variant2,
    StyleOption.variant3,
    StyleOption.variant4,
    StyleOption.variant5,
  ];

  static const colors = <PaletteColor>[
    PaletteColor.olive,
    PaletteColor.sand,
    PaletteColor.rose,
    PaletteColor.midnight,
    PaletteColor.ivory,
    PaletteColor.sage,
  ];

  static const fabricFeels = <FabricFeel>[
    FabricFeel.breathable,
    FabricFeel.soft,
    FabricFeel.warm,
    FabricFeel.structured,
  ];

  static const materials = <SpecificMaterial>[
    SpecificMaterial.linen,
    SpecificMaterial.cotton,
    SpecificMaterial.wool,
    SpecificMaterial.silk,
  ];

  static const globalSizes = <GlobalSize>[
    GlobalSize.xs,
    GlobalSize.s,
    GlobalSize.m,
    GlobalSize.l,
    GlobalSize.xl,
    GlobalSize.xxl,
  ];

  static const fits = <FitPreference>[
    FitPreference.fitted,
    FitPreference.regular,
    FitPreference.relaxed,
    FitPreference.oversized,
  ];

  /// `null` means Figma does not establish a requirement list for that garment.
  static List<MeasurementField>? guidedMeasurementsFor(GarmentType garment) =>
      switch (garment) {
        GarmentType.blazer => const [
          MeasurementField.chest,
          MeasurementField.waist,
          MeasurementField.shoulder,
          MeasurementField.arm,
        ],
        GarmentType.dress => const [
          MeasurementField.chest,
          MeasurementField.waist,
          MeasurementField.shoulder,
          MeasurementField.arm,
          MeasurementField.hips,
          MeasurementField.height,
        ],
        GarmentType.shirt => null,
      };
}
