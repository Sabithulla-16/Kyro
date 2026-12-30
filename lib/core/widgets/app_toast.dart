import 'package:flutter/material.dart';

/// Displays a transient SnackBar toast that always auto-hides after 2.5 seconds
/// and replaces any currently visible toast so notifications never stack up.
void showAppToast(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration duration = const Duration(milliseconds: 2500),
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), duration: duration, action: action),
  );
}
