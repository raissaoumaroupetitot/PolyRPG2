import 'dart:async';

import 'package:client_leger/models/lobby_player.dart';
import 'package:client_leger/services/socket/socket_service.dart';

/// Encapsulates waiting room socket wiring and exposes state as streams.
class WaitingRoomService {
  WaitingRoomService(this.roomCode);

  final String roomCode;

  // Internal state
  List<LobbyPlayer> _players = const [];
  bool _isAdmin = false;
  bool _isLocked = false;
  String _mapName = '';
  bool _hasLeftRoom = false;

  // Streams
  final _playersCtrl = StreamController<List<LobbyPlayer>>.broadcast();
  final _isAdminCtrl = StreamController<bool>.broadcast();
  final _isLockedCtrl = StreamController<bool>.broadcast();
  final _mapNameCtrl = StreamController<String>.broadcast();
  final _startGameCtrl = StreamController<Map<String, dynamic>?>.broadcast();
  final _kickedCtrl = StreamController<void>.broadcast();
  final _roomDeletedCtrl = StreamController<String?>.broadcast();

  Stream<List<LobbyPlayer>> get players$ => _playersCtrl.stream;
  Stream<bool> get isAdmin$ => _isAdminCtrl.stream;
  Stream<bool> get isLocked$ => _isLockedCtrl.stream;
  Stream<String> get mapName$ => _mapNameCtrl.stream;
  Stream<Map<String, dynamic>?> get startGame$ => _startGameCtrl.stream;
  Stream<void> get kicked$ => _kickedCtrl.stream;
  Stream<String?> get roomDeleted$ => _roomDeletedCtrl.stream;

  // Listener keys to cleanly unsubscribe
  static const _evUpdatedPlayer = 'updatedPlayer';
  static const _evIsPlayerAdmin = 'isPlayerAdmin';
  static const _evIsRoomLocked = 'isRoomLocked';
  static const _evStartGame = 'startGame';
  static const _evJoinedRoom = 'joinedRoom';
  static const _evObtainRoomInfo = 'obtainRoomInfo';
  static const _evKickPlayer = 'kickPlayer';
  static const _evRoomDeleted = 'roomDeleted';

  void initialize() async {
    // Ensure connection and wait for it to complete to avoid racing emits
    await SocketService.I.connect();

    // Ensure this socket is joined to the room to receive room-scoped events
    // (ex: ServerToClientEvent.MessageReceived sent with server.to(roomId)).
    // Re-joining an already joined room is harmless on the server side.
    SocketService.I.emit('joinRoom', roomCode);

    // On reconnects, sockets lose room membership; re-join the room automatically
    SocketService.I.on('connect', (_) {
      SocketService.I.emit('joinRoom', roomCode);
    });

    SocketService.I.off(_evUpdatedPlayer);
    SocketService.I.off(_evIsPlayerAdmin);
    SocketService.I.off(_evIsRoomLocked);
    SocketService.I.off(_evStartGame);
    SocketService.I.off(_evObtainRoomInfo);
    SocketService.I.off(_evKickPlayer);
    SocketService.I.off(_evRoomDeleted);
    SocketService.I.off(_evJoinedRoom);

    // Wire listeners
    SocketService.I.on(_evUpdatedPlayer, (data) {
      final room = Map<String, dynamic>.from(data as Map);
      _updateFromRoom(room);
    });

    SocketService.I.on(_evIsPlayerAdmin, (isAdmin) {
      _isAdmin = isAdmin == true;
      _isAdminCtrl.add(_isAdmin);
    });

    SocketService.I.on(_evIsRoomLocked, (locked) {
      _isLocked = locked == true;
      _isLockedCtrl.add(_isLocked);
    });

    SocketService.I.on(_evStartGame, (data) {
      Map<String, dynamic>? room;
      if (data is Map) {
        room = Map<String, dynamic>.from(data);
        _trySetMapNameFromRoom(room);
      }
      _startGameCtrl.add(room);
    });

    SocketService.I.on(_evKickPlayer, (_) {
      if (!_hasLeftRoom) {
        leaveRoom();
      }
      _kickedCtrl.add(null);
    });

    SocketService.I.on(_evRoomDeleted, (msg) {
      if (!_hasLeftRoom) {
        leaveRoom();
      }
      _roomDeletedCtrl.add(msg is String ? msg : null);
    });

    // Joined room map name priming
    SocketService.I.once(_evJoinedRoom, (data) {
      if (data is Map) {
        _trySetMapNameFromRoom(Map<String, dynamic>.from(data));
      }
    });

    requestRoomInfo();
  }

  void requestRoomInfo() {
    SocketService.I.off(_evObtainRoomInfo);
    SocketService.I.once(_evObtainRoomInfo, (data) {
      final room = Map<String, dynamic>.from(data as Map);
      _updateFromRoom(room);
    });
    SocketService.I.emit('GetRoom', roomCode);
  }

  void changeLock(bool value) {
    _isLocked = value;
    _isLockedCtrl.add(_isLocked);
    SocketService.I.emit('changeLockRoom', value);
  }

  void startGame() {
    SocketService.I.emit('startGame');
  }

  void createBot(String behavior) {
    SocketService.I.emit('createBot', behavior);
  }

  void kick(String playerId, {required bool isBot}) {
    if (isBot) {
      SocketService.I.emit('kickBot', playerId);
    } else {
      SocketService.I.emit('kickPlayer', playerId);
    }
  }

  void leaveRoom() {
    if (_hasLeftRoom) return;
    SocketService.I.emit('leaveRoom', roomCode);
    _hasLeftRoom = true;
  }

  void dispose() {
    // Clean reconnect handler if any
    SocketService.I.off('connect');

    SocketService.I.off(_evUpdatedPlayer);
    SocketService.I.off(_evIsPlayerAdmin);
    SocketService.I.off(_evIsRoomLocked);
    SocketService.I.off(_evStartGame);
    SocketService.I.off(_evObtainRoomInfo);
    SocketService.I.off(_evKickPlayer);
    SocketService.I.off(_evRoomDeleted);
    SocketService.I.off(_evJoinedRoom);

    // Close streams
    _playersCtrl.close();
    _isAdminCtrl.close();
    _isLockedCtrl.close();
    _mapNameCtrl.close();
    _startGameCtrl.close();
    _kickedCtrl.close();
    _roomDeletedCtrl.close();
  }

  void _updateFromRoom(Map<String, dynamic> room) {
    _trySetMapNameFromRoom(room);
    final players = (room['listPlayers'] as List? ?? const []).map<LobbyPlayer>(
      (p) {
        final mp = Map<String, dynamic>.from(p as Map);
        String avatarPath = '';
        final avatar = mp['avatar'];
        if (avatar is Map) {
          avatarPath = (avatar['src'] ?? '') as String;
        } else if (avatar is String) {
          avatarPath = avatar;
        }
        final status = (mp['status'] ?? '').toString().toLowerCase();
        final behavior = (mp['behavior'] ?? 'sentient')
            .toString()
            .toLowerCase();
        return LobbyPlayer(
          id: (mp['id'] ?? '').toString(),
          name: (mp['name'] ?? '') as String,
          avatarPath: avatarPath,
          isBot: status == 'bot' || (mp['isBot'] == true),
          status: status,
          behavior: behavior,
        );
      },
    ).toList();
    _players = players;
    _playersCtrl.add(_players);
  }

  void _trySetMapNameFromRoom(Map<String, dynamic> room) {
    String mapName = '';
    final gm = room['gameMap'];
    if (gm is Map) {
      mapName = (gm['name'] ?? gm['mapName'] ?? '').toString();
    } else if (gm is String) {
      mapName = gm;
    }
    if (mapName.isEmpty && room['name'] is String) {
      mapName = room['name'] as String;
    }
    if (mapName.isNotEmpty && mapName != _mapName) {
      _mapName = mapName;
      _mapNameCtrl.add(_mapName);
    }
  }
}
