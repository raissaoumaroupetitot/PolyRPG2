import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/services/friends/friends-service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/friends/friends-request-dialog.dart';
import 'package:client_leger/widgets/friends/user-card.dart';
import 'package:client_leger/widgets/friends/user-search-page.dart';
import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();

    _friend.socket.connect().then((_) async {
      if (!_listenersBound) _bindSocketListeners();
      await Future.delayed(
        const Duration(milliseconds: 100),
      ); // I'm not sure why the socket is not immedialtely ready, but we need to wait a bit, if not the socket is not correctly initialized.
      _friend.getFriendRequests();
    });

    _friend.socket.on('connect', (_) {
      _friend.getFriendRequests();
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
      _friend.getFriendRequests();
    });

    // When a request is accepted or rejected, refresh the list
    _friend.socket.on('friendRequestAcceptedByUser', (_) {
      _friend.getFriendRequests();
    });
    _friend.socket.on('friendRequestRejectedByUser', (_) {
      _friend.getFriendRequests();
    });

    // Optional: show errors coming from the server related to friend requests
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
    _friend.socket.off('friendRequestAcceptedByUser');
    _friend.socket.off('friendRequestRejectedByUser');
    _friend.socket.off('errorMessage');
    _friend.socket.off('connect');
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
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 55, left: 40),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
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
                  child: Text(
                    "Demandes d'amis",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: FontFamily.PAPYRUS,
                      fontWeight: FontWeight.bold,
                      fontSize: 23,
                    ),
                  ),
                ),
                SizedBox(width: 120),
                nFriendRequest == null
                    ? const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          color: Colors.red,
                          strokeWidth: 3,
                        ),
                      )
                    : FloatingActionButton(
                        mini: true,
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        onPressed: () {},
                        child: Text(
                          '$nFriendRequest',
                          style: const TextStyle(
                            fontFamily: FontFamily.PAPYRUS,
                            fontWeight: FontWeight.bold,
                            fontSize: 27,
                          ),
                        ),
                      ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 40),
            child: TextButton(
              onPressed: () {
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
              child: Row(
                children: [
                  Text(
                    "Recherche d'usagers",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: FontFamily.PAPYRUS,
                      fontWeight: FontWeight.bold,
                      fontSize: 23,
                    ),
                  ),

                  SizedBox(width: 105),
                  Icon(Icons.search, size: 40, color: Colors.white),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 5),
            child: UserCard(
              username: "Test",
              avatarUrl: AppAssets.characters[0],
              onAddFriend: () {},
              onBlock: () {},
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 10, left: 5),
            child: UserCard(
              username: "Test2",
              avatarUrl: AppAssets.characters[4],
              onAddFriend: () {},
              onBlock: () {},
            ),
          ),
        ],
      ),
    );
  }
}
