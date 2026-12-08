import 'package:flutter/material.dart';

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// One body measurement shown in the "Your fit profile" grid.
@immutable
class Measurement {
  const Measurement({
    required this.label,
    required this.value,
    this.unit = 'cm',
  });

  /// Already upper-cased, e.g. `HEIGHT`.
  final String label;
  final int value;
  final String unit;

  String get displayValue => '$value $unit';
}

/// The user's saved fit profile.
@immutable
class FitProfile {
  const FitProfile({
    required this.measurements,
    required this.updatedLabel,
    this.isComplete = true,
  });

  final List<Measurement> measurements;

  /// e.g. `Updated 2 days ago`.
  final String updatedLabel;
  final bool isComplete;

  String get summaryLabel =>
      '${measurements.length} measurements saved · $updatedLabel';
}

/// One card in "Saved inspiration".
@immutable
class MoodBoard {
  const MoodBoard({
    required this.index,
    required this.title,
    required this.tags,
    required this.primarySwatch,
    required this.secondarySwatch,
  });

  final int index;
  final String title;

  /// e.g. `Relaxed · Natural`.
  final String tags;
  final Color primarySwatch;
  final Color secondarySwatch;

  String get label => 'MOOD / ${_twoDigits(index)}';
}

/// Everything the profile page displays.
@immutable
class ProfileData {
  const ProfileData({
    required this.fullName,
    required this.customerSinceYear,
    required this.designsCount,
    required this.requestsCount,
    required this.savedCount,
    required this.email,
    required this.phone,
    required this.location,
    required this.fitProfile,
    required this.moods,
    required this.defaultAddress,
    required this.languageName,
    required this.appearanceName,
    this.avatar,
  });

  final String fullName;
  final int customerSinceYear;
  final int designsCount;
  final int requestsCount;
  final int savedCount;
  final String email;
  final String phone;
  final String location;
  final FitProfile fitProfile;
  final List<MoodBoard> moods;
  final String defaultAddress;
  final String languageName;
  final String appearanceName;

  /// e.g. `AssetImage('assets/images/mariam.png')`. Initials are shown if null.
  final ImageProvider? avatar;

  String get customerSinceLabel => 'Customer since $customerSinceYear';
  String get designsLabel => _twoDigits(designsCount);
  String get requestsLabel => _twoDigits(requestsCount);
  String get savedLabel => _twoDigits(savedCount);

  String get initials => fullName
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0])
      .join()
      .toUpperCase();

  /// Demo data copied from the Figma frame.
  static const ProfileData sample = ProfileData(
    fullName: 'Mariam Hassan',
    customerSinceYear: 2026,
    designsCount: 4,
    requestsCount: 2,
    savedCount: 8,
    email: 'mariam.h@email.com',
    phone: '+20 101 234 5678',
    location: 'Cairo, Egypt',
    fitProfile: FitProfile(
      updatedLabel: 'Updated 2 days ago',
      measurements: [
        Measurement(label: 'HEIGHT', value: 168),
        Measurement(label: 'CHEST', value: 88),
        Measurement(label: 'WAIST', value: 70),
        Measurement(label: 'HIPS', value: 96),
        Measurement(label: 'SHOULDER', value: 39),
        Measurement(label: 'SLEEVE', value: 58),
      ],
    ),
    moods: [
      MoodBoard(
        index: 1,
        title: 'Olive linen set',
        tags: 'Relaxed · Natural',
        primarySwatch: Color(0xFF1B4D3E),
        secondarySwatch: Color(0xFFDCD2BD),
      ),
      MoodBoard(
        index: 2,
        title: 'Soft tailoring',
        tags: 'Clean · Structured',
        primarySwatch: Color(0xFF808661),
        secondarySwatch: Color(0xFFF2EBD5),
      ),
    ],
    defaultAddress: 'Cairo, Egypt',
    languageName: 'English',
    appearanceName: 'Light theme',
  );
}
