import 'package:flutter/material.dart';

class CircularTimerTurnCombat extends StatelessWidget {
  final dynamic timeRemaining;
  final bool isCurrentPlayer;
  final String activePlayerName;

  const CircularTimerTurnCombat({
    Key? key,
    required this.timeRemaining,
    required this.isCurrentPlayer,
    required this.activePlayerName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
        child: Text(
          '$timeRemaining',
          style: TextStyle(
            fontFamily: 'Papyrus',
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
