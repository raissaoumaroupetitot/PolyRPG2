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

  factory LobbyPlayer.fromServer(Map<String, dynamic> mp) {
    String avatarPath = '';
    final avatar = mp['avatar'];
    if (avatar is Map) {
      avatarPath = (avatar['src'] ?? '') as String;
    } else if (avatar is String) {
      avatarPath = avatar;
    }
    final status = (mp['status'] ?? '').toString().toLowerCase();
    final behavior = (mp['behavior'] ?? 'sentient').toString().toLowerCase();
    return LobbyPlayer(
      id: (mp['id'] ?? '').toString(),
      name: (mp['name'] ?? '') as String,
      avatarPath: avatarPath,
      isBot: status == 'bot' || (mp['isBot'] == true),
      status: status,
      behavior: behavior,
    );
  }

  static List<LobbyPlayer> fromRoom(Map<String, dynamic> room) {
    final list = room['listPlayers'] as List? ?? const [];
    return list
        .map((p) => LobbyPlayer.fromServer(Map<String, dynamic>.from(p as Map)))
        .toList();
  }
}
