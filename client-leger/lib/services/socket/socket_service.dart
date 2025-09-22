import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  SocketService._();
  static final SocketService I = SocketService._();

  IO.Socket? _socket;

  void connect() {
    if (_socket != null && _socket!.connected) return;
    final raw = dotenv.env['SERVER_URL'] ?? 'http://localhost:3000';
    final uri = Uri.parse(raw);
    final origin =
        '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
    final path = (uri.path.isEmpty || uri.path == '/')
        ? '/socket.io'
        : uri.path;

    final opts = IO.OptionBuilder()
        .setTransports(['websocket', 'polling'])
        .setPath(path)
        .enableAutoConnect()
        .build();

    _socket = IO.io(origin, opts);
    _socket!.connect();

    _socket!.on('connect', (_) => _log('Socket connected'));
    _socket!.on('connect_error', (err) => _log('connect_error: $err'));
    _socket!.on('error', (err) => _log('error: $err'));
    _socket!.on('disconnect', (reason) => _log('disconnected: $reason'));
  }

  bool get isConnected => _socket?.connected ?? false;
  String? get id => _socket?.id;
  void emit(String event, [dynamic data]) => _socket?.emit(event, data);
  void on(String event, Function(dynamic) handler) =>
      _socket?.on(event, handler);
  void once(String event, Function(dynamic) handler) =>
      _socket?.once(event, handler);
  void off(String event) => _socket?.off(event);

  void _log(String msg) {
    if (kDebugMode) {
      print('[SocketService] $msg');
    }
  }
}
