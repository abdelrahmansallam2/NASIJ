import 'package:flutter/material.dart';
import 'package:nasij/l10n/app_localizations.dart';

/// Style buckets used by the designer directory filters.
enum DesignerStyle { womenswear, menswear, contemporary, customWear }

extension DesignerStyleLabels on DesignerStyle {
  String label(AppLocalizations l10n) {
    return switch (this) {
      DesignerStyle.womenswear => l10n.customerHomeWomenswear,
      DesignerStyle.menswear => l10n.customerHomeMenswear,
      DesignerStyle.contemporary => l10n.customerHomeContemporary,
      DesignerStyle.customWear => l10n.customerHomeCustomWear,
    };
  }
}

/// Style buckets used by the inspiration gallery filters.
enum InspirationStyle { womenswear, menswear, contemporary, tailoring }

extension InspirationStyleLabels on InspirationStyle {
  String label(AppLocalizations l10n) {
    return switch (this) {
      InspirationStyle.womenswear => l10n.customerHomeWomenswear,
      InspirationStyle.menswear => l10n.customerHomeMenswear,
      InspirationStyle.contemporary => l10n.customerHomeContemporary,
      InspirationStyle.tailoring => l10n.customerHomeTailoring,
    };
  }
}

/// A single portfolio image on the designer profile.
///
/// [fill] is used for full photography; cut-out garments keep their natural
/// proportions on the ivory card instead of being cropped.
class CustomerPortfolioPiece {
  const CustomerPortfolioPiece(this.image, {this.fill = false});

  final String image;
  final bool fill;
}

class CustomerDesignerReview {
  const CustomerDesignerReview({
    required this.author,
    required this.avatar,
    required this.rating,
    required this.quote,
    this.verified = true,
  });

  final String author;
  final String avatar;
  final String rating;
  final String quote;
  final bool verified;
}

class CustomerDesigner {
  const CustomerDesigner({
    required this.id,
    required this.name,
    required this.specialty,
    required this.image,
    required this.coverImage,
    required this.rating,
    required this.reviews,
    required this.designs,
    required this.styles,
    required this.signatureStyles,
    required this.bio,
    required this.city,
    required this.portfolioImages,
    required this.featuredTitle,
    required this.featuredImage,
    required this.yearsExperience,
    required this.clients,
    required this.collections,
    required this.awards,
    required this.review,
    this.openForRequests = true,
  });

  final String id;
  final String name;
  final String specialty;
  final String image;
  final String coverImage;
  final String rating;
  final int reviews;
  final int designs;
  final Set<DesignerStyle> styles;
  final List<String> signatureStyles;
  final String bio;
  final String city;
  final List<CustomerPortfolioPiece> portfolioImages;
  final String featuredTitle;
  final String featuredImage;
  final int yearsExperience;
  final int clients;
  final int collections;
  final int awards;
  final CustomerDesignerReview review;
  final bool openForRequests;

  bool matchesStyle(DesignerStyle? style) {
    return style == null || styles.contains(style);
  }

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return name.toLowerCase().contains(normalized) ||
        specialty.toLowerCase().contains(normalized);
  }
}

class StyleExample {
  const StyleExample({required this.image, required this.label});

  final String image;
  final String label;
}

enum StyleCategoryId { shirts, dresses, jackets, abayas, trousers }

class StyleCategory {
  const StyleCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.designerStyle,
    required this.examples,
    required this.designerIds,
  });

  final StyleCategoryId id;
  final String name;
  final String image;
  final String description;
  final DesignerStyle designerStyle;
  final List<StyleExample> examples;
  final List<String> designerIds;
}

class InspirationItem {
  const InspirationItem({
    required this.id,
    required this.title,
    required this.image,
    required this.designerId,
    required this.styles,
    this.alignment = Alignment.center,
  });

  final String id;
  final String title;
  final String image;
  final String designerId;
  final Set<InspirationStyle> styles;
  final Alignment alignment;
}

/// All customer-home display data is local and static. Nothing in this file
/// performs network access.
List<CustomerDesigner> customerDesigners(AppLocalizations l10n) => [
  CustomerDesigner(
    id: 'laila',
    name: l10n.customerHomeDesignerLaila,
    specialty: l10n.customerHomeDesignerLailaSpecialty,
    image: 'assets/images/customer/designer/avatar.png',
    coverImage: 'assets/images/customer/designer/cover.png',
    rating: '4.9',
    reviews: 128,
    designs: 36,
    styles: const {
      DesignerStyle.womenswear,
      DesignerStyle.contemporary,
      DesignerStyle.customWear,
    },
    signatureStyles: [
      l10n.customerHomeContemporary,
      l10n.customerHomeSignatureMinimal,
      l10n.customerHomeSignatureElegant,
    ],
    bio: l10n.customerHomeDesignerLailaBio,
    city: l10n.customerHomeCityDubai,
    portfolioImages: const [
      CustomerPortfolioPiece(
        'assets/images/customer/designer/portfolio_abaya.png',
      ),
      CustomerPortfolioPiece(
        'assets/images/customer/designer/portfolio_flatlay.png',
        fill: true,
      ),
      CustomerPortfolioPiece(
        'assets/images/customer/designer/portfolio_shirt.png',
      ),
      CustomerPortfolioPiece('assets/images/customer/hero_linen.png'),
    ],
    featuredTitle: l10n.customerHomeDesignerFeaturedBlazer,
    featuredImage: 'assets/images/customer/designer/featured_blazer.png',
    yearsExperience: 3,
    clients: 112,
    collections: 24,
    awards: 4,
    review: CustomerDesignerReview(
      author: l10n.customerHomeDesignerReviewerNour,
      avatar: 'assets/images/customer/designer/review_avatar.png',
      rating: '5.0',
      quote: l10n.customerHomeDesignerReviewQuote(
        l10n.customerHomeDesignerLaila,
      ),
    ),
  ),
  CustomerDesigner(
    id: 'omar',
    name: l10n.customerHomeDesignerOmar,
    specialty: l10n.customerHomeDesignerOmarSpecialty,
    image: 'assets/images/customer/omar_portrait.png',
    coverImage: 'assets/images/customer/category_jackets.png',
    rating: '4.8',
    reviews: 164,
    designs: 52,
    styles: const {DesignerStyle.menswear, DesignerStyle.contemporary},
    signatureStyles: [
      l10n.customerHomeTailoring,
      l10n.customerHomeContemporary,
      l10n.customerHomeSignatureMinimal,
    ],
    bio: l10n.customerHomeDesignerOmarBio,
    city: l10n.customerHomeCityAmman,
    portfolioImages: const [
      CustomerPortfolioPiece('assets/images/customer/hero_trousers.png'),
      CustomerPortfolioPiece('assets/images/customer/category_shirts.png'),
      CustomerPortfolioPiece(
        'assets/images/customer/omar_portrait.png',
        fill: true,
      ),
      CustomerPortfolioPiece('assets/images/customer/category_jackets.png'),
    ],
    featuredTitle: l10n.customerHomeDesignerFeaturedTrousers,
    featuredImage: 'assets/images/customer/hero_trousers.png',
    yearsExperience: 8,
    clients: 204,
    collections: 31,
    awards: 6,
    review: CustomerDesignerReview(
      author: l10n.customerHomeDesignerReviewerSara,
      avatar: 'assets/images/customer/omar_portrait.png',
      rating: '5.0',
      quote: l10n.customerHomeDesignerReviewQuote(
        l10n.customerHomeDesignerOmar,
      ),
    ),
  ),
  CustomerDesigner(
    id: 'nour',
    name: l10n.customerHomeDesignerNour,
    specialty: l10n.customerHomeDesignerNourSpecialty,
    image: 'assets/images/customer/nour_portrait.png',
    coverImage: 'assets/images/customer/editorial_olive_fixed.png',
    rating: '5.0',
    reviews: 97,
    designs: 28,
    styles: const {DesignerStyle.womenswear, DesignerStyle.contemporary},
    signatureStyles: [
      l10n.customerHomeSignatureEvening,
      l10n.customerHomeSignatureElegant,
      l10n.customerHomeSignatureSculptural,
    ],
    bio: l10n.customerHomeDesignerNourBio,
    city: l10n.customerHomeCityRiyadh,
    portfolioImages: const [
      CustomerPortfolioPiece('assets/images/customer/category_dresses.png'),
      CustomerPortfolioPiece(
        'assets/images/customer/editorial_olive.png',
        fill: true,
      ),
      CustomerPortfolioPiece(
        'assets/images/customer/nour_portrait.png',
        fill: true,
      ),
      CustomerPortfolioPiece('assets/images/customer/hero_linen.png'),
    ],
    featuredTitle: l10n.customerHomeDesignerFeaturedEvening,
    featuredImage: 'assets/images/customer/category_dresses.png',
    yearsExperience: 6,
    clients: 148,
    collections: 19,
    awards: 3,
    review: CustomerDesignerReview(
      author: l10n.customerHomeDesignerReviewerHala,
      avatar: 'assets/images/customer/nour_portrait.png',
      rating: '5.0',
      quote: l10n.customerHomeDesignerReviewQuote(
        l10n.customerHomeDesignerNour,
      ),
    ),
    openForRequests: false,
  ),
];

CustomerDesigner customerDesignerById(AppLocalizations l10n, String id) {
  return customerDesigners(l10n).firstWhere((designer) => designer.id == id);
}

List<StyleCategory> customerStyleCategories(AppLocalizations l10n) => [
  StyleCategory(
    id: StyleCategoryId.shirts,
    name: l10n.customerHomeCategoryShirts,
    image: 'assets/images/customer/category_shirts.png',
    description: l10n.customerHomeCategoryDescriptionShirts,
    designerStyle: DesignerStyle.menswear,
    examples: [
      StyleExample(
        image: 'assets/images/customer/category_shirts.png',
        label: l10n.customerHomeStyleExampleShirts,
      ),
      StyleExample(
        image: 'assets/images/customer/hero_linen.png',
        label: l10n.customerHomeStyleExampleLinen,
      ),
    ],
    designerIds: const ['omar', 'laila'],
  ),
  StyleCategory(
    id: StyleCategoryId.dresses,
    name: l10n.customerHomeCategoryDresses,
    image: 'assets/images/customer/category_dresses.png',
    description: l10n.customerHomeCategoryDescriptionDresses,
    designerStyle: DesignerStyle.womenswear,
    examples: [
      StyleExample(
        image: 'assets/images/customer/category_dresses.png',
        label: l10n.customerHomeStyleExampleDresses,
      ),
      StyleExample(
        image: 'assets/images/customer/editorial_olive_fixed.png',
        label: l10n.customerHomeEditorialOliveTitle,
      ),
    ],
    designerIds: const ['laila', 'nour'],
  ),
  StyleCategory(
    id: StyleCategoryId.jackets,
    name: l10n.customerHomeCategoryJackets,
    image: 'assets/images/customer/category_jackets.png',
    description: l10n.customerHomeCategoryDescriptionJackets,
    designerStyle: DesignerStyle.contemporary,
    examples: [
      StyleExample(
        image: 'assets/images/customer/category_jackets.png',
        label: l10n.customerHomeStyleExampleJackets,
      ),
    ],
    designerIds: const ['omar', 'laila'],
  ),
  StyleCategory(
    id: StyleCategoryId.abayas,
    name: l10n.customerHomeCategoryAbayas,
    image: 'assets/images/customer/category_abayas.png',
    description: l10n.customerHomeCategoryDescriptionAbayas,
    designerStyle: DesignerStyle.customWear,
    examples: [
      StyleExample(
        image: 'assets/images/customer/category_abayas.png',
        label: l10n.customerHomeStyleExampleAbayas,
      ),
    ],
    designerIds: const ['laila', 'nour'],
  ),
  StyleCategory(
    id: StyleCategoryId.trousers,
    name: l10n.customerHomeCategoryTrousers,
    image: 'assets/images/customer/category_trousers.png',
    description: l10n.customerHomeCategoryDescriptionTrousers,
    designerStyle: DesignerStyle.menswear,
    examples: [
      StyleExample(
        image: 'assets/images/customer/category_trousers.png',
        label: l10n.customerHomeStyleExampleTrousers,
      ),
      StyleExample(
        image: 'assets/images/customer/hero_trousers.png',
        label: l10n.customerHomeStyleExampleWideLeg,
      ),
    ],
    designerIds: const ['omar', 'laila'],
  ),
];

StyleCategory styleCategoryById(AppLocalizations l10n, StyleCategoryId id) {
  return customerStyleCategories(
    l10n,
  ).firstWhere((category) => category.id == id);
}

List<InspirationItem> customerInspirationItems(AppLocalizations l10n) => [
  InspirationItem(
    id: 'olive',
    title: l10n.customerHomeEditorialOliveTitle,
    image: 'assets/images/customer/editorial_olive_fixed.png',
    designerId: 'laila',
    styles: const {InspirationStyle.womenswear, InspirationStyle.contemporary},
  ),
  InspirationItem(
    id: 'tailoring',
    title: l10n.customerHomeEditorialTailoringTitle,
    image: 'assets/images/customer/omar_portrait.png',
    designerId: 'omar',
    styles: const {InspirationStyle.menswear, InspirationStyle.tailoring},
    alignment: Alignment.topCenter,
  ),
  InspirationItem(
    id: 'linen',
    title: l10n.customerHomeEditorialLinenTitle,
    image: 'assets/images/customer/hero_linen.png',
    designerId: 'laila',
    styles: const {InspirationStyle.womenswear, InspirationStyle.contemporary},
    alignment: Alignment.topCenter,
  ),
  InspirationItem(
    id: 'structure',
    title: l10n.customerHomeEditorialStructureTitle,
    image: 'assets/images/customer/hero_trousers.png',
    designerId: 'omar',
    styles: const {InspirationStyle.menswear, InspirationStyle.tailoring},
    alignment: Alignment.topCenter,
  ),
  InspirationItem(
    id: 'evening',
    title: l10n.customerHomeEditorialEveningTitle,
    image: 'assets/images/customer/nour_portrait.png',
    designerId: 'nour',
    styles: const {InspirationStyle.womenswear, InspirationStyle.contemporary},
    alignment: Alignment.center,
  ),
];

InspirationItem inspirationById(AppLocalizations l10n, String id) {
  return customerInspirationItems(l10n).firstWhere((item) => item.id == id);
}

/// The editorial rail on the home screen shows the first two stories.
List<InspirationItem> customerHomeFeaturedInspiration(AppLocalizations l10n) {
  return customerInspirationItems(l10n).take(2).toList(growable: false);
}

/// Locally toggled inspiration favourites. A [ValueNotifier] keeps every
/// destination screen in sync without adding a state-management package.
final ValueNotifier<Set<String>> customerSavedInspirationNotifier =
    ValueNotifier<Set<String>>(<String>{});

bool isInspirationSaved(String id) =>
    customerSavedInspirationNotifier.value.contains(id);

void toggleInspirationSaved(String id) {
  final next = Set<String>.of(customerSavedInspirationNotifier.value);
  if (!next.remove(id)) {
    next.add(id);
  }
  customerSavedInspirationNotifier.value = next;
}

/// Shared customer-home palette constants used by the new destination screens.
const customerBackgroundColor = Color(0xFFF7F5F0);
const customerGreenColor = Color(0xFF164B3F);
const customerInkColor = Color(0xFF1F1F1C);
const customerSecondaryTextColor = Color(0xFF6B6B62);
const customerCardColor = Color(0xFFFFFFFF);
const customerLineColor = Color(0xFFE4DFD5);
const customerSoftColor = Color(0xFFEDE8DE);
const customerStarColor = Color(0xFFB98A3C);
