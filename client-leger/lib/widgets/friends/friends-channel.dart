import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:client_leger/services/friends/friends-service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/friends/friends-request-dialog.dart';
import 'package:client_leger/widgets/friends/user-card.dart';
import 'package:client_leger/widgets/friends/user-search-page.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class FriendsChannel extends StatefulWidget {
  const FriendsChannel({super.key, this.onClose});
  final VoidCallback? onClose;

  @override
  State<FriendsChannel> createState() => FriendsChannelState();
}

class FriendsChannelState extends State<FriendsChannel> {
  int? nFriendRequest;

  final FriendService _friend = FriendService();
  bool _listenersBound = false;
  bool _isPressedRequests = false;
  bool _isPressedSearch = false;
  List<Map<String, dynamic>> _friends = [];
  bool _friendsLoading = true;
  Timer? _friendRequestsRefreshTimer;

  // When we check if any requests are received, add a debounce so we don't get in race conditions.
  void _scheduleFriendRequestsRefresh({
    Duration delay = const Duration(milliseconds: 500),
  }) {
    _friendRequestsRefreshTimer?.cancel();
    _friendRequestsRefreshTimer = Timer(delay, () {
      _friend.getFriendRequests();
    });
  }

  Future<bool> _confirmRemoveFriend(String username) async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF3C352A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Confirmation',
            style: TextStyle(
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          content: Text(
            "Voulez-vous retirer $username de votre liste d'amis?",
            style: const TextStyle(
              color: Colors.white70,
              fontFamily: FontFamily.PAPYRUS,
              fontSize: 24,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Annuler',
                style: TextStyle(
                  color: Colors.white70,
                  fontFamily: FontFamily.PAPYRUS,
                  fontSize: 18,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'OK',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontFamily: FontFamily.PAPYRUS,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  @override
  void initState() {
    super.initState();

    _friend.socket.connect().then((_) async {
      if (!_listenersBound) _bindSocketListeners();
      await Future.delayed(
        const Duration(milliseconds: 100),
      ); // I'm not sure why the socket is not immedialtely ready, but we need to wait a bit, if not the socket is not correctly initialized.
      _friend.getFriendRequests();
      _friend.getFriends();
    });

    _friend.socket.on('connect', (_) {
      _friend.getFriendRequests();
      _friend.getFriends();
    });
  }

  void _bindSocketListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    // Receive the full list of pending friend requests
    _friend.socket.on('friendRequests', (data) {
      if (!mounted) return;
      try {
        final list = List.from(data);
        setState(() {
          nFriendRequest = list.length;
        });
      } catch (_) {
        setState(() {
          nFriendRequest = 0;
        });
      }
    });

    // When a new request is received in real-time, refresh the list
    _friend.socket.on('friendRequestReceived', (_) {
      if (!mounted) return;
      setState(() {
        final current = nFriendRequest ?? 0;
        nFriendRequest = current + 1;
      });
      _scheduleFriendRequestsRefresh();
    });

    // When a request is accepted or rejected, refresh the list
    _friend.socket.on('friendRequestAccepted', (_) {
      if (!mounted) return;
      setState(() {
        final current = nFriendRequest ?? 0;
        nFriendRequest = current > 0 ? current - 1 : 0;
      });
      _scheduleFriendRequestsRefresh();
    });
    _friend.socket.on('friendRequestAcceptedByUser', (_) {
      if (!mounted) return;
      setState(() {
        final current = nFriendRequest ?? 0;
        nFriendRequest = current > 0 ? current - 1 : 0;
      });
      _scheduleFriendRequestsRefresh();
    });
    _friend.socket.on('friendRequestRejected', (_) {
      if (!mounted) return;
      setState(() {
        final current = nFriendRequest ?? 0;
        nFriendRequest = current > 0 ? current - 1 : 0;
      });
      _scheduleFriendRequestsRefresh();
    });
    _friend.socket.on('friendRequestRejectedByUser', (_) {
      if (!mounted) return;
      setState(() {
        final current = nFriendRequest ?? 0;
        nFriendRequest = current > 0 ? current - 1 : 0;
      });
      _scheduleFriendRequestsRefresh();
    });

    _friend.socket.on('friendRequestSent', (_) {
      _scheduleFriendRequestsRefresh();
    });

    // Receive full list of current friends
    _friend.socket.on('friends', (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          _friends = list;
          _friendsLoading = false;
        });
      } catch (_) {
        setState(() {
          _friends = [];
          _friendsLoading = false;
        });
      }
    });

    // When the server notifies updates, update our list directly
    _friend.socket.on('friendsUpdated', (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          _friends = list;
          _friendsLoading = false;
        });
      } catch (_) {
        setState(() {
          _friends = [];
          _friendsLoading = false;
        });
      }
    });

    // If a friend is removed (by us or by them), refresh from server
    _friend.socket.on('friendRemoved', (_) {
      _friend.getFriends();
    });
    _friend.socket.on('removedAsFriend', (_) {
      _friend.getFriends();
    });

    _friend.socket.on('errorMessage', (msg) {
      if (!mounted) return;
      final text = msg?.toString() ?? '';
      if (text.toLowerCase().contains("demandes d'ami") ||
          text.toLowerCase().contains('friend request')) {
        _showErrorSnackBar(text);
      }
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
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  void dispose() {
    _friend.socket.off('friendRequests');
    _friend.socket.off('friendRequestReceived');
    _friend.socket.off('friendRequestAccepted');
    _friend.socket.off('friendRequestAcceptedByUser');
    _friend.socket.off('friendRequestRejected');
    _friend.socket.off('friendRequestRejectedByUser');
    _friend.socket.off('friendRequestSent');
    _friend.socket.off('errorMessage');
    _friend.socket.off('friends');
    _friend.socket.off('friendsUpdated');
    _friend.socket.off('friendRemoved');
    _friend.socket.off('removedAsFriend');
    _friend.socket.off('connect');
    _friendRequestsRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 222, 222, 222),
        title: Text(
          'Amis',
          style: TextStyle(
            color: Colors.black,
            fontFamily: FontFamily.PAPYRUS,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (widget.onClose != null) {
                widget.onClose!();
              } else if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 55, left: 40, right: 24),
            child: SizedBox(
              width: 380,
              height: 60,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(100),
                    onHighlightChanged: (v) =>
                        setState(() => _isPressedRequests = v),
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (context) {
                          return Dialog(
                            insetPadding: const EdgeInsets.all(20),
                            backgroundColor: Colors.transparent,
                            child: SizedBox(
                              width: 900,
                              height: 600,
                              child: FriendsRequestDialog(),
                            ),
                          );
                        },
                      );
                    },
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 120),
                      curve: Curves.easeOutCubic,
                      scale: _isPressedRequests ? 0.94 : 1.0,
                      child: Stack(
                        children: [
                          Container(
                            decoration: kButtonDecoration,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            alignment: Alignment.center,
                            child: const Text(
                              "Demandes d'amis",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: FontFamily.PAPYRUS,
                                color: Colors.black87,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          if (_isPressedRequests)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8,
                    top: -8,
                    child: nFriendRequest == null
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.red,
                            ),
                          )
                        : (nFriendRequest ?? 0) > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '${nFriendRequest ?? 0}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: FontFamily.PAPYRUS,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 40, right: 24),
            child: SizedBox(
              width: 380,
              height: 60,
              child: InkWell(
                borderRadius: BorderRadius.circular(100),
                onHighlightChanged: (v) => setState(() => _isPressedSearch = v),
                onTap: () {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) {
                      return Dialog(
                        insetPadding: const EdgeInsets.all(20),
                        backgroundColor: Colors.transparent,
                        child: SizedBox(
                          width: 900,
                          height: 600,
                          child: UserSearchPage(),
                        ),
                      );
                    },
                  );
                },
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOutCubic,
                  scale: _isPressedSearch ? 0.94 : 1.0,
                  child: Stack(
                    children: [
                      Container(
                        decoration: kButtonDecoration,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        alignment: Alignment.center,
                        child: const Text(
                          "Recherche d'usagers",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: FontFamily.PAPYRUS,
                            color: Colors.black87,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      if (_isPressedSearch)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 24, left: 24, right: 24),
            child: Text(
              'Mes amis',
              style: TextStyle(
                color: Colors.white70,
                fontFamily: FontFamily.PAPYRUS,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          Expanded(
            child: _friendsLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white70),
                  )
                : (_friends.isEmpty)
                ? const Center(
                    child: Text(
                      'Aucun ami pour le moment',
                      style: TextStyle(
                        color: Colors.white54,
                        fontFamily: FontFamily.PAPYRUS,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    itemCount: _friends.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final f = _friends[index];
                      final username = (f['username'] ?? 'Inconnu').toString();
                      final avatarUrl =
                          (f['avatarURL'] ?? AppAssets.characters[0])
                              .toString();
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: UserCard(
                          username: username,
                          avatarUrl: avatarUrl,
                          onRemoveFriend: () async {
                            final uid = (f['uid'] ?? '').toString();
                            if (uid.isEmpty) return;
                            final confirmed = await _confirmRemoveFriend(
                              username,
                            );
                            if (!confirmed) return;
                            if (!mounted) return;
                            setState(() {
                              if (index >= 0 && index < _friends.length) {
                                _friends.removeAt(index);
                              } else {
                                _friends.removeWhere(
                                  (e) => (e['uid'] ?? '') == uid,
                                );
                              }
                            });
                            _friend.removeFriend(uid);
                          },
                          onBlock: () {},
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
