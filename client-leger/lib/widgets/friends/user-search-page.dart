import 'package:client_leger/services/friends/friends-service.dart';
// import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/friends/user-card.dart';
import 'package:flutter/material.dart';

class UserSearchPage extends StatefulWidget {
  const UserSearchPage({super.key});
  @override
  State<UserSearchPage> createState() => _UserSearchPageState();
}

class _UserSearchPageState extends State<UserSearchPage> {
  List<Map<String, dynamic>> allUsers = [];
  List<Map<String, dynamic>> users = [];
  final FriendService friend = FriendService();
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    friend.socket.connect().then((_) {
      friend.socket.emit("getAllUsers");
      friend.socket.on("allUsers", (data) {
        final fetched = List<Map<String, dynamic>>.from(data);
        setState(() {
          allUsers = fetched;
          users = fetched;
        });
      });
    });
  }

  void _filterUsers(String query) {
    final userSearch = query.trim().toLowerCase();
    setState(() {
      if (userSearch.isEmpty) {
        users = allUsers;
      } else {
        users = allUsers
            .where(
              (u) => (u["username"] ?? "").toLowerCase().contains(userSearch),
            )
            .toList();
      }
    });
  }

  @override
  void dispose() {
    friend.socket.off("allUsers");
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Scaffold(
        backgroundColor: const Color(0xFF3C352A),
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 186, 173, 111),
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "Recherche d'utilisateurs",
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
                child: Center(
                  child: SizedBox(
                    width: 500,
                    child: TextField(
                      controller: searchController,
                      onChanged: _filterUsers,
                      maxLength: 20,
                      decoration: InputDecoration(
                        counterText: "",
                        hintText: "Chercher un usager",
                        hintStyle: const TextStyle(
                          color: Colors.white70,
                          fontFamily: FontFamily.PAPYRUS,
                          fontWeight: FontWeight.bold,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        filled: false,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 186, 173, 111),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 186, 173, 111),
                            width: 2,
                          ),
                        ),
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: FontFamily.PAPYRUS,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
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
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return UserCard(
                      username: user["username"] ?? "Inconnu",
                      avatarUrl: user["avatarURL"] ?? AppAssets.characters[3],
                      onAddFriend: () {
                        friend.sendFriendRequest(user["uid"]);
                        friend.onFriendRequestReceived();
                      },
                      onBlock: () {},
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
