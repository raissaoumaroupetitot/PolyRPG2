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
          backgroundColor: Color.fromARGB(255, 222, 222, 222),
          automaticallyImplyLeading: false,
          title: const Text(
            'Général',
            style: TextStyle(
              color: Colors.black,
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.black),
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
          ],
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 0,
        ),
        body: Container(
          decoration: kChatBackgroundGradient,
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
                showHeader: false,
                compact: true,
              );
            },
          ),
        ),
      ),
    );
  }
}
