import 'package:client_leger/services/friends/friends-service.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/friends/user-card.dart';
import 'package:flutter/material.dart';

class FriendsRequestDialog extends StatefulWidget {
  @override
  State<FriendsRequestDialog> createState() => _FriendsRequestDialogState();
}

class _FriendsRequestDialogState extends State<FriendsRequestDialog> {
  final FriendService friendService = FriendService();
  List<Map<String, dynamic>> friendRequests = [];
  bool _loading = true;
  bool _listenersBound = false;

  void initState() {
    super.initState();
    _ensureConnectedAndLoad();
  }

  Future<void> _ensureConnectedAndLoad() async {
    await friendService.socket.connect();
    _bindListeners();
    await Future.delayed(const Duration(milliseconds: 100));
    friendService.getFriendRequests();
  }

  void _bindListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    // Get list of friend requests
    friendService.socket.on('friendRequests', (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          friendRequests = list;
          _loading = false;
        });
      } catch (_) {
        setState(() {
          friendRequests = [];
          _loading = false;
        });
      }
    });

    // When a request is received/accepted/rejected elsewhere, refresh
    friendService.socket.on('friendRequestReceived', (_) {
      friendService.getFriendRequests();
    });
    friendService.socket.on('friendRequestAcceptedByUser', (_) {
      friendService.getFriendRequests();
    });
    friendService.socket.on('friendRequestRejectedByUser', (_) {
      friendService.getFriendRequests();
    });

    // As the accepter/rejecter, we receive these confirmations
    friendService.socket.on('friendRequestAccepted', (_) {
      friendService.getFriendRequests();
    });
    friendService.socket.on('friendRequestRejected', (_) {
      friendService.getFriendRequests();
    });

    friendService.socket.on('errorMessage', (msg) {
      if (!mounted) return;
      final text = msg?.toString() ?? '';
      _showSnack(text, isError: true);
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError
              ? Colors.red.shade700
              : Colors.green.shade700,
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.bold,
            ),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  void dispose() {
    friendService.socket.off('friendRequests');
    friendService.socket.off('friendRequestReceived');
    friendService.socket.off('friendRequestAcceptedByUser');
    friendService.socket.off('friendRequestRejectedByUser');
    friendService.socket.off('friendRequestAccepted');
    friendService.socket.off('friendRequestRejected');
    friendService.socket.off('errorMessage');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Scaffold(
        backgroundColor: const Color(0xFF3C352A),
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 186, 173, 111),
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "Demandes d'amis",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: FontFamily.PAPYRUS,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : friendRequests.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "Vous n'avez aucune demande d'ami",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: FontFamily.PAPYRUS,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 20),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(10),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 3.5,
                            ),
                        itemCount: friendRequests.length,
                        itemBuilder: (context, index) {
                          final friendUser = friendRequests[index];
                          return UserCard(
                            username: friendUser["username"] ?? "Inconnu",
                            avatarUrl:
                                friendUser["avatarURL"] ??
                                AppAssets.characters[3],
                            onAccept: () {
                              final requesterUid = friendUser['uid'] as String?;
                              if (requesterUid != null) {
                                setState(() {
                                  final idx = index < friendRequests.length
                                      ? index
                                      : friendRequests.indexWhere(
                                          (e) => e['uid'] == requesterUid,
                                        );
                                  if (idx >= 0 && idx < friendRequests.length) {
                                    friendRequests.removeAt(idx);
                                  }
                                });
                                friendService.acceptFriendRequest(requesterUid);
                                _showSnack("Demande acceptée");
                              }
                            },
                            onReject: () {
                              final requesterUid = friendUser['uid'] as String?;
                              if (requesterUid != null) {
                                setState(() {
                                  final idx = index < friendRequests.length
                                      ? index
                                      : friendRequests.indexWhere(
                                          (e) => e['uid'] == requesterUid,
                                        );
                                  if (idx >= 0 && idx < friendRequests.length) {
                                    friendRequests.removeAt(idx);
                                  }
                                });
                                friendService.rejectFriendRequest(requesterUid);
                                _showSnack("Demande refusée");
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
