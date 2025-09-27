import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/waiting/waiting_chat.dart';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/models/user_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MenuChatFullScreen extends StatelessWidget {
  const MenuChatFullScreen({super.key, this.autofocus = false, this.onClose});

  final bool autofocus;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return WillPopScope(
      onWillPop: () async {
        FocusScope.of(context).unfocus();
        try {
          await SystemChannels.textInput.invokeMethod('TextInput.hide');
        } catch (_) {}
        await Future.delayed(const Duration(milliseconds: 80));
        return true;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.6),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              try {
                await SystemChannels.textInput.invokeMethod('TextInput.hide');
              } catch (_) {}
              await Future.delayed(const Duration(milliseconds: 80));
              if (onClose != null) {
                onClose!();
              } else if (context.mounted)
                Navigator.of(context).pop();
            },
          ),
          title: const Text(
            'Général',
            style: TextStyle(
              color: Colors.white,
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.bold,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 0,
        ),
        body: Container(
          decoration: kChatBackgroundGradient,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: FutureBuilder<UserProfile?>(
                future: AuthService().getCurrentUserProfile(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    );
                  }
                  final profile = snapshot.data;
                  final username =
                      profile?.username ?? user?.email ?? 'Utilisateur';
                  return WaitingChat(
                    roomCode: 'global',
                    username: username,
                    autofocus: autofocus,
                    showHeader: false, // remove duplicate title
                    compact: true, // show more messages
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
