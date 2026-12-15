import 'package:flutter/material.dart';
import 'package:nasij/features/customer_home/data/customer_home_static_data.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';
import '../controllers/design_journey_controller.dart';
import '../data/design_journey_catalog.dart';
import '../models/design_request_draft.dart';
import '../navigation/design_request_feature_contracts.dart';
import '../navigation/journey_step.dart';
import '../widgets/labels.dart';

part '../widgets/atelier.dart';
part '../widgets/frame.dart';
part '../widgets/motion.dart';
part 'opening.dart';
part 'tools.dart';
part 'review.dart';
part 'discovery.dart';
part 'studio.dart';
part 'brief.dart';
part 'measurements.dart';
part 'editors.dart';

typedef StepId = JourneyStep;
typedef Tool = DesignRequestFeature;

extension _Read<T> on DesignChoice<T> {
  T? get chosen => switch (this) {
    Selected<T>(:final value) => value,
    _ => null,
  };
}

class JourneyScope extends InheritedNotifier<DesignJourneyController> {
  const JourneyScope({
    super.key,
    required DesignJourneyController controller,
    required super.child,
  }) : super(notifier: controller);
  static DesignJourneyController? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<JourneyScope>()?.notifier;
  static bool open(BuildContext context, String designer) {
    final c = of(context);
    if (c == null || c.authSessionStore.currentSession?.role != 1) return false;
    final available = customerDesignerById(
      AppLocalizations.of(context)!,
      designer,
    ).openForRequests;
    c.startNewDesign(selectedDesignerId: available ? designer : null);
    if (!available) c.navigateTo(StepId.designers);
    Navigator.push(
      context,
      NasijPageRoute<void>(builder: (_) => JourneyScreen(controller: c)),
    );
    return true;
  }
}

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key, required this.controller});
  final DesignJourneyController controller;
  @override
  State<JourneyScreen> createState() => _Journey();
}

class _Journey extends State<JourneyScreen> with _Atelier<JourneyScreen> {
  DesignJourneyController get c => widget.controller;
  DesignRequestDraft get d => c.draft!;
  StepId get step => c.currentStep ?? d.currentStep;
  GarmentType get garment => d.garment.chosen ?? GarmentType.blazer;
  String get designer => d.selectedDesignerId ?? 'laila';
  bool get returningToBrief => switch (c.history.lastOrNull) {
    OwnedJourneyLocation(
      step: StepId.board || StepId.confirm || StepId.preferences,
    ) =>
      true,
    _ => false,
  };
  String get look => 'garments_${garment.name}';
  final likes = <int>{};
  void toggleLike(int i) => setState(() {
    if (!likes.add(i)) likes.remove(i);
  });
  void go(StepId id) {
    if (c.isFeatureOpen) return;
    c.navigateTo(id);
  }

  void exit() => Navigator.pop(context);
  @override
  void back() {
    if (d.lifecycle == DraftLifecycle.submitting) return;
    if (d.lifecycle == DraftLifecycle.submitted || !c.goBack()) exit();
  }

  Future<void> edit(
    Tool tool, {
    String? option,
    DesignRequestField? field,
  }) async {
    if (c.isFeatureOpen) return;
    Tool? pending;
    final req = c.beginFeature(tool, field: field);
    final result = await Navigator.push(
      context,
      NasijPageRoute<DesignFeatureOutcome>(
        builder: (_) => _Editor(
          request: req,
          option: option,
          switchTool: (target) {
            pending = target;
            Navigator.pop(context);
          },
        ),
      ),
    );
    if (!mounted || c.draft == null || !c.isFeatureOpen) return;
    if (result == null) {
      c.cancelFeature();
      if (pending != null) await edit(pending!);
      return;
    }
    c.completeFeature(result);
    if (req.origin == StepId.size) go(StepId.board);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (_, child) {
      if (c.draft == null) {
        return Scaffold(
          body: Center(child: BackButton(onPressed: exit)),
        );
      }

      return PopScope(
        canPop: c.history.isEmpty || d.lifecycle == DraftLifecycle.submitted,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) back();
        },
        child: ColoredBox(
          color: dark ? const Color(0xff11241e) : _paper,
          child: AnimatedSwitcher(
            duration: step == StepId.sent ? Duration.zero : ms(380),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, a) => AnimatedBuilder(
              animation: a,
              builder: (_, content) => IgnorePointer(
                ignoring: a.status == AnimationStatus.reverse,
                child: FadeTransition(opacity: a, child: content),
              ),
              child: child,
            ),
            child: KeyedSubtree(key: ValueKey(step), child: screen()),
          ),
        ),
      );
    },
  );
  Widget screen() => switch (step) {
    StepId.welcome ||
    StepId.begin ||
    StepId.capture ||
    StepId.camera ||
    StepId.library ||
    StepId.saved ||
    StepId.reference ||
    StepId.match ||
    StepId.occasion ||
    StepId.suggest ||
    StepId.idea ||
    StepId.write ||
    StepId.record ||
    StepId.listen ||
    StepId.designers => discovery(),
    StepId.pieces0 ||
    StepId.style0 ||
    StepId.preview ||
    StepId.studio ||
    StepId.fit1 ||
    StepId.size => studio(),
    _ => brief(),
  };
}
