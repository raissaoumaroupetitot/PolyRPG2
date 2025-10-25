import 'package:flutter/material.dart';

class TurnAction extends StatefulWidget {
  final String actionText;
  final String imagePath;
  final VoidCallback? onTap;
  const TurnAction({
    super.key,
    required this.actionText,
    required this.imagePath,
    this.onTap,
  });

  @override
  State<TurnAction> createState() => _TurnActionState();
}

class _TurnActionState extends State<TurnAction> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          widget.actionText,
          style: TextStyle(
            color: Color.fromRGBO(255, 255, 255, 1),
            fontSize: 16,
            fontFamily: 'Papyrus',
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap:
              widget.onTap ??
              () {
                print("Tap sur ${widget.actionText}");
              },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Image.asset(
              widget.imagePath,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}
