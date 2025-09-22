import 'dart:async';
import 'dart:convert';

import 'package:client_leger/models/chat_message.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' as dotenv;
import 'package:http/http.dart' as http;

class ChatService {
  ChatService._();
  static final ChatService I = ChatService._();

  final _controller = StreamController<ChatMessage>.broadcast();
  Stream<ChatMessage> get stream => _controller.stream;

  bool _listening = false;

  void ensureListening() {
    if (_listening) return;
    SocketService.I.on('messageReceived', (data) {
      try {
        if (data is Map) {
          final m = Map<String, dynamic>.from(data);
          final msg = ChatMessage(
            id: (m['_id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
            roomId: (m['roomId'] ?? '').toString(),
            username: (m['username'] ?? '').toString(),
            message: (m['message'] ?? '').toString(),
            timestamp:
                DateTime.tryParse((m['timestamp'] ?? '').toString()) ??
                DateTime.now().toUtc(),
          );
          _controller.add(msg);
        }
      } catch (_) {}
    });
    _listening = true;
  }

  Future<List<ChatMessage>> fetchHistory(String roomCode) async {
    final raw = dotenv.dotenv.env['SERVER_URL'] ?? 'http://localhost:3000';
    final base = raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
    final uri = Uri.parse(
      '$base/api/chat',
    ).replace(queryParameters: {'roomCode': roomCode});
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final data = json.decode(res.body) as List;
    final list =
        data
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }

  void send({required String username, required String message}) {
    final payload = {
      'username': username,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    };
    SocketService.I.emit('sendMessages', payload);
  }

  void dispose() {
    _controller.close();
    // Note: leaving socket listener registered for app lifetime
  }
}
