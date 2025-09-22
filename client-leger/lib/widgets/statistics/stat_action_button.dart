import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class StatActionButton extends StatelessWidget {
  final String buttonText;
  final void Function() onPressed;

  final double buttonWidth = 40;
  final double buttonHeight = 13.0;
  final double fontSize = 13.0;

  const StatActionButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(
          const Color.fromARGB(255, 255, 249, 144),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        minimumSize: WidgetStateProperty.all(Size(buttonWidth, buttonHeight)),
        // maximumSize: WidgetStateProperty.all(Size(buttonWidth, buttonHeight)),
        side: WidgetStateProperty.resolveWith<BorderSide?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.pressed)) {
            return const BorderSide(color: Colors.blue, width: 2);
          }
          return null;
        }),
      ),
      onPressed: () {
        onPressed();
      },
      child: Text(
        buttonText,
        style: TextStyle(
          fontFamily: FontFamily.PAPYRUS,
          fontWeight: FontWeight.bold,
          color: Colors.black,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
