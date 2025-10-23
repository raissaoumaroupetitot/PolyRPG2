import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class StatActionButton extends StatelessWidget {
  final String buttonText;
  final void Function() onPressed;

  final double buttonWidth = 40;
  final double buttonHeight = 13.0;
  final double fontSize;
  final double? minWidth;
  final double? minHeight;
  final bool selected;

  const StatActionButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.minWidth,
    this.minHeight,
    this.selected = true,
    this.fontSize = 13.0,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(
          selected ? const Color.fromARGB(255, 255, 249, 144) : Colors.grey,
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        minimumSize: WidgetStateProperty.all(
          Size(minWidth ?? buttonWidth, minHeight ?? buttonHeight),
        ),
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
          color: selected ? Colors.black : Colors.white,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
