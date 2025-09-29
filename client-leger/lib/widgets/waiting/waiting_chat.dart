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

class _WaitingChatState extends State<WaitingChat> with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocusNode = FocusNode();
  final List<ChatMessage> _messages = [];
  String? _error;
  StreamSubscription<ChatMessage>? _subscription;
  bool _loading = false;

  void _dismissKeyboard() {
    if (_inputFocusNode.hasFocus) {
      _inputFocusNode.unfocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    ChatService.I.ensureListening();
    _subscription = ChatService.I.stream.listen((msg) {
      final isGlobal =
          msg.type.toLowerCase() == 'global' || msg.roomId == 'global';
      final isForThisRoom = widget.roomCode.toLowerCase() == 'global'
          ? isGlobal
          : msg.roomId == widget.roomCode;
      if (isForThisRoom) {
        setState(() => _messages.add(msg));
        Future.delayed(const Duration(milliseconds: 40), () {
          if (mounted) _scrollToBottom(animated: true);
        });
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
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _scrollToBottom();
    });
  }

  Future<void> _loadHistory() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final list = await ChatService.I.fetchHistory(widget.roomCode);
      setState(() {
        _messages
          ..clear()
          ..addAll(list);
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      setState(() {
        _error = 'Erreur de chargement';
        _loading = false;
      });
    }
  }

  void _scrollToBottom({bool animated = false}) {
    if (!_scrollController.hasClients) return;
    final target =
        _scrollController.position.minScrollExtent; // because reverse: true
    final current = _scrollController.position.pixels;
    if ((current - target).abs() < 4) return; // already at bottom
    if (animated) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  Widget _buildMessage(ChatMessage m) {
    final now = TimeOfDay.fromDateTime(DateTime.now());
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
                    color: Color.fromRGBO(220, 204, 113, 1),
                    fontWeight: FontWeight.bold,
                    fontFamily: FontFamily.PAPYRUS,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: const TextStyle(
                    color: Color.fromRGBO(167, 167, 167, 1),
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
  }

  void _send() {
    final raw = _controller.text;
    final trimmed = raw.trim();
    // If only whitespace: keep focus and do nothing.
    if (trimmed.isEmpty) {
      // Ensure the text field keeps focus / keyboard stays open.
      if (!_inputFocusNode.hasFocus) {
        _inputFocusNode.requestFocus();
      }
      return;
    }
    if (widget.roomCode.toLowerCase() == 'global') {
      ChatService.I.sendGlobal(message: trimmed);
    } else {
      ChatService.I.sendToRoom(roomId: widget.roomCode, message: trimmed);
    }
    _controller.clear();
    // Re-request focus to keep the keyboard open after sending via done button.
    if (!_inputFocusNode.hasFocus) {
      _inputFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: Color.fromRGBO(222, 222, 222, 1), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: _dismissKeyboard,
            behavior: HitTestBehavior.translucent,
            child: Padding(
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
          ),
          Expanded(
            child: GestureDetector(
              onTap: _dismissKeyboard,
              behavior: HitTestBehavior.translucent,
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
                          ? Center(
                              child: _loading
                                  ? const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white70,
                                      ),
                                    )
                                  : const Text(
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
                                final reversedIndex =
                                    _messages.length - 1 - index;
                                return _buildMessage(_messages[reversedIndex]);
                              },
                            )),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 30, 30, 30),
            ),
            height: 100,
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: widget.compact ? 8 : 12),
            child: Row(
              children: [
                Expanded(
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
                    enabled: !widget.readOnly,
                    textInputAction: TextInputAction.send,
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
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 209, 192, 135),
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: widget.compact ? 10 : 12,
                        vertical: widget.compact ? 8 : 10,
                      ),
                    ),
                    onSubmitted: (_) => _send(),
                    onEditingComplete: () {
                      /* prevent default focus loss */
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
