// import 'package:client_leger/services/waiting/waiting_room_service.dart';
// import 'package:client_leger/interfaces/position.dart';
import 'dart:async';

import 'package:client_leger/interfaces/position.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:client_leger/utils/constants/item-info/item-info.dart'
    show gameItems;
import 'package:client_leger/utils/constants/tile-info/tile-info.dart'
    show gameTiles;
import 'package:flutter/material.dart';

class GameGrid extends StatefulWidget {
  final Map<String, dynamic>? room;
  final GameRoomService gameRoomService;

  const GameGrid({
    super.key,
    required this.room,
    required this.gameRoomService,
  });

  @override
  State<GameGrid> createState() => _GameGridState();
}

class _GameGridState extends State<GameGrid> {
  // StreamSubscription? _activePlayerSub;
  // StreamSubscription? _positionActivePlayerSub;

  StreamSubscription? _listAllPlayersSub;

  // dynamic activePlayer;
  Position? activePlayerPosition;
  List<dynamic>? allPlayers;
  int playerRow = 4;
  int playerCol = 6;

  void movePlayerTo(int row, int col) {
    setState(() {
      playerRow = row;
      playerCol = col;
    });
  }

  @override
  void initState() {
    super.initState();
    _bindToGameRoomService();
  }

  void _bindToGameRoomService() {
    // _activePlayerSub = widget.gameRoomService.activePlayer$.listen((
    //   playerActive,
    // ) {
    //   if (mounted)
    //     setState(() {
    //       activePlayer = playerActive;
    //     });
    // });

    // _positionActivePlayerSub = widget.gameRoomService.activePlayerPosition$
    //     .listen((playerPositionActive) {
    //       if (mounted)
    //         setState(() {
    //           activePlayerPosition = playerPositionActive;
    //           activePlayer["position"] = playerPositionActive;
    //         });
    //     });

    _listAllPlayersSub = widget.gameRoomService.listPlayers$.listen((
      listAllPlayers,
    ) {
      if (mounted)
        setState(() {
          allPlayers = listAllPlayers;
        });
    });
  }

  @override
  void dispose() {
    // _activePlayerSub?.cancel();
    _listAllPlayersSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.room == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final tiles = widget.room!["gameMap"]["tiles"] as List<dynamic>;
    final items = widget.room!["gameMap"]["itemPlacement"] as List<dynamic>;

    if (tiles.isEmpty) {
      return const Center(child: Text("No tiles"));
    }

    if (items.isEmpty) {
      return const Center(child: Text("No items"));
    }

    final grid = tiles
        .map<List<int>>((row) => List<int>.from(row as List))
        .toList();

    final objects = items
        .map<List<int>>((row) => List<int>.from(row as List))
        .toList();

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: grid[0].length,
      ),
      itemCount: grid.length * grid[0].length,
      itemBuilder: (context, index) {
        final row = index ~/ grid[0].length;
        final col = index % grid[0].length;
        final tileNumber = grid[row][col];
        final objectNumber = objects[row][col];
        final tileImage = gameTiles.firstWhere((t) => t.id == tileNumber).image;

        String? objectImage;
        if (objectNumber != 0) {
          objectImage = gameItems.firstWhere((i) => i.id == objectNumber).image;
        }

        final playersHere = (allPlayers ?? []).where((p) {
          final pos = p["position"];
          return pos["x"] == row && pos["y"] == col;
        }).toList();

        return GestureDetector(
          onTap: () {
            movePlayerTo(row, col);
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                tileImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.block),
              ),
              if (objectImage != null)
                ClipOval(
                  child: Image.asset(
                    objectImage,
                    fit: BoxFit.contain,
                    width: 50,
                    height: 50,
                  ),
                ),
              for (var player in playersHere)
                ClipOval(
                  child: Image.asset(
                    player["avatar"]["src"],
                    fit: BoxFit.contain,
                    width: 50,
                    height: 50,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
