import 'package:flutter/material.dart';

Widget BuildPositionButton({
  required bool state,
  required Function() onPressed,
  required IconData defaultIcon,
  required double right,
  required double bottom,
}) {
  return Positioned(
    right: right,
    bottom: bottom,
    child: FloatingActionButton(
      backgroundColor: Colors.black,
      onPressed: onPressed,
      child: Icon(state ? Icons.close : defaultIcon, color: Colors.white),
    ),
  );
}
