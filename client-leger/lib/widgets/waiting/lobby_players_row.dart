import 'package:flutter/material.dart';
import 'package:client_leger/models/lobby_player.dart';
import 'package:client_leger/widgets/waiting/lobby_player_card.dart';

class LobbyPlayersRow extends StatelessWidget {
  final List<LobbyPlayer> players;
  final bool isAdmin;
  final String? currentPlayerId;
  final void Function(LobbyPlayer player)? onKick;
  const LobbyPlayersRow({
    super.key,
    required this.players,
    required this.isAdmin,
    this.currentPlayerId,
    this.onKick,
  });

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return const Center(
        child: Text(
          'Aucun joueur pour le moment...',
          style: TextStyle(color: Colors.white70, fontSize: 18),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < players.length; i++) ...[
          if (i != 0) const SizedBox(width: 12),
          Expanded(
            child: LobbyPlayerCard(
              name: players[i].name.isEmpty
                  ? (players[i].isBot ? 'Bot' : 'Joueur')
                  : players[i].name,
              status: players[i].status,
              behavior: players[i].behavior,
              avatarPath: players[i].avatarPath,
              isKickVisible:
                  isAdmin &&
                  players[i].status != 'admin' &&
                  (currentPlayerId == null || players[i].id != currentPlayerId),
              onKick: onKick == null ? null : () => onKick!(players[i]),
            ),
          ),
        ],
      ],
    );
  }
}
