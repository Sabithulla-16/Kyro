import 'dart:async';

import 'package:flutter/material.dart';

Timer? _activeToastTimer;

/// Displays a transient SnackBar toast that ALWAYS auto-hides after [duration]
/// (even when an [action] button is attached, overriding Flutter's sticky
/// action-snackbar behavior) and replaces any currently visible toast.
void showAppToast(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration duration = const Duration(milliseconds: 2500),
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  _activeToastTimer?.cancel();
  messenger.hideCurrentSnackBar();
  final controller = messenger.showSnackBar(
    SnackBar(content: Text(message), duration: duration, action: action),
  );
  _activeToastTimer = Timer(duration, () {
    controller.close();
  });
}
