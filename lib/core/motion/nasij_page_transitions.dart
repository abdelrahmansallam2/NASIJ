import 'package:flutter/material.dart';
import 'nasij_motion.dart';

/// Shared route transition for onboarding, authentication, and Customer pages.
class NasijPageRoute<T> extends PageRouteBuilder<T> {
  NasijPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: NasijMotion.screen,
        reverseTransitionDuration: NasijMotion.screen,
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (NasijMotion.reduced(context)) {
            return FadeTransition(opacity: animation, child: child);
          }
          final slide = Tween<Offset>(
            begin: Offset(
              Directionality.of(context) == TextDirection.rtl ? -0.045 : 0.045,
              0,
            ),
            end: Offset.zero,
          ).chain(CurveTween(curve: NasijMotion.enter));
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: NasijMotion.enter,
            ),
            child: SlideTransition(
              position: animation.drive(slide),
              child: child,
            ),
          );
        },
      );
}

Future<T?> showNasijDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black.withValues(alpha: 0.32),
  transitionDuration: NasijMotion.element,
  pageBuilder: (context, animation, secondaryAnimation) =>
      SafeArea(child: Builder(builder: builder)),
  transitionBuilder: (context, animation, secondaryAnimation, child) {
    final eased = CurvedAnimation(parent: animation, curve: NasijMotion.enter);
    return FadeTransition(
      opacity: eased,
      child: NasijMotion.reduced(context)
          ? child
          : ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1).animate(eased),
              child: child,
            ),
    );
  },
);
