import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/user-account/user-account.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/buttons/build-action-button.dart';
import 'package:client_leger/widgets/friends/friends-channel.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/images/background_manager.dart';
import 'package:flutter/services.dart';
import 'package:client_leger/widgets/buttons/menu-action-button.dart';
import 'package:client_leger/screens/create-game/create-game.dart';
import 'package:client_leger/screens/join-session/join-session.dart';
import 'package:client_leger/screens/authenticate/authenticate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:client_leger/models/user_profile.dart';
import 'package:client_leger/screens/chat/menu_chat_fullscreen.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final List<String> teamMembers = const [
    'Aziz Hidri',
    'Joey Hasrouny',
    'Éloic Côté',
    'Raissa Oumarou Petitot',
    'William Wang',
    'Gabriel Mejia',
  ];

  bool _showChat = false;
  bool _showFriends = false;

  @override
  void dispose() {
    _showChat = false;
    super.dispose();
  }

  late final UserAccountService _userAccountService;

  @override
  void initState() {
    super.initState();
    _userAccountService = ServiceLocator.userAccount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // We want to prevent the keyboard from pushing the menu layout
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image(
                image: AppMenuBackground.getOrCreate(context),
                fit: BoxFit.cover,
              ),
            ),
            BuildPositionButton(
              state: _showChat,
              onPressed: () {
                setState(() => _showChat = !_showChat);
              },
              defaultIcon: Icons.chat,
              right: 20,
              bottom: 50,
            ),
            BuildPositionButton(
              state: _showFriends,
              onPressed: () {
                setState(() => _showFriends = !_showFriends);
              },
              defaultIcon: Icons.group,
              right: 90,
              bottom: 50,
            ),

            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 16.0,
                      right: 16.0,
                      left: 16.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: OutlinedButton(
                            onPressed: () async {
                              final navigator = Navigator.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                await _userAccountService.signOut();
                                if (!context.mounted) return;
                                await showDialog<void>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: Colors.black87,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    content: const Text(
                                      'Déconnecté de manière correcte.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: FontFamily.PAPYRUS,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    actionsAlignment: MainAxisAlignment.center,
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(),
                                        child: const Text(
                                          'OK',
                                          style: TextStyle(
                                            fontFamily: FontFamily.PAPYRUS,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (!context.mounted) return;
                                // Warm up the auth background before navigating back
                                await AppBackground.precache(context);
                                navigator.pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (context) => Authenticate(),
                                  ),
                                  (route) => false,
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Échec de la déconnexion: $e',
                                      style: const TextStyle(
                                        fontFamily: FontFamily.PAPYRUS,
                                      ),
                                    ),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            },
                            child: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),

                            // label: const Text(
                            //   'Se déconnecter',
                            //   style: TextStyle(
                            //     color: Colors.white,
                            //     fontFamily: FontFamily.PAPYRUS,
                            //     fontWeight: FontWeight.bold,
                            //     fontSize: 16,
                            //   ),
                            // ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.black,
                              side: const BorderSide(
                                color: Colors.black,
                                width: 1.5,
                              ),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        const _UserProfileSummary(),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  // Main content row: left (logo/buttons) + right (chat)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Container(
                              alignment: Alignment.topLeft,
                              margin: EdgeInsets.only(
                                left: MediaQuery.of(context).size.width * 0.12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 70),
                                  Image.asset(
                                    'assets/images/logo/Age_Of_Mythology.png',
                                    width: 500,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(height: 32),
                                  MenuActionButton(
                                    text: 'Créer une partie',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => CreateGame(),
                                        ),
                                      ).then((_) {
                                        if (mounted) {
                                          setState(() {
                                            _showChat =
                                                false; // on force la fermeture au retour du chat
                                          });
                                        }
                                      });
                                      ;
                                    },
                                  ),
                                  const SizedBox(height: 32),
                                  MenuActionButton(
                                    text: 'Joindre une partie',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => JoinSession(),
                                        ),
                                      ).then((_) {
                                        if (mounted) {
                                          setState(() {
                                            _showChat = false;
                                          });
                                        }
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                  // Footer
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      children: [
                        const Text(
                          'Équipe 104',
                          style: TextStyle(
                            fontFamily: FontFamily.PAPYRUS,
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              for (int i = 0; i < teamMembers.length; i++) ...[
                                Text(
                                  teamMembers[i] +
                                      (i < teamMembers.length - 1 ? ', ' : ''),
                                  style: const TextStyle(
                                    fontFamily: FontFamily.PAPYRUS,
                                    color: Colors.white,
                                    fontSize: 17.02,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_showChat)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: MediaQuery.of(context).size.width * 0.35,
                child: WillPopScope(
                  onWillPop: () async {
                    setState(() {
                      _showChat = false;
                    });
                    return false;
                  },
                  child: Container(
                    color: Colors.black.withOpacity(0.8),
                    child: MenuChatFullScreen(
                      onClose: () {
                        setState(() => _showChat = false);
                      },
                    ),
                  ),
                ),
              ),
            if (_showFriends)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: MediaQuery.of(context).size.width * 0.35,
                child: WillPopScope(
                  onWillPop: () async {
                    setState(() {
                      _showFriends = false;
                    });
                    return false;
                  },
                  child: Container(
                    color: Colors.black.withOpacity(0.8),
                    child: FriendsChannel(
                      onClose: () {
                        setState(() => _showFriends = false);
                      },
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

class _UserProfileSummary extends StatelessWidget {
  const _UserProfileSummary();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();
    return StreamBuilder<UserProfile?>(
      stream: ServiceLocator.auth.currentUserProfileStream(),

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 160,
            width: 160,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          );
        }
        final profile = snapshot.data;
        final username = profile?.username ?? user.email ?? 'Utilisateur';
        final avatarPath = profile?.avatarURL ?? '';
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(80),
              child: avatarPath.isNotEmpty
                  ? Image.asset(
                      avatarPath,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      color: Colors.white24,
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 200,
              child: Text(
                username,
                maxLines: 1,
                textAlign: TextAlign.start,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: FontFamily.PAPYRUS,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// class _MenuChat extends StatelessWidget {
//   const _MenuChat({this.openFullScreenOnFocus = false});

//   final bool openFullScreenOnFocus;

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//     return FutureBuilder<UserProfile?>(
//       future: AuthService().getCurrentUserProfile(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(
//               strokeWidth: 2,
//               color: Colors.white,
//             ),
//           );
//         }
//         final profile = snapshot.data;
//         final username = profile?.username ?? user?.email ?? 'Utilisateur';
//         return SizedBox(
//           height: double.infinity,
//           child: WaitingChat(
//             roomCode: 'global',
//             username: username,
//             readOnly: openFullScreenOnFocus, // prevent focus in mini chat
//             onInputTap: openFullScreenOnFocus
//                 ? () {
//                     FocusScope.of(context).unfocus();
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const MenuChatFullScreen(),
//                       ),
//                     ).then((_) async {
//                       if (!context.mounted) return;
//                       FocusScope.of(context).unfocus();
//                       try {
//                         await SystemChannels.textInput.invokeMethod(
//                           'TextInput.hide',
//                         );
//                       } catch (_) {}
//                     });
//                   }
//                 : null,
//           ),
//         );
//       },
//     );
//   }
// }
