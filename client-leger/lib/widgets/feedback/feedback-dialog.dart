import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class FeedbackDialog extends StatelessWidget {
  final String textMessage;
  const FeedbackDialog({super.key, required this.textMessage});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              textMessage,
              style: TextStyle(
                fontFamily: FontFamily.PAPYRUS,
                color: Colors.white,
                fontSize: 18,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text(
                "Fermer",
                style: TextStyle(
                  fontFamily: FontFamily.PAPYRUS,
                  color: Colors.pinkAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
