import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/user-account/user-account.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/buttons/build-action-button.dart';
import 'package:client_leger/widgets/friends/friends-channel.dart';
import 'package:client_leger/widgets/menu/menu_overlay_panel.dart';
import 'package:client_leger/widgets/menu/team_credits_footer.dart';
import 'package:client_leger/widgets/profile/user_profile_summary.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/images/background_manager.dart';
import 'package:client_leger/widgets/buttons/menu-action-button.dart';
import 'package:client_leger/screens/create-game/create-game.dart';
import 'package:client_leger/screens/join-session/join-session.dart';
import 'package:client_leger/screens/authenticate/authenticate.dart';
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

  void _toggleChat() => setState(() => _showChat = !_showChat);
  void _closeChat() => setState(() => _showChat = false);
  void _toggleFriends() => setState(() => _showFriends = !_showFriends);
  void _closeFriends() => setState(() => _showFriends = false);

  Future<void> _handleSignOut() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _userAccountService.signOut();
      if (!mounted) return;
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
              onPressed: () => Navigator.of(ctx).pop(),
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
      if (!mounted) return;
      // Warm up the auth background before navigating back
      await AppBackground.precache(context);
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => Authenticate()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Échec de la déconnexion: $e',
            style: const TextStyle(fontFamily: FontFamily.PAPYRUS),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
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
              onPressed: _toggleChat,
              defaultIcon: Icons.chat,
              right: 20,
              bottom: 50,
            ),
            BuildPositionButton(
              state: _showFriends,
              onPressed: _toggleFriends,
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
                            onPressed: _handleSignOut,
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
                            child: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const UserProfileSummary(),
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
                                        if (mounted) _closeChat();
                                      });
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
                                        if (mounted) _closeChat();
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
                  TeamCreditsFooter(teamMembers: teamMembers),
                ],
              ),
            ),
            if (_showChat)
              MenuOverlayPanel(
                width: MediaQuery.of(context).size.width * 0.35,
                onClose: _closeChat,
                child: MenuChatFullScreen(onClose: _closeChat),
              ),
            if (_showFriends)
              MenuOverlayPanel(
                width: MediaQuery.of(context).size.width * 0.35,
                onClose: _closeFriends,
                child: FriendsChannel(onClose: _closeFriends),
              ),
          ],
        ),
      ),
    );
  }
}
