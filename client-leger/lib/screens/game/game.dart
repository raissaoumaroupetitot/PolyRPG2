import 'dart:async';

import 'package:client_leger/screens/game/turn-actions.dart';
import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/screens/post-game-lobby/post-game-lobby.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:client_leger/widgets/time-turn-dialog/circular_timer_turn.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/screens/game/game-grid.dart';
import 'package:client_leger/screens/game/timer.dart';
import 'package:client_leger/screens/game/player-info-inventory.dart';
import 'package:client_leger/screens/game/ingame-player-sidebar.dart';

class Game extends StatefulWidget {
  final Map<String, dynamic>? room;
  final String accesCode;
  final GameRoomService gameRoomService;
  const Game({
    super.key,
    this.room,
    required this.gameRoomService,
    required this.accesCode,
  });

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  StreamSubscription? _isActivePlayerSub;
  StreamSubscription? _timeRemainingSub;
  StreamSubscription? _otherPlayerSub;
  StreamSubscription? _endGameSub;
  StreamSubscription? _forceEndGameSub;

  bool isActivePlayer = false;
  int? timeRemaining;
  String? otherPlayerTurnName;
  @override
  void initState() {
    super.initState();
    _bindToGameRoomService();
    _handleEndGame();
    _handleForceEndGame();
  }

  void _bindToGameRoomService() {
    _timeRemainingSub = widget.gameRoomService.timeBeforeTurn$.listen((
      timeBeforeTurn,
    ) {
      if (mounted)
        setState(() {
          timeRemaining = timeBeforeTurn;
        });
    });

    _otherPlayerSub = widget.gameRoomService.otherPlayerName$.listen((
      otherPlayerName,
    ) {
      if (mounted)
        setState(() {
          otherPlayerTurnName = otherPlayerName;
        });
    });

    _isActivePlayerSub = widget.gameRoomService.isActivePlayer$.listen((
      isPlayerActive,
    ) {
      if (mounted)
        setState(() {
          isActivePlayer = isPlayerActive;
        });
    });
  }

  @override
  void dispose() {
    _isActivePlayerSub?.cancel();
    _timeRemainingSub?.cancel();
    _otherPlayerSub?.cancel();
    _endGameSub?.cancel();
    _forceEndGameSub?.cancel();
    super.dispose();
  }

    void _handleEndGame() {
    _endGameSub = widget.gameRoomService.endGame$.listen((endGameData) {
      _showEndGameDialog(endGameData);
    });
  }

    void _handleForceEndGame() {
    _forceEndGameSub = widget.gameRoomService.forceEndGame$.listen((forceEndGameData) {
      _showEndGameDialog(forceEndGameData);
    });
  }

    // Add this method
  void _showEndGameDialog(Map<String, dynamic> endGameData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromRGBO(30, 30, 30, 0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            "Fin de la partie",
            style: TextStyle(
              fontFamily: 'Papyrus',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Color.fromRGBO(255, 245, 220, 1),
              shadows: [
                Shadow(
                  blurRadius: 3.0,
                  color: Color.fromRGBO(0, 0, 0, 0.8),
                  offset: Offset(1.0, 1.0),
                ),
              ],
            ),
          ),
          content: Text(
            "Le gagnant est: ${endGameData['winner']?['name'] ?? 'Inconnu'}",
            style: const TextStyle(
              fontFamily: 'Papyrus',
              fontSize: 16,
              color: Color.fromRGBO(255, 255, 255, 0.9),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToPostGameLobby(endGameData);
              },
              child: const Text(
                "Voir les résultats",
                style: TextStyle(
                  fontFamily: 'Papyrus',
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(222, 207, 129, 1),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Add this method
  void _navigateToPostGameLobby(Map<String, dynamic> endGameData) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PostGameLobby(
          gameRoomService: widget.gameRoomService,
          balanceUpdate: endGameData['balanceUpdate'] ?? 0,
          winnerPrize: endGameData['winnerPrize'] ?? 0,
          loserPrize: endGameData['loserPrize'] ?? 0,
          isCurrentPlayerWinner: endGameData['isCurrentPlayerWinner'] ?? false,
          poolShare: endGameData['poolShare'] ?? 0,
          rewardChallenge: endGameData['rewardChallenge'] ?? 0,
          postGameAttributes: getMockAttributes(), // Replace with actual data from endGameData
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFF121211), Color(0xFF282424), Color(0xFF514c3e)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 25,
              child: Container(
                width: double.infinity,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    PlayerInfoInventory(
                      gameRoomService: widget.gameRoomService,
                      room: widget.room,
                    ),

                    Container(
                      height: 250,
                      width: 300,
                      margin: EdgeInsets.only(top: 30),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                    // Container(
                    //   height: 50,
                    //   width: 300,
                    //   margin: const EdgeInsets.only(top: 60),
                    //   decoration: BoxDecoration(
                    //     border: Border.all(color: Colors.white, width: 1),
                    //     borderRadius: BorderRadius.circular(25),
                    //   ),
                    //   alignment: Alignment.center,
                    //   child: const Text(
                    //     "Abandonner la partie",
                    //           style: TextStyle(
                    //           color: Colors.white,
                    //           fontSize: 18,
                    //           fontFamily: 'Papyrus',
                    //           fontWeight: FontWeight.bold,
                    //         )
                    //   ),
                    // ),
                    Container(
                      height: 30,
                      width: 300,
                      margin: const EdgeInsets.only(
                        top: 30,
                        left: 10,
                        right: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.fromRGBO(120, 30, 30, 1),
                            Color.fromRGBO(80, 20, 20, 1),
                            Color.fromRGBO(60, 15, 15, 1),
                          ],
                        ),
                        border: Border.all(
                          color: Color.fromRGBO(225, 89, 89, 1),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(200, 180, 120, 0.3),
                            blurRadius: 8,
                            offset: Offset(0, 0),
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.8),
                            blurRadius: 4,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          // TODO : REFACTOR CE DIALOG !
                          onTap: () async {
                            // final players =
                            //     widget.gameRoomService.lastKnownPlayers;

                            final result = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: const Color.fromRGBO(
                                    30,
                                    30,
                                    30,
                                    0.9,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  title: const Text(
                                    "Abandonner la partie",
                                    style: TextStyle(
                                      fontFamily: 'Papyrus',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Color.fromRGBO(255, 245, 220, 1),
                                      shadows: [
                                        Shadow(
                                          blurRadius: 3.0,
                                          color: Color.fromRGBO(0, 0, 0, 0.8),
                                          offset: Offset(1.0, 1.0),
                                        ),
                                      ],
                                    ),
                                  ),
                                  content: const Text(
                                    "Voulez-vous quitter la partie ?",
                                    style: TextStyle(
                                      fontFamily: 'Papyrus',
                                      fontSize: 16,
                                      color: Color.fromRGBO(255, 255, 255, 0.9),
                                    ),
                                  ),
                                  actions: [
                                    // TODO: temporaire
                                    TextButton(
                                      child: const Text(
                                        "Voir le lobby de fin de partie",
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => PostGameLobby(
                                              gameRoomService: widget
                                                  .gameRoomService, // Replace with your service instance
                                              balanceUpdate: 67,
                                              winnerPrize: 100,
                                              loserPrize: 25,
                                              isCurrentPlayerWinner: false,
                                              poolShare: 30,
                                              rewardChallenge: 37,
                                              postGameAttributes:
                                                  getMockAttributes(), // Replace with actual attributes
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text(
                                        "Quitter",
                                        style: TextStyle(
                                          fontFamily: 'Papyrus',
                                          fontWeight: FontWeight.bold,
                                          color: Color.fromRGBO(
                                            222,
                                            207,
                                            129,
                                            1,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text(
                                        "Rester",
                                        style: TextStyle(
                                          fontFamily: 'Papyrus',
                                          fontWeight: FontWeight.bold,
                                          color: Color.fromRGBO(
                                            222,
                                            207,
                                            129,
                                            1,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 25),
                                  ],
                                );
                              },
                            );

                            // TODO: RAJOUTER SI LE PLAYER EST ADMIN COMME LOURD

                            if (result == true) {
                              widget.gameRoomService.socket.disconnect();
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const MenuPage(),
                                ),
                                (route) => false,
                              );
                              // Déconnexion socket + navigation
                            }
                          },
                          child: Container(
                            alignment: Alignment.center,
                            child: Text(
                              "Abandonner la partie",
                              style: TextStyle(
                                color: Color.fromRGBO(255, 245, 220, 1),
                                fontSize: 18,
                                fontFamily: 'Papyrus',
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    blurRadius: 3.0,
                                    color: Color.fromRGBO(0, 0, 0, 0.8),
                                    offset: Offset(1.0, 1.0),
                                  ),
                                  Shadow(
                                    blurRadius: 8.0,
                                    color: Color.fromRGBO(200, 180, 120, 0.5),
                                    offset: Offset(0.0, 0.0),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              flex: 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: GameGrid(
                      room: widget.room,
                      gameRoomService: widget.gameRoomService,
                    ),
                  ),
                  CircularTimerTurn(
                    timeRemaining: timeRemaining ?? 0,
                    isCurrentPlayer: isActivePlayer,
                    activePlayerName:
                        otherPlayerTurnName ??
                        widget.gameRoomService.otherPlayerName,
                  ),
                ],
              ),
            ),

            Expanded(
              flex: 25,
              child: Container(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircularTimerWidget(
                      totalTimeInSeconds: 30,
                      gameRoomService: widget.gameRoomService,
                    ),
                    IngamePlayerSidebar(
                      gameRoomService: widget.gameRoomService,
                    ),
                    TurnActions(
                      gameRoomService: widget.gameRoomService,
                      timeRemainingBeforeTurn: timeRemaining,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// List<GlobalStat> getMockGlobalStats() {
//   return [
//     GlobalStat(
//       id: '1',
//       key: 'gameLength',
//       displayText: 'Game Length',
//       value: 10,
//     ),
//     GlobalStat(
//       id: '2',
//       key: 'nTurns',
//       displayText: 'Number of Turns',
//       value: 1,
//     ),
//     GlobalStat(
//       id: '3',
//       key: 'globalTilesVisitedPct',
//       displayText: '% Global Tiles Visited',
//       value: 8,
//     ),
//     GlobalStat(
//       id: '4',
//       key: 'DoorsInteractedPct',
//       displayText: '% Doors Interacted',
//       value: 5,
//     ),
//     GlobalStat(
//       id: '5',
//       key: 'nFlagBearers',
//       displayText: 'Nb of Flag Bearers',
//       value: 1,
//     ),
//   ];
// }

List<PostGameAttribute> getMockAttributes() {
  return [
    PostGameAttribute(id: '1', key: 'combats', displayText: 'Combats'),
    PostGameAttribute(
      id: '2',
      key: 'wdl',
      displayText: 'W/D/L',
      isGrouped: true,
      groupKeys: ['victories', 'draws', 'defeats'],
    ),
    PostGameAttribute(id: '5', key: 'damageDealt', displayText: 'Damage Dealt'),
    PostGameAttribute(id: '6', key: 'damageTaken', displayText: 'Damage Taken'),
    PostGameAttribute(
      id: '7',
      key: 'itemsObtained',
      displayText: 'Items Obtained',
    ),
    PostGameAttribute(
      id: '8',
      key: 'tilesVisited',
      displayText: 'Tiles Visited %',
    ),
  ];
}
