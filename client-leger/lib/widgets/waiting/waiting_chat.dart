import 'dart:async';

import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/models/chat_message.dart';
import 'package:client_leger/services/chat/chat_service.dart';

class WaitingChat extends StatefulWidget {
  const WaitingChat({
    super.key,
    required this.roomCode,
    required this.username,
  });
  final String roomCode;
  final String username;

  @override
  State<WaitingChat> createState() => _WaitingChatState();
}

class _WaitingChatState extends State<WaitingChat> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  String? _error;
  StreamSubscription<ChatMessage>? _subscription;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    // Real-time incoming messages via service
    ChatService.I.ensureListening();
    _subscription = ChatService.I.stream.listen((msg) {
      final isGlobal =
          msg.type.toLowerCase() == 'global' || msg.roomId == 'global';
      final isSameRoom = msg.roomId.isEmpty || msg.roomId == widget.roomCode;

      if (isGlobal || isSameRoom) {
        setState(() => _messages.add(msg));
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _error = null);
    try {
      final list = await ChatService.I.fetchHistory(
        widget.roomCode,
      ); // voir si enleve le parametre
      setState(() {
        _messages
          ..clear()
          ..addAll(list);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      setState(() => _error = 'Erreur de chargement');
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ChatService.I.send(message: text, type: 'global');
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chat',
            style: TextStyle(
              fontFamily: FontFamily.PAPYRUS,
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    )
                  : (_messages.isEmpty
                        ? const Center(
                            child: Text(
                              'Aucun message',
                              style: TextStyle(
                                color: Colors.white70,
                                fontFamily: FontFamily.PAPYRUS,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final m = _messages[index];
                              final t = TimeOfDay.fromDateTime(
                                m.timestamp.toLocal().add(
                                  const Duration(hours: 4),
                                ),
                              );
                              final time =
                                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white10,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.white24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              m.username,
                                              style: const TextStyle(
                                                color: Colors.amber,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: FontFamily.PAPYRUS,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              time,
                                              style: const TextStyle(
                                                color: Colors.white54,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          m.message,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontFamily: FontFamily.PAPYRUS,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          )),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Écrire un message...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.amber),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _send,
                icon: const Icon(Icons.send),
                label: const Text('Envoyer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
