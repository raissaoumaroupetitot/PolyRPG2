import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/models/chat_message.dart';
import 'package:client_leger/services/chat/chat_service.dart';
import 'package:client_leger/utils/theme/theme_config.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:client_leger/services/chat/chat_unread_service.dart';
import 'package:easy_localization/easy_localization.dart';

class WaitingChat extends StatefulWidget {
  const WaitingChat({
    super.key,
    required this.roomCode,
    required this.username,
    this.autofocus = false,
    this.readOnly = false,
    this.showHeader = true,
    this.compact = false,
    this.reactionsGrid = false,
    this.reactionsGridColumns = 2,
  });

  final String roomCode;
  final String username;
  final bool autofocus;
  final bool readOnly;
  final bool showHeader;
  final bool compact;
  final bool reactionsGrid;
  final int reactionsGridColumns;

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
  final List<String> _reactions = const ['😀', '🔥', '👍', '❤️'];
  String _selectedReaction = '😀';
  String? _lastOwnMessage; // last message user sent
  late String _activeChannel; // 'global' or widget.roomCode
  bool _isLoadingHistory = false;
  final List<ChatMessage> _pendingWhileLoading = [];
  StreamSubscription<UserAccelerometerEvent>? _accelSub;
  static const double _shakeThreshold = 1.0; // higher means stronger shake
  static const int _shakeDebounceMs = 1300; // avoid repeated motions
  static const int _shakeBeforeReset = 5; // higher means longer motion
  static const double _splitFactor = 1.5; // higher means stricter X/Y motion
  static const double _reversalFactor = 0.7;
  DateTime _lastShakeTime = DateTime.fromMillisecondsSinceEpoch(0);
  double _recentMaxX = 0;
  double _recentMaxY = 0;
  int _samplesSinceReset = 0;
  int _signChangesX = 0;
  int _signChangesY = 0;
  double? _lastSampleX;
  double? _lastSampleY;
  int? _firstSignChangeSampleX; // when first horizontal sign change occurred
  int? _firstSignChangeSampleY; // when first vertical sign change occurred

  void _dismissKeyboard() {
    if (_inputFocusNode.hasFocus) {
      _inputFocusNode.unfocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _activeChannel = widget.roomCode;
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    ChatUnreadService.I.init();
    ChatUnreadService.I.setReadingGlobal(
      _activeChannel.toLowerCase() == 'global',
    );

    ChatService.I.ensureListening();
    _subscription = ChatService.I.stream.listen((msg) {
      final isGlobal =
          msg.type.toLowerCase() == 'global' || msg.roomId == 'global';
      final isForActiveChannel = _activeChannel.toLowerCase() == 'global'
          ? isGlobal
          : msg.roomId == _activeChannel;
      if (isForActiveChannel) {
        if (_isLoadingHistory) {
          _pendingWhileLoading.add(msg);
        } else {
          setState(() => _messages.add(msg));
        }
        if (msg.username == widget.username) {
          _lastOwnMessage = msg.message;
        }
        Future.delayed(const Duration(milliseconds: 40), () {
          if (mounted) _scrollToBottom(animated: true);
        });
      }
    });
    _startShakeListener();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _subscription?.cancel();
    _inputFocusNode.dispose();
    _accelSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    ChatUnreadService.I.setReadingGlobal(false);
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
      _isLoadingHistory = true;
    });
    try {
      final list = await ChatService.I.fetchHistory(_activeChannel);
      setState(() {
        _messages
          ..clear()
          ..addAll(list);
        if (_pendingWhileLoading.isNotEmpty) {
          _pendingWhileLoading.sort(
            (a, b) => a.timestamp.compareTo(b.timestamp),
          );
          _messages.addAll(_pendingWhileLoading);
          _pendingWhileLoading.clear();
        }
        _loading = false;
        _isLoadingHistory = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      setState(() {
        _error = 'Erreur de chargement';
        _loading = false;
        _isLoadingHistory = false;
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

  Widget _buildMessage(ChatMessage m, ThemePalette palette) {
    final time =
        '${m.timestamp.toLocal().hour.toString().padLeft(2, '0')}:'
        '${m.timestamp.toLocal().minute.toString().padLeft(2, '0')}:'
        '${m.timestamp.toLocal().second.toString().padLeft(2, '0')}';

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
                  style: TextStyle(
                    color: palette.primary,
                    fontWeight: FontWeight.bold,
                    fontFamily: FontFamily.PAPYRUS,
                    fontSize: 16,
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
                fontSize: 15,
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
    if (_activeChannel.toLowerCase() == 'global') {
      ChatService.I.sendGlobal(message: trimmed);
    } else {
      ChatService.I.sendToRoom(roomId: _activeChannel, message: trimmed);
    }
    _lastOwnMessage = trimmed;
    _controller.clear();
    // Re-request focus to keep the keyboard open after sending via done button.
    if (!_inputFocusNode.hasFocus) {
      _inputFocusNode.requestFocus();
    }
  }

  void _sendReaction() {
    final msg = _selectedReaction;
    if (_activeChannel.toLowerCase() == 'global') {
      ChatService.I.sendGlobal(message: msg);
    } else {
      ChatService.I.sendToRoom(roomId: _activeChannel, message: msg);
    }
    _lastOwnMessage = msg;
  }

  void _resendLastMessage() {
    final last = _lastOwnMessage;
    if (last == null || last.trim().isEmpty) return;
    if (_activeChannel.toLowerCase() == 'global') {
      ChatService.I.sendGlobal(message: last);
    } else {
      ChatService.I.sendToRoom(roomId: _activeChannel, message: last);
    }
  }

  void _onChannelChanged(String value) {
    if (value == _activeChannel) return;
    setState(() {
      _activeChannel = value;
      _loading = true;
      _isLoadingHistory = true;
      _messages.clear();
      _pendingWhileLoading.clear();
    });
    ChatUnreadService.I.setReadingGlobal(value.toLowerCase() == 'global');
    _loadHistory();
  }

  String _channelDisplayLabel(String value) {
    if (value.toLowerCase() == 'global') return 'CHAT.GENERAL';
    return 'WAITING_PAGE.TITLE';
  }

  void _startShakeListener() {
    _accelSub = userAccelerometerEvents.listen((event) {
      final ax = event.x;
      final ay = event.y;
      _recentMaxX = ax.abs() > _recentMaxX ? ax.abs() : _recentMaxX;
      _recentMaxY = ay.abs() > _recentMaxY ? ay.abs() : _recentMaxY;

      const double _minDeltaForReversal =
          0.1; // small guard against sensor noise
      if (_lastSampleX != null) {
        final prevSign = _lastSampleX! >= 0 ? 1 : -1;
        final newSign = ax >= 0 ? 1 : -1;
        if (newSign != prevSign &&
            (ax - _lastSampleX!).abs() > _minDeltaForReversal) {
          _signChangesX++;
          _firstSignChangeSampleX ??= _samplesSinceReset;
        }
      }
      if (_lastSampleY != null) {
        final prevSign = _lastSampleY! >= 0 ? 1 : -1;
        final newSign = ay >= 0 ? 1 : -1;
        if (newSign != prevSign &&
            (ay - _lastSampleY!).abs() > _minDeltaForReversal) {
          _signChangesY++;
          _firstSignChangeSampleY ??= _samplesSinceReset;
        }
      }
      _lastSampleX = ax;
      _lastSampleY = ay;

      _samplesSinceReset++;
      if (_samplesSinceReset >= _shakeBeforeReset) {
        final now = DateTime.now();
        final elapsed = now.difference(_lastShakeTime).inMilliseconds;
        if (elapsed > _shakeDebounceMs) {
          final dominantY =
              _recentMaxY > _shakeThreshold &&
              _recentMaxY > _recentMaxX * _splitFactor &&
              _signChangesY > 0 &&
              _firstSignChangeSampleY != null &&
              _firstSignChangeSampleY! <=
                  (_shakeBeforeReset * _reversalFactor).floor();
          final dominantX =
              _recentMaxX > _shakeThreshold &&
              _recentMaxX > _recentMaxY * _splitFactor &&
              _signChangesX > 0 &&
              _firstSignChangeSampleX != null &&
              _firstSignChangeSampleX! <=
                  (_shakeBeforeReset * _reversalFactor).floor();
          if (dominantY) {
            _lastShakeTime = now;
            _resendLastMessage();
          } else if (dominantX) {
            _lastShakeTime = now;
            _sendReaction();
          }
        }
        _recentMaxX = 0;
        _recentMaxY = 0;
        _samplesSinceReset = 0;
        _signChangesX = 0;
        _signChangesY = 0;
        _lastSampleX = null;
        _lastSampleY = null;
        _firstSignChangeSampleX = null;
        _firstSignChangeSampleY = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ThemedBackground(
      child: Container(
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
                      Row(
                        children: [
                          // Text(
                          //   'Clavardage',
                          //   style: TextStyle(
                          //     fontFamily: FontFamily.PAPYRUS,
                          //     color: Colors.white,
                          //     fontSize: 22,
                          //     fontWeight: FontWeight.w700,
                          //     decoration: TextDecoration.underline,
                          //   ),
                          // ),
                          const SizedBox(width: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: DropdownButton<String>(
                                  value:
                                      _activeChannel.toLowerCase() == 'global'
                                      ? 'global'
                                      : widget.roomCode,
                                  dropdownColor: const Color(0xFF2C2C2C),
                                  iconEnabledColor: Colors.white,
                                  iconSize: 18,
                                  isDense: true,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: FontFamily.PAPYRUS,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  items:
                                      <String>[
                                        widget.roomCode, // waiting room
                                        'global', // general
                                      ].map((value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                            _channelDisplayLabel(value).tr(),
                                          ),
                                        );
                                      }).toList(),
                                  onChanged: (value) {
                                    if (value != null) _onChannelChanged(value);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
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
                                    : Text(
                                        'CHAT.NO_MSG'.tr(),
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
                                  return ValueListenableBuilder<ThemePalette>(
                                    valueListenable: ThemeConfig.palette,
                                    builder: (context, palette, _) =>
                                        _buildMessage(
                                          _messages[reversedIndex],
                                          palette,
                                        ),
                                  );
                                },
                              )),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: ValueListenableBuilder<ThemePalette>(
                valueListenable: ThemeConfig.palette,
                builder: (context, palette, _) => Container(
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 30, 30, 30),
                  ),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 8 : 12,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 70),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (!widget.reactionsGrid)
                          Wrap(
                            spacing: 4,
                            children: _reactions.map((r) {
                              final selected = r == _selectedReaction;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedReaction = r),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? palette.primary.withValues(
                                            alpha: 0.25,
                                          )
                                        : Colors.black45,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: selected
                                          ? palette.primary
                                          : Colors.white24,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    r,
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                              );
                            }).toList(),
                          )
                        else
                          SizedBox(
                            width: 80,
                            height: 88,
                            child: GridView.count(
                              crossAxisCount: widget.reactionsGridColumns,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              children: _reactions.map((r) {
                                final selected = r == _selectedReaction;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedReaction = r),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? palette.primary.withValues(
                                              alpha: 0.25,
                                            )
                                          : Colors.black45,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? palette.primary
                                            : Colors.white24,
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: Text(
                                      r,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        const SizedBox(width: 8),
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
                            maxLength: 200,
                            decoration: InputDecoration(
                              hintText: 'CHAT.TITLE'.tr(),
                              hintStyle: TextStyle(
                                color: palette.primary,
                                fontFamily: FontFamily.PAPYRUS,
                                fontWeight: FontWeight.bold,
                              ),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.25),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide: const BorderSide(
                                  color: Colors.white24,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide: const BorderSide(
                                  color: Colors.white24,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(50),
                                borderSide: BorderSide(color: palette.primary),
                              ),
                              counterText: "",
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: widget.compact ? 10 : 12,
                                vertical: widget.compact ? 8 : 10,
                              ),
                            ),
                            onSubmitted: (_) => _send(),
                            onEditingComplete: () {},
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
