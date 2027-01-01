import 'dart:async';

import 'package:flutter/material.dart';

/// Shows a Material dialog and only completes **after** the dialog's exit
/// animation has fully finished and the route is being disposed.
///
/// `showDialog` completes as soon as `pop` is called, while the dialog is
/// still animating out and still depends on inherited widgets (Theme,
/// MediaQuery, Provider). Mutating root state (e.g. logout swapping the whole
/// home widget) or notifying providers in that window — especially while the
/// Android keyboard is closing and the viewport is resizing — can trigger
/// `'_dependents.isEmpty': is not true` or
/// `Tried to build dirty widget in the wrong build scope`.
///
/// Waiting for the route to be dismissed before continuing avoids both.
Future<T?> showSafeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();

  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<T>(
    context: context,
    builder: builder,
    barrierColor: Colors.black54,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
  );

  final result = await navigator.push<T>(route);
  FocusManager.instance.primaryFocus?.unfocus();
  await waitUntilRouteDismissed(route);
  return result;
}

/// Completes once [route]'s exit transition has finished (or immediately if it
/// is already dismissed). Use before changing root/auth state after a pop.
Future<void> waitUntilRouteDismissed(ModalRoute<dynamic> route) async {
  final animation = route.animation;
  if (animation != null && animation.status != AnimationStatus.dismissed) {
    final completer = Completer<void>();
    void listener(AnimationStatus status) {
      if (status == AnimationStatus.dismissed && !completer.isCompleted) {
        completer.complete();
      }
    }

    animation.addStatusListener(listener);
    try {
      // Safety net: never block the caller if the route is removed abruptly.
      await completer.future.timeout(
        const Duration(milliseconds: 600),
        onTimeout: () {},
      );
    } finally {
      try {
        animation.removeStatusListener(listener);
      } catch (_) {
        // Animation may already be disposed together with the route.
      }
    }
  }
  // Let the navigator finalize/dispose the route before continuing.
  await Future<void>.delayed(Duration.zero);
}
