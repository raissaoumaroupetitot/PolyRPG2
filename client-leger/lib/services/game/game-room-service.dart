import 'dart:async';

import 'package:client_leger/interfaces/position.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:rxdart/subjects.dart';

class GameRoomService {
  final STARTING_TIME = 3;
  Position? position;
  final socket = SocketService.I;

  final _roomCtrl = StreamController<Map<String, dynamic>?>.broadcast();
  final _timeCtrl = StreamController<int>.broadcast();

  // NOT USED YET (2 AFTER)
  final _activePlayerCtrl = StreamController<dynamic>.broadcast();
  final _positionActivePlayerCtrl = StreamController<Position?>.broadcast();

  final _listPlayerCtrl = BehaviorSubject<List<dynamic>?>();
  final _isActivePlayerCtrl = BehaviorSubject<bool>();

  Stream<Map<String, dynamic>?> get room$ => _roomCtrl.stream;
  Stream<int> get time$ => _timeCtrl.stream;
  Stream<List<dynamic>?> get listPlayers$ => _listPlayerCtrl.stream;
  Stream<bool> get isActivePlayer$ => _isActivePlayerCtrl.stream;
  Stream<dynamic> get activePlayer$ => _activePlayerCtrl.stream;
  Stream<Position?> get activePlayerPosition$ =>
      _positionActivePlayerCtrl.stream;

  List<dynamic>? get lastKnownPlayers => _listPlayerCtrl.valueOrNull;

  void initialize() {
    socket.connect().then((_) {
      // ce premier socket n'est appele qu'une seule fois
      socket.on("mapInformation", (data) {
        Map<String, dynamic>? room;
        if (data is Map) {
          room = Map<String, dynamic>.from(data);
          _roomCtrl.add(room);
          final allPlayers = _parsePlayerList(data["listPlayers"]);
          _listPlayerCtrl.add(allPlayers);
        }
        onBeforeStartTurn();
      });
      socket.on("updateAllPlayers", (data) {
        final allPlayers = _parsePlayerList(data);
        _listPlayerCtrl.add(allPlayers);
      });

      socket.on("otherPlayerTurn", (data) {});

      socket.on("TURN", (data) {});

      socket.on("beforeStartTurnTimer", (timeRemaining) {
        print("TIME REMAINING : $timeRemaining");
      });

      socket.on("startedTurnTimer", (timeRemaining) {
        if (timeRemaining is int) _timeCtrl.add(timeRemaining);
      });

      socket.on("activePlayer", (activePlayer) {
        bool isPlayerActive = isActivePlayer(activePlayer);
        _isActivePlayerCtrl.add(isPlayerActive);
      });

      // Pour l'instant , c'est de listAllPlayers qu'on get les positions temps réels.
      // Donc PAS de ce event
      socket.on("playerNavigation", (tilePosition) {
        position = Position.fromJson(tilePosition);
        _positionActivePlayerCtrl.add(position);
      });

      socket.on("turnEnded", (_) {
        onBeforeStartTurn();
      });
    });
  }

  void emitFinishTurn() {
    socket.emit("endTurn");
  }

  void onBeforeStartTurn() {
    socket.emit("startTurn");
  }

  bool isActivePlayer(dynamic player) {
    return player["id"] == socket.id;
  }

  List<dynamic>? _parsePlayerList(dynamic data) {
    if (data is List) {
      return List<dynamic>.from(data);
    }
    return null;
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
    _roomCtrl.close();
    _timeCtrl.close();
    _listPlayerCtrl.close();
    _isActivePlayerCtrl.close();
    _activePlayerCtrl.close();
    _positionActivePlayerCtrl.close();
  }
}
