import 'package:flutter/material.dart';

class AppFeedback {
  const AppFeedback._();

  static void showNotice(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 1600),
  }) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
        ),
      );
  }
}