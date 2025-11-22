import 'dart:async';

import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/interfaces/position.dart';

import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/utils/constants/challenges/challenges-list.dart';
import 'package:rxdart/subjects.dart';

class GameRoomService {
  final STARTING_TIME = 3;
  Position? position;
  final socket = SocketService.I;
  bool isMoving = false;

  final _roomCtrl = StreamController<Map<String, dynamic>?>.broadcast();
  final _itemsPlacementCtrl = StreamController<List<dynamic>>.broadcast();
  // final _timeBeforeTurnCtrl = StreamController<int>.broadcast();
  // final _timeCtrl = StreamController<int>.broadcast();
  // final _reachableTilesCtrl = StreamController<List<Position>>.broadcast();
  // final _pathCtrl = StreamController<List<Position>>.broadcast();
  // final _isMovingCtrl = StreamController<bool>.broadcast();

  final BehaviorSubject<List<Position>> _reachableTilesCtrl =
      BehaviorSubject<List<Position>>.seeded([]);
  final BehaviorSubject<List<Position>> _pathCtrl =
      BehaviorSubject<List<Position>>.seeded([]);
  final BehaviorSubject<bool> _isMovingCtrl = BehaviorSubject<bool>.seeded(
    false,
  );
  final BehaviorSubject<int> _timeBeforeTurnCtrl = BehaviorSubject<int>.seeded(
    3,
  );
  final BehaviorSubject<int> _timeCtrl = BehaviorSubject<int>.seeded(0);

  final _activePlayerCtrl = StreamController<dynamic>.broadcast();
  final _otherPlayerTurnCtrl = StreamController<String>.broadcast();
  final _endGameController = StreamController<Map<String, dynamic>>.broadcast();

  // NOT USED YET (1 AFTER)
  final _positionActivePlayerCtrl = StreamController<Position?>.broadcast();

  final BehaviorSubject<List<Player>?> _listPlayerCtrl =
      BehaviorSubject<List<Player>?>();
  final _isActivePlayerCtrl = BehaviorSubject<bool>();

  Stream<Map<String, dynamic>?> get room$ => _roomCtrl.stream;
  Stream<int> get time$ => _timeCtrl.stream;
  Stream<int> get timeBeforeTurn$ => _timeBeforeTurnCtrl.stream;
  Stream<List<Player>?> get listPlayers$ => _listPlayerCtrl.stream;
  Stream<bool> get isActivePlayer$ => _isActivePlayerCtrl.stream;
  Stream<bool> get isMoving$ => _isMovingCtrl.stream;
  Stream<String> get otherPlayerName$ => _otherPlayerTurnCtrl.stream;

  Stream<dynamic> get activePlayer$ => _activePlayerCtrl.stream;
  Stream<dynamic> get itemsPlacement$ => _itemsPlacementCtrl.stream;
  Stream<Position?> get activePlayerPosition$ =>
      _positionActivePlayerCtrl.stream;
  Stream<List<Position>> get reachableTiles$ => _reachableTilesCtrl.stream;
  Stream<List<Position>> get path$ => _pathCtrl.stream;
  Stream<Map<String, dynamic>> get endGame$ => _endGameController.stream;

  String otherPlayerName = "";
  Map<String, dynamic>? currentRoom;

  void initialize() {
    socket.connect().then((_) {
      socket.on("mapInformation", (data) {
        Map<String, dynamic>? room;
        if (data is Map) {
          room = Map<String, dynamic>.from(data);
          currentRoom = room;
          _roomCtrl.add(room);
          final allPlayers = _parsePlayerList(data["listPlayers"]);
          _listPlayerCtrl.add(allPlayers);
          findFirstActifPlayerName(allPlayers);
        }
        onBeforeStartTurn();
      });
      socket.on("updateAllPlayers", (data) {
        final allPlayers = _parsePlayerList(data);
        _listPlayerCtrl.add(allPlayers);
      });

      socket.on("otherPlayerTurn", (otherPlayerName) {
        _otherPlayerTurnCtrl.add(otherPlayerName);
      });

      socket.on("TURN", (data) {});

      socket.on("beforeStartTurnTimer", (timeBeforeTurn) {
        if (timeBeforeTurn is int) _timeBeforeTurnCtrl.add(timeBeforeTurn);
      });

      socket.on("startedTurnTimer", (timeRemaining) {
        if (timeRemaining is int) _timeCtrl.add(timeRemaining);
      });

      socket.on("activePlayer", (activePlayer) {
        bool isPlayerActive = isActivePlayer(activePlayer);
        _isActivePlayerCtrl.add(isPlayerActive);
        _activePlayerCtrl.add(activePlayer);
      });

      // Pour l'instant , c'est de listAllPlayers qu'on get les positions temps réels.
      // Donc PAS de ce event
      socket.on("playerNavigation", (tilePosition) {
        position = Position.fromJson(tilePosition);
        _positionActivePlayerCtrl.add(position);
      });

      socket.on("updateObjects", (itemPlacement) {
        _itemsPlacementCtrl.add(itemPlacement);
      });

      socket.on("updateInventory", (playerToUpdate) {
        _activePlayerCtrl.add(playerToUpdate);
      });

      socket.on("reachableTiles", (allReachableTiles) {
        final tiles = (allReachableTiles as List)
            .map((tileJson) => Position.fromJson(tileJson))
            .toList();
        _reachableTilesCtrl.add(tiles);
      });

      socket.on("pathFound", (path) {
        final pathJson = (path as List)
            .map((p) => Position.fromJson(p))
            .toList();
        _pathCtrl.add(pathJson);
      });

      socket.on("endMovement", (_) {
        isMoving = false;
        _isMovingCtrl.add(isMoving);
      });

      socket.on("turnEnded", (_) {
        onBeforeStartTurn();
      });

      socket.on('endGame', (data) {
        _endGameController.add(data);

        if (data is Map && data["room"] != null) {
          final room = Map<String, dynamic>.from(data["room"]);
          currentRoom = room;
          _roomCtrl.add(room);
        }
      });

      socket.on('drawGame', (data) {
        socket.emit("forceEndGame");
      });
    });
  }

  void emitFinishTurn() {
    socket.emit("endTurn");
  }

  void onBeforeStartTurn() {
    socket.emit("startTurn");
  }

  void findFirstActifPlayerName(List<Player>? allPlayers) {
    if (allPlayers != null && allPlayers.isNotEmpty) {
      final active = allPlayers.firstWhere(
        (p) => p.isActive == true,
        orElse: () => Player(
          id: '',
          isActive: false,
          name: '',
          inventory: [],
          position: Position(x: 0, y: 0),
          positionHistory: [],
          collectedItems: [],
          spawnPosition: Position(x: 0, y: 0),
        ),
      );
      if (active.name.isNotEmpty) {
        _otherPlayerTurnCtrl.add(active.name);
        otherPlayerName = active.name;
      }
    }
  }

  void emitSendNavigation(List<Position>? path) {
    if (path == null || path.isEmpty) {
      return;
    }

    final serialized = path.map((p) => p.toJson()).toList();
    socket.emit("playerNavigation", serialized);
  }

  void emitFindPath(int row, int col) {
    socket.emit("findPath", {"x": row, "y": col});
  }

  bool isActivePlayer(dynamic player) {
    return player["id"] == socket.id;
  }

  List<Player>? _parsePlayerList(dynamic data) {
    if (data is List) {
      return data.map((p) {
        try {
          final playerMap = Map<String, dynamic>.from(p as Map);
          return Player.fromJson(playerMap);
        } catch (e) {
          return Player(
            id: '',
            isActive: false,
            name: '',
            inventory: [],
            position: Position(x: 0, y: 0),
            positionHistory: [],
            collectedItems: [],
            spawnPosition: Position(x: 0, y: 0),
          );
        }
      }).toList();
    }
    return null;
  }

  Player? getLocalPlayer() {
    String? socketId = socket.id;
    if (socketId == null) return null;

    // Get the current value from the BehaviorSubject
    List<Player>? players = _listPlayerCtrl.valueOrNull;
    if (players == null || players.isEmpty) return null;

    try {
      return players.firstWhere(
        (player) => player.id == socketId,
        orElse: () => Player(
          id: '',
          isActive: false,
          name: '',
          inventory: [],
          position: Position(x: 0, y: 0),
          positionHistory: [],
          collectedItems: [],
          spawnPosition: Position(x: 0, y: 0),
          assignedChallenge: ChallengesConstants().fakeChallenge
        ),
      );
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    socket.off("mapInformation");
    socket.off("updateAllPlayers");
    socket.off("otherPlayerTurn");
    socket.off("TURN");
    socket.off("beforeStartTurnTimer");
    socket.off("startedTurnTimer");
    socket.off("activePlayer");
    socket.off("playerNavigation");
    socket.off("turnEnded");
    socket.off("reachableTiles");
    socket.off("pathFound");
    socket.off("endMovement");
    socket.off("updateObjects");
    socket.off("updateInventory");
    _roomCtrl.close();
    _timeCtrl.close();
    _listPlayerCtrl.close();
    _isActivePlayerCtrl.close();
    _activePlayerCtrl.close();
    _positionActivePlayerCtrl.close();
    _isMovingCtrl.close();
    _reachableTilesCtrl.close();
    _pathCtrl.close();
    _timeBeforeTurnCtrl.close();
    _otherPlayerTurnCtrl.close();
    _positionActivePlayerCtrl.close();
    _itemsPlacementCtrl.close();
    _endGameController.close();
  }
}
