import 'dart:async';

import 'package:client_leger/interfaces/player.dart';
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
  StreamSubscription? _isActivePlayerSub;
  StreamSubscription? _listAllPlayersSub;
  StreamSubscription? _reachableTilesSub;
  StreamSubscription? _timeRemainingSub;
  StreamSubscription? _pathSub;
  StreamSubscription? _isMovingSub;
  StreamSubscription? _itemPlacementsSub;
  StreamSubscription? _activePlayerSub;
  StreamSubscription? _toggleDoorSub;
  StreamSubscription? _isActionDoorToggledSub;
  StreamSubscription? _doorsTargetSub;

  Position? activePlayerPosition;
  Position? lastTappedTile;
  List<Player>? allPlayers;
  List<Position>? reachableTiles;
  List<Position>? doorsTarget;
  List<Position>? path;
  bool isActivePlayer = false;
  bool isMoving = false;
  // A update isActionSelected
  bool isActionSelected = false;
  int? timeRemaining;
  List<dynamic>? itemPlacements;
  Player? activePlayer;

  bool isReachableTile(List<Position>? reachableTiles, int row, int col) {
    return widget.gameRoomService.isReachableTile(reachableTiles, row, col);
  }

  bool isDoorTargetTile(int row, int col) {
    if (doorsTarget == null) return false;
    return doorsTarget!.any((pos) => pos.x == row && pos.y == col);
  }

  bool isInPath(int row, int col) {
    if (path == null) return false;
    return path!.any((pos) => pos.x == row && pos.y == col);
  }

  @override
  void initState() {
    super.initState();
    _bindToGameRoomService();
  }

  void _bindToGameRoomService() {
    _doorsTargetSub = widget.gameRoomService.doorsTarget$.listen((targetDoors) {
      if (mounted)
        setState(() {
          doorsTarget = targetDoors;
        });
    });

    _isActionDoorToggledSub = widget.gameRoomService.isDoorToggled$.listen((
      isDoorToggled,
    ) {
      if (mounted) {
        setState(() {
          isActionSelected = widget.gameRoomService.isActionSelected();
        });
      }
    });
    _isActivePlayerSub = widget.gameRoomService.isActivePlayer$.listen((
      isPlayerActive,
    ) {
      if (mounted)
        setState(() {
          isActivePlayer = isPlayerActive;
        });
    });

    _activePlayerSub = widget.gameRoomService.activePlayer$.listen((
      activePlayer,
    ) {
      if (mounted) {
        setState(() {
          this.isActivePlayer = widget.gameRoomService.isActivePlayer(
            activePlayer,
          );
          this.activePlayer = activePlayer;
        });
      }
    });

    _timeRemainingSub = widget.gameRoomService.timeBeforeTurn$.listen((
      timeBeforeTurn,
    ) {
      if (mounted)
        setState(() {
          timeRemaining = timeBeforeTurn;
        });
    });

    _isMovingSub = widget.gameRoomService.isMoving$.listen((isMovingValue) {
      if (mounted)
        setState(() {
          isMoving = isMovingValue;
        });
    });

    _pathSub = widget.gameRoomService.path$.listen((chosenPath) {
      if (mounted)
        setState(() {
          if (isActivePlayer) {
            path = chosenPath;
          }
        });
    });

    _reachableTilesSub = widget.gameRoomService.reachableTiles$.listen((
      tilesReachable,
    ) {
      if (mounted)
        setState(() {
          reachableTiles = tilesReachable;
        });
    });

    _itemPlacementsSub = widget.gameRoomService.itemsPlacement$.listen((
      itemPlacements,
    ) {
      if (mounted) {
        setState(() {
          widget.room?["gameMap"]["itemPlacement"] = itemPlacements;
        });
      }
    });

    _toggleDoorSub = widget.gameRoomService.tilesGrid$.listen((tilesGrid) {
      if (mounted) {
        setState(() {
          widget.room?["gameMap"]["tiles"] = tilesGrid;
        });
      }
    });

    _listAllPlayersSub = widget.gameRoomService.listPlayers$.listen((
      listAllPlayers,
    ) {
      if (mounted)
        setState(() {
          allPlayers = listAllPlayers;
        });
    });
  }

  void sendNavigation() {
    if (this.isActivePlayer) {
      if (!this.isMoving) {
        this.isMoving = true;
        final movementPath = this.path;
        widget.gameRoomService.emitSendNavigation(movementPath);
        this.path = [];
      }
    }
  }

  //   canOpenDoor(player: Player) {
  //     return this.isActionDoorSelected && this.hasActionPoints(player);
  // }

  // canStartCombat(player: Player) {
  //     return this.isActionCombatSelected && this.hasActionPoints(player);
  // }

  //   isInteractionPossible(position: MapPosition, tiles: number[][], player: Player) {
  //     return this.isReachableTile(position) && this.isTileAClosedDoor(tiles, position) && this.isPlayerOnTile(position, player);
  // }

  bool handleTileClick(int row, int col, List<dynamic> tiles) {
    if (activePlayer == null) return false;
    if (!widget.gameRoomService.handleTileClick(
      Position(x: row, y: col),
      activePlayer!,
      tiles,
    )) {
      return false;
    } else {
      return true;
    }
  }

  //   handleTileClick(row: number, col: number) {
  //   if (!this.activePlayer) return;
  //   if (
  //     !this.gameService.handleTileClick(
  //       { x: row, y: col },
  //       this.activePlayer,
  //       this.tilesGrid
  //     )
  //   )
  //     return;
  //   this.sendNavigation();
  // }

  @override
  void dispose() {
    _reachableTilesSub?.cancel();
    _listAllPlayersSub?.cancel();
    _isActivePlayerSub?.cancel();
    _isMovingSub?.cancel();
    _pathSub?.cancel();
    _timeRemainingSub?.cancel();
    _itemPlacementsSub?.cancel();
    _activePlayerSub?.cancel();
    _toggleDoorSub?.cancel();
    _isActionDoorToggledSub?.cancel();
    _doorsTargetSub?.cancel();
    super.dispose();
  }

  //   handleTileClick(row: number, col: number) {
  //     if (!this.activePlayer) return;
  //     if (!this.gameService.handleTileClick({ x: row, y: col }, this.activePlayer, this.tilesGrid)) return;
  //     this.sendNavigation();
  // }

  //   handleActivePlayer(activePlayer: Player) {
  //     this.isActivePlayer = activePlayer.id === this.socketCommunicationService.socket.id;
  //     this.activePlayer = activePlayer;
  // }

  //   this.socketCommunicationService.on<number[][]>(ServerToClientEvent.DoorClicked, (tiles: number[][]) => {
  //     this.tilesGrid = tiles;
  //     this.gameService.isActionDoorSelected = false;
  // });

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
        final tappedTile = Position(x: row, y: col);

        String? objectImage;
        if (objectNumber != 0) {
          objectImage = gameItems.firstWhere((i) => i.id == objectNumber).image;
        }

        final playersHere = (allPlayers ?? []).where((p) {
          final pos = p.position;
          return pos.x == row && pos.y == col;
        }).toList();

        return GestureDetector(
          onTap: () {
            final bool shouldContinue = handleTileClick(row, col, tiles);
            if (!shouldContinue) return;
            if (isReachableTile(reachableTiles, row, col) &&
                timeRemaining == 0) {
              if (lastTappedTile != null &&
                  lastTappedTile!.x == tappedTile.x &&
                  lastTappedTile!.y == tappedTile.y) {
                sendNavigation();
                lastTappedTile = null;
              } else {
                widget.gameRoomService.emitFindPath(row, col);
                lastTappedTile = tappedTile;
              }
            } else {
              setState(() {
                path = null;
                lastTappedTile = null;
              });
            }
          },

          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                tileImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.block),
              ),
              if (isReachableTile(reachableTiles, row, col) &&
                  isActivePlayer &&
                  !isActionSelected &&
                  timeRemaining == 0)
                Positioned.fill(
                  child: Container(color: Color.fromRGBO(88, 255, 166, 0.2)),
                ),
              if (isActionSelected &&
                  isDoorTargetTile(row, col) &&
                  isActivePlayer &&
                  timeRemaining == 0)
                Positioned.fill(
                  child: Container(color: Color.fromRGBO(88, 255, 166, 0.2)),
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
                    player.avatar["src"],
                    fit: BoxFit.contain,
                    width: 50,
                    height: 50,
                  ),
                ),
              // boolean crash quelque part mannque un isActionSelected ?
              if (isInPath(row, col) && isActivePlayer && timeRemaining == 0)
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[800],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
