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
    this.autofocus = false,
    this.readOnly = false,
    this.showHeader = true,
    this.compact = false,
  });

  final String roomCode;
  final String username;
  final bool autofocus;
  final bool readOnly;
  final bool showHeader;
  final bool compact;

  @override
  State<WaitingChat> createState() => _WaitingChatState();
}

class _WaitingChatState extends State<WaitingChat>
    with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocusNode = FocusNode();
  final List<ChatMessage> _messages = [];
  final bool _isReversed = true;
  String? _error;
  StreamSubscription<ChatMessage>? _subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToBottom(animated: false),
    );
    ChatService.I.ensureListening();
    _subscription = ChatService.I.stream.listen((msg) {
      final isGlobal =
          msg.type.toLowerCase() == 'global' || msg.roomId == 'global';
      final isForThisRoom = widget.roomCode.toLowerCase() == 'global'
          ? isGlobal
          : msg.roomId == widget.roomCode;
      if (isForThisRoom) {
        setState(() => _messages.add(msg));
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });
    _inputFocusNode.addListener(() {
      if (_inputFocusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToBottom(animated: false),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _subscription?.cancel();
    _inputFocusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToBottom(animated: false),
    );
  }

  Future<void> _loadHistory() async {
    setState(() => _error = null);
    try {
      final list = await ChatService.I.fetchHistory(widget.roomCode);
      setState(() {
        _messages
          ..clear()
          ..addAll(list);
      });
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToBottom(animated: false),
      );
    } catch (e) {
      setState(() => _error = 'Erreur de chargement');
    }
  }

  void _scrollToBottom({bool animated = false}) {
    if (_scrollController.hasClients) {
      final target = _isReversed
          ? _scrollController.position.minScrollExtent
          : _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    }
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (widget.roomCode.toLowerCase() == 'global') {
      ChatService.I.sendGlobal(message: text);
    } else {
      ChatService.I.sendToRoom(roomId: widget.roomCode, message: text);
    }
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(
            color: Color.fromRGBO(222, 222, 222, 1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(widget.compact ? 8 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.showHeader) ...[
                  Text(
                    'Clavardage',
                    style: TextStyle(
                      fontFamily: FontFamily.PAPYRUS,
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  SizedBox(height: widget.compact ? 4 : 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 8 : 12,
                vertical: widget.compact ? 6 : 8,
              ),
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
                          reverse: true,
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final reversedIndex = _messages.length - 1 - index;
                            final m = _messages[reversedIndex];
                            final t = TimeOfDay.fromDateTime(DateTime.now());
                            final time =
                                '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          m.username,
                                          style: const TextStyle(
                                            color: Color.fromRGBO(
                                              220,
                                              204,
                                              113,
                                              1,
                                            ),
                                            fontWeight: FontWeight.bold,
                                            fontFamily: FontFamily.PAPYRUS,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          time,
                                          style: const TextStyle(
                                            color: Color.fromRGBO(
                                              167,
                                              167,
                                              167,
                                              1,
                                            ),
                                            fontWeight: FontWeight.bold,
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
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )),
            ),
          ),
          Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 30, 30, 30),
              ),
              height: 100,
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 8 : 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: IgnorePointer(
                      ignoring: widget.readOnly,
                      child: ExcludeFocus(
                        excluding: widget.readOnly,
                        child: Focus(
                          canRequestFocus: !widget.readOnly,
                          child: TextField(
                            controller: _controller,
                            focusNode: _inputFocusNode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: FontFamily.PAPYRUS,
                              fontWeight: FontWeight.bold,
                            ),
                            autofocus: widget.autofocus,
                            readOnly: widget.readOnly,
                            decoration: InputDecoration(
                              hintText: 'Écrire un message...',
                              hintStyle: const TextStyle(
                                color: Color.fromARGB(255, 209, 192, 135),
                                fontFamily: FontFamily.PAPYRUS,
                                fontWeight: FontWeight.bold,
                              ),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.25),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide:
                                    const BorderSide(color: Colors.white24),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide:
                                    const BorderSide(color: Colors.white24),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide: const BorderSide(
                                    color: Color.fromARGB(255, 209, 192, 135)),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: widget.compact ? 10 : 12,
                                vertical: widget.compact ? 8 : 10,
                              ),
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // if (widget.compact)
                  //   IconButton(
                  //     onPressed: _send,
                  //     icon: const Icon(Icons.send, color: Colors.white),
                  //     tooltip: 'Envoyer',
                  //   )
                  // else
                  //   ElevatedButton.icon(
                  //     onPressed: _send,
                  //     icon: const Icon(Icons.send),
                  //     label: const Text('Envoyer'),
                  //   ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}