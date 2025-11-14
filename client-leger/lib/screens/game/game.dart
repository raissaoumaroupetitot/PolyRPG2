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
    _forceEndGameSub = widget.gameRoomService.forceEndGame$.listen((
      forceEndGameData,
    ) {
      _showEndGameDialog(forceEndGameData);
    });
  }

  void _showEndGameDialog(Map<String, dynamic> endGameData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color.fromRGBO(49, 45, 34, 1),
                  Color.fromRGBO(79, 73, 62, 1),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title with primary gradient
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: [0.0, 0.35, 0.65, 1.0],
                      colors: [
                        Color.fromRGBO(130, 123, 46, 1),
                        Color.fromRGBO(255, 246, 121, 1),
                        Color.fromRGBO(255, 246, 121, 1),
                        Color.fromRGBO(154, 147, 62, 1),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Fin de la partie",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Papyrus',
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: Color.fromRGBO(0, 0, 0, 1), // inverted-text-color
                      shadows: [
                        Shadow(
                          blurRadius: 3.0,
                          color: Color.fromRGBO(0, 0, 0, 0.3),
                          offset: Offset(1.0, 1.0),
                        ),
                      ],
                    ),
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(80, 24, 80, 24),
                  child: Text(
                    "Le gagnant est: ${endGameData['winner']?['name'] ?? 'Inconnu'}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Papyrus',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color.fromRGBO(
                        255,
                        255,
                        255,
                        1,
                      ), // main-text-color
                    ),
                  ),
                ),

                // Winner Image Container
                if (endGameData['winner']?['avatar']['src'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 48),
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left leaf decoration
                          Image.asset(
                            'assets/images/leaves/leafL_light.webp',
                            height: 240,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(height: 240, width: 80),
                          ),

                          // Winner avatar
                          Container(
                            height: 240,
                            width: 240,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(80),
                              border: Border.all(
                                color: const Color.fromRGBO(
                                  255,
                                  249,
                                  144,
                                  1,
                                ), // primary
                                width: 3.2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(80),
                              child: Image.asset(
                                endGameData['winner']['avatar']['src'],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.person,
                                      size: 120,
                                      color: Color.fromRGBO(
                                        255,
                                        249,
                                        144,
                                        1,
                                      ),
                                    ),
                              ),
                            ),
                          ),

                          Image.asset(
                            'assets/images/leaves/leafR_light.webp',
                            height: 240,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(height: 240, width: 80),
                          ),
                        ],
                      ),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _navigateToPostGameLobby(endGameData);
                        },
                        style:
                            ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromRGBO(
                                255,
                                249,
                                144,
                                1,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ).copyWith(
                              backgroundColor:
                                  WidgetStateProperty.resolveWith<Color>((
                                    Set<WidgetState> states,
                                  ) {
                                    if (states.contains(WidgetState.hovered)) {
                                      return const Color.fromRGBO(
                                        186,
                                        173,
                                        111,
                                        1,
                                      );
                                    }
                                    return const Color.fromRGBO(
                                      255,
                                      249,
                                      144,
                                      1,
                                    );
                                  }),
                            ),
                        child: const Text(
                          "Fermer",
                          style: TextStyle(
                            fontFamily: 'Papyrus',
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: Color.fromRGBO(
                              0,
                              0,
                              0,
                              1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToPostGameLobby(Map<String, dynamic> endGameData) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PostGameLobby(
          gameRoomService: widget.gameRoomService,
          postGameAttributes:
              getPlayerStatAttributes(),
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
                                              gameRoomService:
                                                  widget.gameRoomService,
                                              postGameAttributes:
                                                  getPlayerStatAttributes(),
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

List<PostGameAttribute> getPlayerStatAttributes() {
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
