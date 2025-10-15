import 'dart:async';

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
  late StreamSubscription<Map<String, dynamic>> _subscription;

  void initState() {
    super.initState();

    friendService.socket.connect().then((_) {
      print("✅ Socket connected FRIEND REQUEST!");

      friendService.socket.on("friendRequestReceived", (data) {
        print("Event friendRequestReceived reçu !");

        // _friendRequestReceivedController.add(Map<String, dynamic>.from(data));

        // getFriendRequests();
      });
      // friendService.onFriendRequestReceived();
    });

    _subscription = friendService.friendRequestReceivedStream.listen((
      requestData,
    ) {
      setState(() {
        friendRequests.add(requestData);
      });
    });
  }

  void ensureListening() {}

  @override
  void dispose() {
    _subscription.cancel();
    friendService.socket.off("friendRequestReceived");
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (friendRequests.isEmpty) {
      return const Center(
        child: Text(
          "Aucune demande d'ami",
          style: TextStyle(color: Colors.white),
        ),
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                          friendUser["avatarURL"] ?? AppAssets.characters[3],
                      onAccept: () {
                        // logique add
                      },
                      onReject: () {
                        // logique block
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
