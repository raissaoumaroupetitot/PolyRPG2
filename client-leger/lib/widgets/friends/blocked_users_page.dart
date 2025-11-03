import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:client_leger/services/friends/friends-service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/utils/theme/theme_config.dart';
import 'package:client_leger/widgets/dialogs/app_dialogs.dart';
import 'package:flutter/material.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  final FriendService _friend = FriendService();
  bool _listenersBound = false;
  bool _loading = true;
  List<Map<String, dynamic>> _blockedUsers = [];
  Timer? _refreshDebounce;

  @override
  void initState() {
    super.initState();
    if (!_listenersBound) _bindSocketListeners();
    _friend.getBlockedUsers();
  }

  void _bindSocketListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    _friend.socket.on('blockedUsers', (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          _blockedUsers = list;
          _loading = false;
        });
      } catch (_) {
        setState(() {
          _blockedUsers = [];
          _loading = false;
        });
      }
    });

    _friend.socket.on('userUnblocked', (_) {
      _scheduleRefresh();
    });
    _friend.socket.on('userBlocked', (_) {
      _scheduleRefresh();
    });

    _friend.socket.on('errorMessage', (msg) {
      if (!mounted) return;
      final text = msg?.toString() ?? '';
      if (text.toLowerCase().contains('bloqu')) {
        _showErrorSnackBar(text);
      }
    });
  }

  void _scheduleRefresh({Duration delay = const Duration(milliseconds: 400)}) {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(delay, () {
      _friend.getBlockedUsers();
    });
  }

  void _showErrorSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: FontFamily.PAPYRUS,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _onUnblock(Map<String, dynamic> user) async {
    final uid = (user['uid'] ?? '').toString();
    final username = (user['username'] ?? 'Inconnu').toString();
    if (uid.isEmpty) return;

    final confirmed = await AppDialogs.showConfirm(
      context: context,
      title: 'Confirmation',
      message: "Voulez-vous débloquer $username ?",
    );
    if (!confirmed) return;

    if (!mounted) return;
    setState(() {
      _blockedUsers.removeWhere((e) => (e['uid'] ?? '') == uid);
    });
    _friend.unblockUser(uid);
  }

  @override
  void dispose() {
    _friend.socket.off('blockedUsers');
    _friend.socket.off('userUnblocked');
    _friend.socket.off('userBlocked');
    _friend.socket.off('errorMessage');
    _refreshDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemePalette>(
      valueListenable: ThemeConfig.palette,
      builder: (context, palette, _) {
        final Color flatBg = Color.alphaBlend(
          palette.primary.withOpacity(0.08),
          palette.secondaryVeryDark.withOpacity(0.95),
        );
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: palette.secondaryDark.withOpacity(0.95),
            iconTheme: IconThemeData(color: palette.mainTextColor),
            title: Text(
              'Usagers bloqués',
              style: TextStyle(
                color: palette.mainTextColor,
                fontFamily: FontFamily.PAPYRUS,
                fontWeight: FontWeight.bold,
              ),
            ),
            elevation: 0,
          ),
          body: Container(
            color: flatBg,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white70),
                  )
                : (_blockedUsers.isEmpty)
                ? const Center(
                    child: Text(
                      'Aucun usager bloqué',
                      style: TextStyle(
                        color: Colors.white54,
                        fontFamily: FontFamily.PAPYRUS,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: _blockedUsers.length,
                    itemBuilder: (context, index) {
                      final u = _blockedUsers[index];
                      final username = (u['username'] ?? 'Inconnu').toString();
                      final avatarUrl = (u['avatarURL'] ?? '').toString();
                      final isNetwork =
                          avatarUrl.startsWith('http://') ||
                          avatarUrl.startsWith('https://');
                      final ImageProvider<Object>? imageProvider = isNetwork
                          ? CachedNetworkImageProvider(avatarUrl)
                          : (avatarUrl.isNotEmpty
                                ? AssetImage(avatarUrl)
                                : null);

                      return Container(
                        decoration: BoxDecoration(
                          color: palette.secondaryVeryDark.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundImage: imageProvider,
                              backgroundColor: Colors.black12,
                              onBackgroundImageError: (_, __) {},
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                username,
                                style: TextStyle(
                                  color: palette.mainTextColor,
                                  fontFamily: FontFamily.PAPYRUS,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Débloquer',
                              icon: const Icon(
                                Icons.lock_open_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                              onPressed: () => _onUnblock(u),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
