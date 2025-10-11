import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';

class MenuActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const MenuActionButton({
    Key? key,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 60,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          decoration: kButtonDecoration,
          alignment: Alignment.center,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: FontFamily.PAPYRUS,
              color: Colors.black87,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
