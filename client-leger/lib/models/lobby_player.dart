class LobbyPlayer {
  final String id;
  final String name;
  final String avatarPath;
  final bool isBot;
  final String status; // 'admin' | 'bot' | 'regular-player'
  final String behavior; // 'aggressive' | 'defensive' | 'sentient'

  const LobbyPlayer({
    required this.id,
    required this.name,
    required this.avatarPath,
    required this.isBot,
    required this.status,
    required this.behavior,
  });
}
