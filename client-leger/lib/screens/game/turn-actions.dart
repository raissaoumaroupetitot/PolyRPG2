import 'dart:async';

import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/screens/game/combat-modal.dart';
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
  StreamSubscription? _activePlayerSub;
  StreamSubscription? _isDoorAroundSub;
  StreamSubscription? _isDoorToggledSub;
  bool isDoorActionSelected = false;
  bool isPlayerActive = false;
  bool isDoorAround = false;
  Player? activePlayer;

  void _bindToGameRoomService() {
    _isDoorToggledSub = widget.gameRoomService.isDoorToggled$.listen((
      isToggled,
    ) {
      if (mounted) {
        setState(() {
          isDoorActionSelected = widget.gameRoomService.isActionSelected();
        });
      }
    });

    _isActivePlayerSub = widget.gameRoomService.isActivePlayer$.listen((
      isActivePlayer,
    ) {
      if (mounted)
        setState(() {
          isPlayerActive = isActivePlayer;
        });
    });

    _activePlayerSub = widget.gameRoomService.activePlayer$.listen((
      activePlayer,
    ) {
      if (mounted) {
        setState(() {
          this.activePlayer = activePlayer;
        });
      }
    });

    _isDoorAroundSub = widget.gameRoomService.isDoorAround$.listen((
      doorAround,
    ) {
      if (mounted) {
        setState(() {
          isDoorAround = doorAround;
        });
      }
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
              child: CircularProgressIndicator(color: Colors.white),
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
    _activePlayerSub?.cancel();
    _isDoorAroundSub?.cancel();
    _isDoorToggledSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabledBecauseOfPopup =
        (widget.timeRemainingBeforeTurn != null &&
        widget.timeRemainingBeforeTurn! > 0);

    final hasActionPoints =
        activePlayer != null &&
        widget.gameRoomService.hasActionPoints(activePlayer!);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow:
                isDoorActionSelected &&
                    isPlayerActive &&
                    widget.timeRemainingBeforeTurn == 0
                ? [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.8),
                      blurRadius: 4.5,
                      spreadRadius: 2.8,
                      offset: const Offset(0, 11),
                    ),
                  ]
                : [],
          ),
          child: ClipOval(
            child: TurnAction(
              actionText: 'Porte',
              enabled:
                  isPlayerActive &&
                  !isDisabledBecauseOfPopup &&
                  isDoorAround &&
                  hasActionPoints,
              imagePath: 'assets/images/icones/door-button.jpg',
              onTap: () {
                if (!isPlayerActive) return;
                widget.gameRoomService.toggleActionDoorSelected();
              },
            ),
          ),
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
