import 'package:flutter/material.dart';

class CircularTimerTurn extends StatelessWidget {
  final int timeRemaining;
  final bool isCurrentPlayer;
  final String activePlayerName;
  
  const CircularTimerTurn({
    Key? key,
    required this.timeRemaining,
    required this.isCurrentPlayer,
    required this.activePlayerName,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.1),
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