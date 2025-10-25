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
  bool _joined = false; // prevent duplicate joins per connection
  bool _connectHandlerBound = false; // prevent stacking connect handlers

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

    // Bind a single connect handler that re-joins on reconnects
    if (!_connectHandlerBound) {
      SocketService.I.on('connect', (_) {
        // On reconnection, membership is lost; allow re-join
        _joined = false;
        // Only re-join if user had joined previously
        if (!_hasLeftRoom && _joined) {
          SocketService.I.emit('joinRoom', roomCode);
        }
      });
      _connectHandlerBound = true;
    }

    // NOTE: Do not auto-join here. Call join() explicitly after the user
    // validates the room code and navigates to the waiting room.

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

    // Joined room map name priming, then request fresh room info
    SocketService.I.once(_evJoinedRoom, (data) {
      if (data is Map) {
        _trySetMapNameFromRoom(Map<String, dynamic>.from(data));
      }
      // Ask the server for full room info once membership is confirmed
      requestRoomInfo();
    });
    // If the server doesn't emit joinedRoom (edge case), we still have an
    // initial room info request below after a short delay; omitted here for simplicity
  }

  // Explicit join API to be called after room code validation.
  void join() {
    if (_hasLeftRoom) return;
    if (_joined) return; // de-dupe initial join
    SocketService.I.emit('joinRoom', roomCode);
    _joined = true;
  }

  void requestRoomInfo() {
    SocketService.I.off(_evObtainRoomInfo);
    SocketService.I.once(_evObtainRoomInfo, (data) {
      final room = Map<String, dynamic>.from(data as Map);
      _updateFromRoom(room);
    });
    // Server derives room from socket membership; no payload needed
    SocketService.I.emit('GetRoom');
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
    _joined = false;
  }

  void dispose() {
    // Remove the reconnect handler to avoid stacking across lifecycles
    if (_connectHandlerBound) {
      SocketService.I.off('connect');
      _connectHandlerBound = false;
    }

    _hasLeftRoom = true;
    _joined = false;

    SocketService.I.off(_evUpdatedPlayer);
    SocketService.I.off(_evIsPlayerAdmin);
    SocketService.I.off(_evIsRoomLocked);
    SocketService.I.off(_evStartGame);
    SocketService.I.off(_evObtainRoomInfo);
    SocketService.I.off(_evKickPlayer);
    SocketService.I.off(_evRoomDeleted);
    SocketService.I.off(_evJoinedRoom);
    // SocketService.I.off(_evMapInformation);
    // Close streams
    _playersCtrl.close();
    _isAdminCtrl.close();
    _isLockedCtrl.close();
    _mapNameCtrl.close();
    _startGameCtrl.close();
    _kickedCtrl.close();
    _roomDeletedCtrl.close();
    // _mapInformationCtrl.close();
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
