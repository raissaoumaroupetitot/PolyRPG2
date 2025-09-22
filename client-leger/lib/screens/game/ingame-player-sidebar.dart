import 'package:flutter/material.dart';

class IngamePlayerSidebar extends StatefulWidget {
  const IngamePlayerSidebar({super.key});

  @override
  State<IngamePlayerSidebar> createState() => _IngamePlayerSidebarState();
}

class TempPlayer {
  String id;
  String name;
  String photo;
  int victories;
  String role;
  bool isActive;

  TempPlayer({
    required this.id,
    required this.name,
    required this.photo,
    required this.victories,
    this.role = 'player',
    this.isActive = false,
  });
}

class _IngamePlayerSidebarState extends State<IngamePlayerSidebar> {
  @override
  Widget build(BuildContext context) {
    List<TempPlayer> players = [
      TempPlayer(
        id: '0',
        name: 'Player 1',
        photo: 'assets/images/characters/Artemis.webp',
        victories: 2,
        role: 'admin',
        isActive: true,
      ),
      TempPlayer(
        id: '1',
        name: 'Player 2',
        photo: 'assets/images/characters/Athena.webp',
        victories: 1,
        role: 'player',
        isActive: false,
      ),
      TempPlayer(
        id: '2',
        name: 'Player 3',
        photo: 'assets/images/characters/Hermes.webp',
        victories: 0,
        role: 'player',
        isActive: false,
      ),
      TempPlayer(
        id: '3',
        name: 'Player 4',
        photo: 'assets/images/characters/Apollo.webp',
        victories: 2,
        role: 'player',
        isActive: false,
      ),
      TempPlayer(
        id: '4',
        name: 'Player 5',
        photo: 'assets/images/characters/Zeus.webp',
        victories: 1,
        role: 'player',
        isActive: false,
      ),
      TempPlayer(
        id: '5',
        name: 'Player 6',
        photo: 'assets/images/characters/Hera.webp',
        victories: 0,
        role: 'player',
        isActive: false,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: players.map((player) {
          final bool isAdmin = player.role == 'admin';

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.all(2),
            decoration: player.isActive
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color.fromRGBO(0, 0, 0, 0),
                        Color.fromRGBO(222, 207, 129, 0.3),
                        Color.fromRGBO(163, 147, 71, 0.3),
                        Color.fromRGBO(0, 0, 0, 0),
                      ],
                      stops: [0.0, 0.3, 0.7, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                player.isActive
                    ? Image.asset(
                        'assets/images/icones/golden-arrow.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      )
                    : const SizedBox(width: 40, height: 40),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isAdmin ? Colors.red : Colors.white,
                      width: 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Image.asset(
                      player.photo,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Papyrus',
                        fontWeight: FontWeight.bold,
                        color: isAdmin ? Colors.red : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${player.victories} victoire(s)',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color.fromRGBO(255, 217, 25, 1),
                        fontFamily: 'Papyrus',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
