import 'dart:async';

import 'package:client_leger/screens/game/turn-action.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:flutter/material.dart';

class TurnActions extends StatefulWidget {
  final GameRoomService gameRoomService;
  final int? timeRemainingBeforeTurn;
  const TurnActions({
    super.key,
    required this.gameRoomService,
    this.timeRemainingBeforeTurn,
  });

  @override
  State<TurnActions> createState() => _TurnActionsState();
}

class _TurnActionsState extends State<TurnActions> {
  StreamSubscription? _isActivePlayerSub;
  bool isPlayerActive = false;

  void _bindToGameRoomService() {
    _isActivePlayerSub = widget.gameRoomService.isActivePlayer$.listen((
      isActivePlayer,
    ) {
      if (mounted)
        setState(() {
          isPlayerActive = isActivePlayer;
        });
    });
  }

  @override
  void initState() {
    super.initState();
    _bindToGameRoomService();
  }

  @override
  void dispose() {
    _isActivePlayerSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabledBecauseOfPopup =
        (widget.timeRemainingBeforeTurn != null &&
        widget.timeRemainingBeforeTurn! > 0);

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
          enabled: isPlayerActive && !isDisabledBecauseOfPopup,
          imagePath: 'assets/images/icones/next-turn.png',
          onTap: () =>
              isPlayerActive ? widget.gameRoomService.emitFinishTurn() : null,
        ),
      ],
    );
  }
}
