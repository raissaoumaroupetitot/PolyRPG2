import 'dart:async';

import 'package:client_leger/screens/game/combat-modal.dart';
import 'package:client_leger/screens/game/turn-action.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/interfaces/player.dart';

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

void _showCombatModal() {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (BuildContext context) {
      return StreamBuilder<List<Player>?>(
        stream: widget.gameRoomService.listPlayers$,
        builder: (context, snapshot) {
          if (snapshot.hasData && 
              snapshot.data != null && 
              snapshot.data!.length >= 2) {
            return Center(
              child: CombatModalWidget(
                activePlayer: snapshot.data![1],
                opponent: snapshot.data![0],
                onClose: () => Navigator.of(context).pop(),
                onAttack: () {
                  print('Attack triggered');
                },
                onEvade: () {
                  print('Evade triggered');
                },
              ),
            );
          }
          return Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          );
        },
      );
    },
  );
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
          enabled: isPlayerActive && !isDisabledBecauseOfPopup,
          onTap: () => _showCombatModal(),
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