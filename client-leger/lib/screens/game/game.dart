import 'package:client_leger/screens/game/turn-actions.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/screens/game/game-grid.dart';
import 'package:client_leger/screens/game/timer.dart';
import 'package:client_leger/screens/game/player-info-inventory.dart';
import 'package:client_leger/screens/game/ingame-player-sidebar.dart';

class Game extends StatefulWidget {
  const Game({super.key});

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  @override
  Widget build(BuildContext context) {
    String gridSize = '10x10';
    String gameMode = 'Classic';
    String playerCount = '2 players';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color(0xFF121211),
              Color(0xFF282424),
              Color(0xFF514c3e),
            ],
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
                    const PlayerInfoInventory(),

                    Container(
                      height: 270,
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
                      height: 50,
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
                          onTap: () {
                            print("Abandonner la partie pressed");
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
              child: Container(
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          gridSize,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Papyrus',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          gameMode,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Papyrus',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          playerCount,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Papyrus',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const GameGrid(),
                  ],
                ),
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
                    CircularTimerWidget(totalTimeInSeconds: 30),
                    IngamePlayerSidebar(),
                    TurnActions(),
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
