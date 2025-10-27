import 'package:client_leger/services/feedback/feedback_service.dart';
import 'package:client_leger/services/join_game/join_game_service.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/models/lobby_player.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/buttons/game-code-button.dart';
import 'package:client_leger/widgets/forms/character-forms.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/screens/waiting/waiting.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/screens/shop/shop.dart';

class JoinSession extends StatefulWidget {
  @override
  State<JoinSession> createState() => _JoinSessionState();
}

class _JoinSessionState extends State<JoinSession> {
  final String joinSessionTitle = 'Joindre une partie';
  final String buttonText = 'Joindre';
  final String enterCodeText = 'Entrez le code de la partie';
  final double titleFontSize = 35.0;
  final double textFontSize = 25.0;
  final double centerHeight = 320;
  final TextEditingController codeController = TextEditingController();
  final JoinGameService _joinService = JoinGameService();
  String? _selectedAvatar;
  Map<String, int> _playerStats = {
    'speed': 4,
    'life': 4,
    'attack': 4,
    'defense': 4,
  };

  @override
  void initState() {
    super.initState();
    _joinService.connect();
  }

  Future<bool> _openCharacterForm({
    Set<String> disabledNames = const {},
  }) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CharacterForms(
        disabledAvatarNames: disabledNames,
        onSelectAvatar: (avatarPath) {
          _selectedAvatar = avatarPath;
          _joinService.selectCharacter(avatarPath);
        },
        onConfirm:
            ({
              required String name,
              required String avatarPath,
              required Map<String, int> stats,
            }) {
              _selectedAvatar = avatarPath;
              _playerStats = stats;
            },
      ),
    );
    if (result == null) return false; // user cancelled
    _selectedAvatar = result['avatarPath'] as String? ?? _selectedAvatar;
    _playerStats = Map<String, int>.from(
      result['stats'] as Map? ?? _playerStats,
    );
    return true;
  }

  void _onJoinPressed() {
    if (!SocketService.I.isConnected) {
      FeedbackService.show(
        context,
        "Connexion au serveur en cours... Réessayez dans un instant.",
      );
      return;
    }
    final code = codeController.text.trim();
    _joinService.handleJoinGame(context, code, (room, message) async {
      if (room != null) {
        final disabledNames = room.availableAvatars
            .where((a) => (a['isTaken'] ?? false) == true)
            .map((a) => (a['name'] ?? '').toString().toLowerCase())
            .toSet();

        final confirmed = await _openCharacterForm(
          disabledNames: disabledNames,
        );
        if (!confirmed) {
          _joinService.leaveRoom(room.roomId);
          return;
        }

        final profile = await AuthService().getCurrentUserProfile();
        final firebaseUser = FirebaseAuth.instance.currentUser;
        final username = profile?.username ?? firebaseUser?.email ?? 'Player';

        final player = Player(
          name: username,
          avatar: _selectedAvatar!,
          stats: _playerStats,
        );

        _joinService.joinLobby(
          context,
          roomId: room.roomId,
          player: player,
          onNavigateToLobby: () {
            SocketService.I.off('obtainRoomInfo');
            SocketService.I.once('obtainRoomInfo', (data) {
              final roomMap = Map<String, dynamic>.from(data as Map);
              final players = LobbyPlayer.fromRoom(roomMap);

              String initialMapName = '';
              String initialMode = '';
              String initialAvailability = '';
              final gm = roomMap['gameMap'];
              if (gm is Map) {
                initialMapName = (gm['name'] ?? gm['mapName'] ?? '').toString();
                initialMode = (gm['mode'] ?? '').toString();
              } else if (gm is String) {
                initialMapName = gm;
              }
              final av = roomMap['gameAvailability'];
              if (av is String) initialAvailability = av;

              final selfId = SocketService.I.id ?? '';
              final initialSelf = LobbyPlayer(
                id: selfId,
                name: username,
                avatarPath: _selectedAvatar ?? '',
                isBot: false,
                status: 'regular-player',
                behavior: 'sentient',
              );

              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WaitingPage(
                      roomCode: room.roomId,
                      initialIsAdmin: false,
                      initialSelf: initialSelf,
                      initialPlayers: players,
                      initialMapName: initialMapName,
                      initialMode: initialMode,
                      initialAvailability: initialAvailability,
                    ),
                  ),
                );
              }
            });
            SocketService.I.emit('GetRoom');
          },
        );
      } else if (message.isNotEmpty) {
        FeedbackService.show(context, message);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              children: [
                AppHeader(
                  title: joinSessionTitle,
                  onBack: () => Navigator.of(context).maybePop(),
                  onTapSettings: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    );
                  },
                  onTapShop: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ShopPage()),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Divider(color: Colors.white70),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(60.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            enterCodeText,
                            style: TextStyle(
                              fontSize: textFontSize,
                              fontFamily: FontFamily.PAPYRUS,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          GameCodeButton(controller: codeController),
                          SizedBox(height: 27.0),
                          ElevatedButton(
                            onPressed: _onJoinPressed,
                            child: Text(
                              buttonText,
                              style: TextStyle(
                                fontFamily: FontFamily.PAPYRUS,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: textFontSize,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
