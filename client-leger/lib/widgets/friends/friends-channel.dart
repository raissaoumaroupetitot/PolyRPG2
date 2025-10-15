import 'package:client_leger/utils/constants/assets/assets.dart';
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
  int nFriendRequest = 0;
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
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  onPressed: () {},
                  child: Text(
                    '$nFriendRequest',
                    style: TextStyle(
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
