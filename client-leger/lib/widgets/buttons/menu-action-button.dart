import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class MenuActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const MenuActionButton({
    Key? key,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 60,
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.grey[700]!;
            }
            return Color.fromARGB(230, 255, 255, 255);
          }),
          shadowColor: WidgetStateProperty.all<Color>(Colors.black26),
          elevation: WidgetStateProperty.all<double>(4),
          padding: WidgetStateProperty.all<EdgeInsets>(
            EdgeInsets.symmetric(horizontal: 32),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            StadiumBorder(
              side: BorderSide(
                color: Color.fromARGB(128, 135, 125, 79),
                width: 2,
              ),
            ),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.PAPYRUS,
            color: Colors.grey[800],
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
