import 'dart:async';

import 'package:client_leger/services/socket/socket_service.dart';

class GameRoomService {
  final socket = SocketService.I;
  final _roomCtrl = StreamController<Map<String, dynamic>?>.broadcast();
  Stream<Map<String, dynamic>?> get room$ => _roomCtrl.stream;

  void initialize() {
    print("ALLOOOOOO3");
    socket.on("mapInformation", (data) {
      print("START TURN 1 !!!");

      Map<String, dynamic>? room;
      if (data is Map) {
        room = Map<String, dynamic>.from(data);
      }
      _roomCtrl.add(room);
      onBeforeStartTurn();
    });
    socket.on("updateAllPlayers", (data) {
      print("START TURN 2 !!!");
      _roomCtrl.add(Map<String, dynamic>.from(data));
    });

    socket.on("otherPlayerTurn", (data) {});

    socket.on("TURN", (data) {});

    socket.on("beforeStartTurnTimer", (data) {});
  }

  void onBeforeStartTurn() {
    print("START TURN 3!!!");
    socket.emit("startTurn");
  }

  void dispose() {
    socket.off("mapInformation");
    socket.off("updateAllPlayers");
    socket.off("otherPlayerTurn");
    socket.off("TURN");
    socket.off("beforeStartTurnTimer");
    _roomCtrl.close();
  }
}
