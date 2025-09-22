import 'package:flutter/material.dart';
import 'package:client_leger/widgets/feedback/feedback-dialog.dart';

class FeedbackService {
  static void show(BuildContext context, String message, {int duration = 2}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: FeedbackDialog(textMessage: message),
            ),
          ),
        );
      },
    );

    Future.delayed(Duration(seconds: duration), () {
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }
}
