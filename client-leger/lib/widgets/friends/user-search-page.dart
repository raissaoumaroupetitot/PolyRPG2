import 'package:client_leger/services/friends/friends-service.dart';
// import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/friends/user-card.dart';
import 'package:flutter/material.dart';
import 'dart:async';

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

  bool _listenersBound = false;
  Timer? _pollTimer;
  Set<String> _friendIds = <String>{};

  @override
  void initState() {
    super.initState();

    // Connect and bind listeners once the socket is ready
    friend.socket.connect().then((_) {
      if (!_listenersBound) _bindSocketListeners();
      // Fetch users immediately after first connect
      friend.socket.emit("getAllUsers");
      friend.getFriends();
      _startPolling();
    });

    // On subsequent reconnects, just re-fetch users
    friend.socket.on("connect", (_) {
      friend.socket.emit("getAllUsers");
      friend.getFriends();
      _startPolling();
    });
  }

  void _bindSocketListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    friend.socket.on("allUsers", (data) {
      final fetched = List<Map<String, dynamic>>.from(data);
      if (!mounted) return;
      setState(() {
        allUsers = fetched;
        final q = searchController.text.trim();
        if (q.isEmpty) {
          users = fetched
              .where((u) => !_friendIds.contains((u['uid'] ?? '').toString()))
              .toList();
        } else {
          users = fetched
              .where(
                (u) => (u["username"] ?? "").toString().toLowerCase().contains(
                  q.toLowerCase(),
                ),
              )
              .toList();
        }
      });
    });

    // Keep friends list in sync to filter them out from search results
    friend.socket.on("friends", (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          _friendIds = list.map((e) => (e['uid'] ?? '').toString()).toSet();
          // Reapply current filter against updated friends set
          _filterUsers(searchController.text);
        });
      } catch (_) {}
    });
    friend.socket.on("friendsUpdated", (data) {
      if (!mounted) return;
      try {
        final list = List<Map<String, dynamic>>.from(
          (data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        setState(() {
          _friendIds = list.map((e) => (e['uid'] ?? '').toString()).toSet();
          _filterUsers(searchController.text);
        });
      } catch (_) {}
    });
    friend.socket.on("friendRequestSent", (data) {
      if (!mounted) return;
      _showSnackBarSuccess("Votre demande d'ami a été envoyée.");
    });

    // Centralized error channel from server
    friend.socket.on("errorMessage", (data) {
      if (!mounted) return;
      final raw = data?.toString() ?? '';
      final msg = _mapFriendRequestError(raw);
      if (msg != null) {
        _showSnackBarError(msg);
      }
    });
  }

  void _showSnackBarSuccess(String message) {
    const accent = Color.fromARGB(255, 186, 173, 111);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: SizedBox.shrink(),
          duration: Duration(milliseconds: 1),
        ),
      );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: accent,
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.black87),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.black,
                    fontFamily: FontFamily.PAPYRUS,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _showSnackBarError(String message) {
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

  String? _mapFriendRequestError(String serverMsg) {
    final lower = serverMsg.toLowerCase();

    final isFriendRequestContext =
        lower.contains("envoi de la demande d'ami") ||
        lower.contains("friend request");
    if (!isFriendRequestContext) return null;

    if (lower.contains("cannot send friend request to yourself")) {
      return "Vous ne pouvez pas vous envoyer une demande d'ami.";
    }
    if (lower.contains("sender not found")) {
      return "Expéditeur introuvable.";
    }
    if (lower.contains("receiver not found")) {
      return "Destinataire introuvable.";
    }
    if (lower.contains("users are already friends")) {
      return "Vous êtes déjà amis.";
    }
    if (lower.contains("cannot send friend request to this user")) {
      return "Vous ne pouvez pas envoyer une demande à cet utilisateur.";
    }
    if (lower.contains("cannot send friend request to blocked user")) {
      return "Vous ne pouvez pas envoyer une demande à un utilisateur que vous avez bloqué.";
    }
    if (lower.contains("friend request already sent")) {
      return "Demande d'ami déjà envoyée.";
    }
    if (lower.contains("this user has already sent you a friend request")) {
      return "Cet utilisateur vous a déjà envoyé une demande d'ami.";
    }

    return "Impossible d'envoyer la demande d'ami.";
  }

  void _filterUsers(String query) {
    final userSearch = query.trim().toLowerCase();
    setState(() {
      if (userSearch.isEmpty) {
        users = allUsers
            .where((u) => !_friendIds.contains((u['uid'] ?? '').toString()))
            .toList();
      } else {
        users = allUsers
            .where(
              (u) => (u["username"] ?? "").toLowerCase().contains(userSearch),
            )
            .toList();
      }
    });
  }

  void _startPolling() {
    _pollTimer?.cancel();
    // Instead of listening for all potential events, just poll every 2 seconds.
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      friend.socket.emit("getAllUsers");
    });
  }

  @override
  void dispose() {
    friend.socket.off("allUsers");
    friend.socket.off("friendRequestSent");
    friend.socket.off("errorMessage");
    friend.socket.off("connect");
    friend.socket.off("friends");
    friend.socket.off("friendsUpdated");
    _pollTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Final guard: exclude friends at render time as well
    final visibleUsers = users
        .where((u) => !_friendIds.contains((u['uid'] ?? '').toString()))
        .toList();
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
                        filled: true,
                        fillColor: const Color(0xFF2F2A22),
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
                child: visibleUsers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.search_off,
                              color: Colors.white70,
                              size: 36,
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Aucun utilisateur trouvé.",
                              style: TextStyle(
                                color: Colors.white70,
                                fontFamily: FontFamily.PAPYRUS,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(10),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 3.5,
                            ),
                        itemCount: visibleUsers.length,
                        itemBuilder: (context, index) {
                          final user = visibleUsers[index];
                          return UserCard(
                            username: user["username"] ?? "Inconnu",
                            avatarUrl:
                                user["avatarURL"] ?? AppAssets.characters[3],
                            onAddFriend: () {
                              friend.sendFriendRequest(user["uid"]);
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
