class ChatMessage {
  final String id;
  final String roomId;
  final String username;
  final String message;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.username,
    required this.message,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: (j['_id'] ?? '').toString(),
    roomId: (j['roomId'] ?? '').toString(),
    username: (j['username'] ?? '').toString(),
    message: (j['message'] ?? '').toString(),
    timestamp:
        DateTime.tryParse((j['timestamp'] ?? '').toString()) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
}
