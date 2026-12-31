import 'package:flutter/material.dart';

/// Lets code outside the widget tree (such as the stores) show a message.
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showAppMessage(String text, {SnackBarAction? action}) {
  final messenger = messengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        action: action,
        persist: false,
      ),
    );
}

/// Runs a save without blocking the UI, and tells the user if it fails.
Future<void> saveInBackground(
  Future<void> Function() save, {
  required String failureMessage,
}) async {
  try {
    await save();
  } catch (e) {
    debugPrint('$failureMessage ($e)');
    showAppMessage(failureMessage);
  }
}
