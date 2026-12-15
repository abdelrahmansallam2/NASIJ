import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:nasij/features/customer_home/screens/all_designers_screen.dart';
import 'package:nasij/features/customer_home/screens/designer_detail_screen.dart';
import 'package:nasij/features/customer_home/widgets/customer_page_shell.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/navigation/journey_step.dart';
import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

enum Destination {
  menu,
  about,
  portfolio,
  look,
  featured,
  reviews,
  projects,
  inbox,
  settings,
  notifications,
  designers,
}

void atelier(
  BuildContext context,
  Destination destination, {
  String designer = 'laila',
  int? index,
}) {
  Navigator.push(
    context,
    NasijPageRoute<void>(
      builder: (_) => destination == Destination.designers
          ? const AllDesignersScreen()
          : AtelierDestination(destination, designer, index),
    ),
  );
}

void returnHome(BuildContext context) {
  Navigator.of(context).popUntil((r) => r.isFirst);
}

class AtelierDestination extends StatelessWidget {
  const AtelierDestination(this.destination, this.id, this.index, {super.key});
  final Destination destination;
  final String id;
  final int? index;
  @override
  Widget build(BuildContext context) {
    final c = JourneyScope.of(context)!;
    final l = AppLocalizations.of(context)!;
    final d = customerDesignerById(l, id);
    void show(Destination dest, {int? index}) =>
        atelier(context, dest, designer: id, index: index);
    void profile() => Navigator.push(
      context,
      NasijPageRoute<void>(
        builder: (_) => DesignerDetailScreen(designerId: id),
      ),
    );
    void project({bool sizing = false, bool resume = false}) {
      if (c.authSessionStore.currentSession?.role != 1) return;
      if (resume) {
        c.resumeDraft();
      } else if (c.draft == null ||
          sizing && c.draft!.lifecycle == DraftLifecycle.submitted) {
        c.startNewDesign(selectedDesignerId: id);
      }
      if (sizing) {
        c.navigateTo(JourneyStep.size);
      } else if (c.draft!.lifecycle == DraftLifecycle.submitted &&
          c.currentStep != JourneyStep.track) {
        c.navigateTo(JourneyStep.track);
      }
      Navigator.push(
        context,
        NasijPageRoute<void>(builder: (_) => JourneyScreen(controller: c)),
      );
    }

    final titles = {
      Destination.menu: l.customerHomeMenu,
      Destination.about: d.name,
      Destination.portfolio: l.customerHomePortfolio,
      Destination.look: d.name,
      Destination.featured: d.featuredTitle,
      Destination.reviews: l.customerHomeReadReviews,
      Destination.projects: l.customerHomeNavProjects,
      Destination.inbox: l.customerHomeNavInbox,
      Destination.settings: l.customerHomeSettings,
      Destination.notifications: l.customerHomeNotifications,
    };
    Widget row(String title, VoidCallback tap, {String? subtitle}) => Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        title: Text(title, style: const TextStyle(color: customerInkColor)),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, style: const TextStyle(color: customerInkColor)),
        trailing: const Icon(Icons.chevron_right, color: customerInkColor),
        onTap: tap,
      ),
    );
    Widget target(Destination dest) => row(titles[dest]!, () => show(dest));
    Widget photo(String path) => ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: InteractiveViewer(
        child: Image.asset(path, height: 340, fit: BoxFit.contain),
      ),
    );
    final items = <Widget>[];
    switch (destination) {
      case Destination.menu:
        items.addAll([
          row(l.customerHomeNavHome, () {
            returnHome(context);
          }),
          target(Destination.about),
          target(Destination.portfolio),
          target(Destination.reviews),
          target(Destination.projects),
          target(Destination.inbox),
          target(Destination.settings),
        ]);
      case Destination.about:
        items.addAll([
          photo(d.image),
          Text(d.bio, style: customerBodyStyle()),
          target(Destination.portfolio),
          target(Destination.reviews),
        ]);
      case Destination.portfolio:
        items.add(
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (int i = 0; i < d.portfolioImages.length; i++)
                InkWell(
                  onTap: () => show(Destination.look, index: i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      d.portfolioImages[i].image,
                      fit: d.portfolioImages[i].fill
                          ? BoxFit.cover
                          : BoxFit.contain,
                    ),
                  ),
                ),
            ],
          ),
        );
      case Destination.look:
      case Destination.featured:
        items.addAll([
          photo(
            index == null ? d.featuredImage : d.portfolioImages[index!].image,
          ),
          target(Destination.portfolio),
        ]);
      case Destination.reviews:
        items.addAll([
          ListTile(
            leading: CircleAvatar(backgroundImage: AssetImage(d.review.avatar)),
            title: Text(
              '${d.review.author}  ★ ${d.review.rating}',
              style: customerBodyStyle(),
            ),
            subtitle: Text(d.review.quote, style: customerBodyStyle()),
          ),
          target(Destination.portfolio),
        ]);
      case Destination.projects:
      case Destination.settings:
      case Destination.inbox:
      case Destination.notifications:
        items.addAll([
          if (destination == Destination.inbox ||
              destination == Destination.notifications)
            row(
              d.name,
              profile,
              subtitle: d.openForRequests
                  ? l.customerHomeOpenForRequests
                  : d.specialty,
            ),
          if (c.savedDraft != null)
            row(l.jrResume, () => project(resume: true)),
          if (c.draft != null)
            row(
              c.draft?.lifecycle == DraftLifecycle.submitted
                  ? l.jrTrack
                  : l.jrReview,
              () => project(),
              subtitle: l.jrDemo,
            ),
          if (destination == Destination.projects ||
              destination == Destination.settings)
            row(l.jrSize, () => project(sizing: true)),
          if (destination != Destination.projects) target(Destination.projects),
          Text(l.jrSession, style: customerBodyStyle()),
        ]);
      case Destination.designers:
        break;
    }
    return CustomerPageShell(
      title: titles[destination] ?? d.name,
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          ...items,
          const SizedBox(height: 22),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: customerGreenColor,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () => JourneyScope.open(context, id),
            child: Text(l.customerHomeStartADesign),
          ),
        ],
      ),
    );
  }
}
