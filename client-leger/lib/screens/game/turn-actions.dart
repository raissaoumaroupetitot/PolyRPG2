import 'package:client_leger/screens/game/turn-action.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:flutter/material.dart';

class TurnActions extends StatefulWidget {
  final GameRoomService gameRoomService;
  const TurnActions({super.key, required this.gameRoomService});

  @override
  State<TurnActions> createState() => _TurnActionsState();
}

class _TurnActionsState extends State<TurnActions> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TurnAction(
          actionText: 'Porte',
          imagePath: 'assets/images/icones/door-button.jpg',
        ),
        const SizedBox(width: 10),
        TurnAction(
          actionText: 'Attaquer',
          imagePath: 'assets/images/icones/action.png',
        ),
        const SizedBox(width: 10),
        TurnAction(
          actionText: 'Fin de tour',
          imagePath: 'assets/images/icones/next-turn.png',
          onTap: () => widget.gameRoomService.emitFinishTurn(),
        ),
      ],
    );
  }
}
