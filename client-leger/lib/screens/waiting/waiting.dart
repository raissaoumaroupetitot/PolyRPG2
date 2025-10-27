import 'dart:async';
import 'package:client_leger/screens/game/game.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/models/lobby_player.dart';
import 'package:client_leger/widgets/waiting/waiting_header.dart';
import 'package:client_leger/widgets/waiting/lobby_players_row.dart';
import 'package:client_leger/widgets/waiting/admin_controls.dart';
import 'package:client_leger/widgets/waiting/waiting_chat.dart';
import 'package:client_leger/services/waiting/waiting_room_service.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WaitingPage extends StatefulWidget {
  const WaitingPage({
    super.key,
    required this.roomCode,
    this.initialIsAdmin = false,
    this.initialSelf,
    this.initialPlayers,
    this.initialMapName,
    this.initialMode,
    this.initialAvailability,
  });

  final String roomCode;
  final bool initialIsAdmin;
  final LobbyPlayer? initialSelf;
  final List<LobbyPlayer>? initialPlayers;
  final String? initialMapName;
  final String? initialMode;
  final String? initialAvailability; // 'public' | 'friends-only'

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  late final WaitingRoomService _service;

  List<LobbyPlayer> _players = [];
  bool _isAdmin = false;
  bool _isLocked = false;
  String _mapName = '';
  String _mode = '';
  String _availability = '';
  String _username = '';
  bool _hasLeftRoom = false;

  StreamSubscription<List<LobbyPlayer>>? _playersSub;
  StreamSubscription<bool>? _adminSub;
  StreamSubscription<bool>? _lockedSub;
  StreamSubscription<String>? _mapNameSub;
  StreamSubscription<String>? _modeSub;
  StreamSubscription<String>? _availabilitySub;
  StreamSubscription<void>? _startSub;
  StreamSubscription<void>? _kickSub;
  StreamSubscription<String?>? _deletedSub;

  Future<void> _showMaxPlayersReachedDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Nombre de joueurs maximal atteint',
          style: TextStyle(
            color: Colors.red,
            fontFamily: FontFamily.PAPYRUS,
            fontWeight: FontWeight.w700,
            fontSize: 32,
          ),
        ),
        content: const Text(
          'Vous ne pouvez plus ajouter de joueurs virtuels',
          style: TextStyle(
            color: Colors.white,
            fontFamily: FontFamily.PAPYRUS,
            fontSize: 24,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  Future<String?> _openBotChoiceDialog() async {
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (ctx) {
        Widget optionCard({
          required String title,
          required String asset,
          required String description,
          required VoidCallback onTap,
          required Color accent,
        }) {
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withOpacity(0.90)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        asset,
                        height: 260,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: FontFamily.PAPYRUS,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontFamily: FontFamily.PAPYRUS,
                        fontWeight: FontWeight.w800,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
          child: FractionallySizedBox(
            widthFactor: 0.75,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Choissisez le type de joueur virtuel:',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontFamily: FontFamily.PAPYRUS,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close, color: Colors.white70),
                          tooltip: 'Fermer',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: optionCard(
                            title: 'Défensif',
                            asset: 'assets/images/objects/helm-of-darkness.jpg',
                            description:
                                ' Tendance à fuir d\'un combat s\'il est blessé.\nS\'engage moins dans les combats et favorise les items donnant un avantage en défense et PV maximal  ',
                            onTap: () => Navigator.of(ctx).pop('defensive'),
                            accent: Colors.lightBlueAccent,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: optionCard(
                            title: 'Aggressif',
                            asset: 'assets/images/objects/zeus-lightning.jpg',
                            description:
                                ' Tendance à chercher la bataille et ne tentera jamais de fuir.\nFavorise les confrontations ainsi que les items qui donnent un avantage en attaque et rapidité ',
                            onTap: () => Navigator.of(ctx).pop('aggressive'),
                            accent: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _onAddBotPressed() async {
    if (_service.isLobbyFull) {
      await _showMaxPlayersReachedDialog();
      return;
    }
    final choice = await _openBotChoiceDialog();
    if (choice == null) return; // cancelled
    if (_service.isLobbyFull) {
      await _showMaxPlayersReachedDialog();
      return;
    }
    _service.createBot(choice);
  }

  void _bindToService() {
    _playersSub = _service.players$.listen((players) {
      if (mounted) setState(() => _players = players);
    });
    _adminSub = _service.isAdmin$.listen((v) {
      if (mounted) setState(() => _isAdmin = v);
    });
    _lockedSub = _service.isLocked$.listen((v) {
      if (mounted) setState(() => _isLocked = v);
    });
    _mapNameSub = _service.mapName$.listen((name) {
      if (mounted) setState(() => _mapName = name);
    });
    _startSub = _service.startGame$.listen((room) {
      if (!mounted) return;
      _service.dispose();
      final gameRoomService = GameRoomService();
      gameRoomService.initialize();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) {
            return Game(
              room: room,
              accesCode: widget.roomCode,
              gameRoomService: gameRoomService,
            );
          },
        ),
      );
    });

    _modeSub = _service.mode$.listen((m) {
      if (mounted) setState(() => _mode = m);
    });
    _availabilitySub = _service.availability$.listen((a) {
      if (mounted) setState(() => _availability = a);
    });

    _kickSub = _service.kicked$.listen((_) async {
      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Exclu',
              style: TextStyle(
                color: Colors.red,
                fontFamily: FontFamily.PAPYRUS,
              ),
            ),
            content: const Text(
              'Vous avez été exclu de la salle d\'attente.',
              style: TextStyle(
                color: Colors.white,
                fontFamily: FontFamily.PAPYRUS,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK', style: TextStyle(color: Colors.amber)),
              ),
            ],
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
    _deletedSub = _service.roomDeleted$.listen((msg) async {
      if (mounted) {
        final text = (msg != null && msg.isNotEmpty)
            ? msg
            : 'La partie a été annulée. Vous serez redirigés vers le menu principal.';
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Partie annulée',
              style: TextStyle(
                color: Colors.red,
                fontFamily: FontFamily.PAPYRUS,
              ),
            ),
            content: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: FontFamily.PAPYRUS,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK', style: TextStyle(color: Colors.amber)),
              ),
            ],
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _service = WaitingRoomService(widget.roomCode);
    _isAdmin = widget.initialIsAdmin;
    // Seed players immediately if provided
    if (widget.initialPlayers != null && widget.initialPlayers!.isNotEmpty) {
      final byId = {for (final p in widget.initialPlayers!) p.id: p};
      if (widget.initialSelf != null) {
        byId[widget.initialSelf!.id] = widget.initialSelf!;
      }
      _players = byId.values.toList();
    } else if (widget.initialSelf != null) {
      _players = [widget.initialSelf!];
    }
    if (widget.initialMapName != null && widget.initialMapName!.isNotEmpty) {
      _mapName = widget.initialMapName!;
    }
    if (widget.initialMode != null && widget.initialMode!.isNotEmpty) {
      _mode = widget.initialMode!;
    }
    if (widget.initialAvailability != null &&
        widget.initialAvailability!.isNotEmpty) {
      _availability = widget.initialAvailability!;
    }
    _initializeUsername();
    _service.seedInitialInfo(
      mapName: _mapName,
      mode: _mode,
      availability: _availability,
    );
    _service.initialize();
    _bindToService();
    _service.requestRoomInfo();
  }

  Future<void> _initializeUsername() async {
    final profile = await AuthService().getCurrentUserProfile();
    final user = FirebaseAuth.instance.currentUser;
    final name = profile?.username ?? user?.email ?? 'Player';
    if (mounted) setState(() => _username = name);
  }

  @override
  void dispose() {
    // Cancel subscriptions
    _playersSub?.cancel();
    _adminSub?.cancel();
    _lockedSub?.cancel();
    _mapNameSub?.cancel();
    _modeSub?.cancel();
    _availabilitySub?.cancel();
    _startSub?.cancel();
    _kickSub?.cancel();
    _deletedSub?.cancel();
    // Inform server if user leaves the waiting page
    if (!_hasLeftRoom) {
      _service.leaveRoom();
      _hasLeftRoom = true;
    }
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!_hasLeftRoom) {
          _service.leaveRoom();
          _hasLeftRoom = true;
        }
        return true; // allow pop after notifying server
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/backgrounds/title_page_bgd13.jpg',
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        if (!_hasLeftRoom) {
                          _service.leaveRoom();
                          _hasLeftRoom = true;
                        }
                        Navigator.of(context).maybePop();
                      },
                    ),
                    backgroundColor: Colors.grey.withOpacity(0.7),
                    title: Text(
                      'Salle d\'attente',
                      style: TextStyle(
                        fontFamily: FontFamily.PAPYRUS,
                        color: Colors.white,
                        fontSize: 32,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    elevation: 0,
                  ),
                  WaitingHeader(
                    roomCode: widget.roomCode,
                    mapName: _mapName,
                    mode: _mode,
                    availability: _availability,
                    showBotAction: _isAdmin,
                    onAddBot: _onAddBotPressed,
                    isLocked: _isLocked,
                    canToggleLock: _isAdmin,
                    onLockChanged: _isAdmin
                        ? (v) async {
                            final ok = _service.changeLock(v);
                            if (!ok) {
                              await showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: Colors.grey[900],
                                  title: const Text(
                                    'Capacité maximale atteinte',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontFamily: FontFamily.PAPYRUS,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  content: const Text(
                                    "La salle a déjà atteint la capacité maximale. Vous ne pouvez pas la déverrouiller tant qu'elle est pleine.",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: FontFamily.PAPYRUS,
                                      fontSize: 24,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text(
                                        'OK',
                                        style: TextStyle(color: Colors.amber),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          }
                        : null,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left chat panel
                          Flexible(
                            flex: 3,
                            child: SizedBox(
                              height: double.infinity,
                              child: WaitingChat(
                                roomCode: widget.roomCode,
                                username: _username,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Right players cards area
                          Expanded(
                            flex: 7,
                            child: LobbyPlayersRow(
                              players: _players,
                              isAdmin: _isAdmin,
                              currentPlayerId: SocketService.I.id,
                              onKick: (player) {
                                // Admin kicks target; avoid self
                                if (player.id == SocketService.I.id) return;
                                _service.kick(player.id, isBot: player.isBot);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isAdmin)
                    AdminControls(onStartGame: () => _service.startGame()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
